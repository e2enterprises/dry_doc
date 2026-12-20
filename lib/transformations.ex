defmodule DryDoc.Transformations do
  @doc DryDoc.Reader.read(
         "README.md",
         "DryDoc.Transformations.github_admonitions_to_ex_doc_syntax"
       )
       |> DryDoc.Writer.write(__ENV__, ex_comment_paragraphs: 2)

  ## GitHub-flavored Markdown and ExDoc use different syntax for Admonitions,
  ## aka "alerts", "callouts", "tips", or "notes". This transformation replaces
  ## all GitHub admonition syntax with an alternate form compatible with ExDoc.

  ## GitHub<>ExDoc style mappings (imperfect because admonition types don't match):
  ## ```
  ## [!NOTE]      -> {: .info}    (blue)
  ## [!TIP]       -> {: .tip}     (green)
  ## [!IMPORTANT] -> {: .info}    (blue)
  ## [!WARNING]   -> {: .warning} (yellow)
  ## [!CAUTION]   -> {: .error}   (red)
  ## ```

  def github_admonitions_to_ex_doc_syntax(markdown, opts \\ []) do
    if Keyword.get(opts, :transform) == false or
         Keyword.get(opts, :admonition_transform) == false do
      markdown
    else
      transform_markdown_outside_code_fences(markdown, fn md ->
        md
        |> String.replace(
          ~r/\n> \[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\n>/m,
          "\n> #### \\1 {: .\\1}\n>"
        )
        |> String.replace("> #### NOTE {: .NOTE}", "> #### Note {: .info}")
        |> String.replace("> #### TIP {: .TIP}", "> #### Tip {: .tip}")
        |> String.replace("> #### IMPORTANT {: .IMPORTANT}", "> #### Important {: .info}")
        |> String.replace("> #### WARNING {: .WARNING}", "> #### Warning {: .warning}")
        |> String.replace("> #### CAUTION {: .CAUTION}", "> #### Caution {: .error}")
      end)
    end
  end

  @doc DryDoc.Reader.read(
         "README.md",
         "DryDoc.Transformations.rewrite_internal_links_for_ex_doc"
       )
       |> DryDoc.Writer.write(__ENV__, ex_comment_paragraphs: 4)

  ## Links of the form `[link title](#section-title)`, which normally move the page
  ## to a specific section within a Markdown document, work in slightly different
  ## ways between [GitHub](https://github.com), [Hex.pm](https://hex.pm), and
  ## [Hexdocs.pm](https://hexdocs.pm):

  ## - [GitHub](https://github.com): Links work as expected.
  ## `[link title](#section-title)` will move the page to a section
  ## with Markdown header `## Section Title`.

  ## - [Hex.pm](https://hex.pm): The prefix `user-content-` is added to the
  ## section ID attribute when Markdown is rendered. DryDoc adds this prefix
  ## to internal links within the Markdown it processes, so they continue to
  ## link to appropriate sections.

  ## - [Hexdocs.pm](https://hexdocs.pm): No ID attribute is rendered with
  ## section headers, which makes it impossible for internal links to reference
  ## them. DryDoc adds an invisible `<span id="user-content-section-title"></span>`
  ## element above each section header (`user-content-` prefix is included so
  ## links transformed for [Hex.pm](https://hex.pm) also work on
  ## [Hexdocs.pm](https://hexdocs.pm).

  def rewrite_internal_links_for_ex_doc(markdown, opts \\ []) do
    if Keyword.get(opts, :transform) == false or
         Keyword.get(opts, :link_transform) == false do
      markdown
    else
      md_internal_link_pattern = ~r/\[([^\]]+)\]\(#([^\)]+)\)/
      md_header_pattern = ~r/^(#+\s*)(.*)(\s*)$/m
      hexpm_compatible_anchor_prefix = "user-content-"

      transform_markdown_outside_code_fences(markdown, fn md ->
        md =
          for [_, title, fragment] <- Regex.scan(md_internal_link_pattern, md),
              reduce: md do
            md ->
              md
              |> String.replace(
                "[#{title}](##{fragment})",
                "[#{title}](##{hexpm_compatible_anchor_prefix}#{fragment})"
              )
          end

        for [_, lead, title, trail] <- Regex.scan(md_header_pattern, md),
            reduce: md do
          md ->
            slug = title |> String.downcase() |> String.replace(~r/[^\w-]+/, "-")

            md
            |> String.replace(
              "#{lead}#{title}#{trail}",
              "<span id=\"#{hexpm_compatible_anchor_prefix}#{slug}\"></span>" <>
                "\n#{lead}#{title}#{trail}"
            )
        end
      end)
    end
  end

  defp transform_markdown_outside_code_fences(markdown, transform_fn) do
    md_fenced_code_pattern = ~r/\n```[a-z]*\n(.*?)\n```\n/s

    transformed_markdown =
      for part <- Regex.split(md_fenced_code_pattern, markdown, include_captures: true),
          reduce: "" do
        md ->
          if String.starts_with?(part, "\n```") do
            md <> part
          else
            md <> transform_fn.(part)
          end
      end

    transformed_markdown
  end
end
