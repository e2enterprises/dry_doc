defmodule DryDoc.Writer do
  def write("" <> markdown, env, opts \\ []) do
    comments = Keyword.get(opts, :ex_comments, false)
    paragraphs = Keyword.get(opts, :ex_comment_paragraphs, 0)
    comment_prefix = Keyword.get(opts, :ex_comment_prefix, "##")

    markdown =
      if comments or (is_integer(paragraphs) and paragraphs > 0) do
        write_ex_comments(markdown, env, paragraphs, comment_prefix)
      else
        markdown
      end

    markdown
  end

  defp write_ex_comments("" <> markdown, env, paragraphs, comment_prefix) do
    comment =
      if is_integer(paragraphs) and paragraphs > 0 do
        markdown
        |> String.split(~r/\n\s*\n/)
        |> Enum.take(paragraphs + 1)
        |> Enum.join("\n\n")
      else
        markdown
      end
      |> String.trim()
      # Replace multiple consecutive blank lines with singular blank lines:
      |> String.replace(~r/\n\s*(\n\s*)+/, "\n\n")

    # Construct code comment string using content from doc file (README, etc.):
    comment =
      for line <- comment |> String.trim() |> String.split("\n"), into: "" do
        case line do
          # Don't prefix blank lines with a "#" character:
          "" -> "\\n"
          _ -> "  #{comment_prefix} " <> String.replace(line, "\"", "\\\"") <> "\\n"
        end
      end

    # Verify that no content will be added that _won't_ be treated as a code comment:
    for line <- comment |> String.split("\n") do
      is_comment_string = line |> String.trim() |> String.starts_with?("#")

      if !is_comment_string do
        exit(
          "ERROR: Unexpected Elixir code found in comment string." <>
            " If written to file, it could lead to unintended code execution."
        )
      end
    end

    escaped_prefix = Regex.escape(comment_prefix)

    # Use Awk to inject code comment string into Elixir source file
    # between @doc comment and its corresponding function signature:
    {new_file_contents, exit_code} =
      System.cmd("awk", [
        """
          {
            if (NR < #{env.line}) {
              print
            } else if (!START) {
              print
              if (/^[[:space:]]*$/) { START = 1 }
            } else if (FINISH) {
              print
            } else if (!/^[[:space:]]*#{escaped_prefix}/ && !/^[[:space:]]*$/) {
              print "#{comment}"
              print
              FINISH = 1
            }
          }
        """,
        env.file
      ])

    # Diff new file contents against existing file as a final safety check:
    comment_line_pattern = ~r/\n\s*#[^\n]*(?=\n)/
    strip_comments = &String.replace(&1, comment_line_pattern, "")

    if strip_comments.(new_file_contents) != strip_comments.(File.read!(env.file)) do
      # Updates should only add comments, so when comments are removed
      # both new and existing file contents should be identical.

      exit(
        "ERROR: Unexpected Elixir code found in new file contents string." <>
          " If written to file, it could lead to unintended code execution."
      )
    end

    # If Awk command was successful, write updated content back to file:
    if exit_code == 0 do
      File.write!(env.file, new_file_contents)
    end

    markdown
  end
end
