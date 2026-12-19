defmodule DryDoc do
  @moduledoc DryDoc.Reader.read("README.md", "DryDoc")
             |> DryDoc.Transformations.github_admonitions_to_ex_doc_syntax()
             |> DryDoc.Transformations.rewrite_internal_links_for_ex_doc()

  defmacro doc_from_readme(function \\ nil, arity \\ nil, opts \\ []) do
    module = __CALLER__.module

    quote do
      from_file(
        "README.md",
        unquote(module),
        unquote(function),
        unquote(arity),
        unquote(opts)
      )
    end
  end

  def from_readme(module, function \\ nil, arity \\ nil, opts \\ []) do
    from_file("README.md", module, function, arity, opts)
  end

  defmacro doc_from_file(file_path, function \\ nil, arity \\ nil, opts \\ []) do
    module = __CALLER__.module

    quote do
      from_file(
        unquote(file_path),
        unquote(module),
        unquote(function),
        unquote(arity),
        unquote(opts)
      )
    end
  end

  # Set `function` default:
  def from_file(module, file_path, function \\ nil, arity \\ nil, opts \\ [])

  # Allow two different orders of `module, file_path` args so both these forms work:
  # - @doc DryDoc.from_file("my_file.md", MyModule, :my_function)
  # - @doc MyModule |> DryDoc.from_file("my_file.md", :my_function)
  def from_file(module, file_path, function, arity, opts)
      when is_atom(module) and is_binary(file_path) do
    from_file(file_path, module, function, arity, opts)
  end

  def from_file(file_path, module, function, arity, opts)
      when is_atom(module) and is_binary(file_path) do
    module_str = module |> to_string() |> String.replace_prefix("Elixir.", "")

    annotation_label =
      cond do
        function != nil and is_atom(function) and arity != nil and is_number(arity) ->
          "#{module_str}." <> to_string(function) <> "/" <> to_string(arity)

        function != nil and is_atom(function) ->
          "#{module_str}." <> to_string(function)

        true ->
          module_str
      end

    markdown =
      DryDoc.Reader.read(file_path, annotation_label)
      |> DryDoc.Transformations.github_admonitions_to_ex_doc_syntax(opts)
      |> DryDoc.Transformations.rewrite_internal_links_for_ex_doc(opts)

    if Keyword.get(opts, :debug) do
      IO.puts(markdown)
    end

    markdown
  end

  def before_closing_head_tag_hide_pages_tab(:epub), do: nil

  def before_closing_head_tag_hide_pages_tab(:html) do
    # Because we have no "extras" in the Pages section, hide this tab for clarity:
    """
    <style>
      #extras-list-tab-button { display: none; }
    </style>
    """
  end

  def before_closing_body_tag_expand_sections_list(:epub), do: nil

  def before_closing_body_tag_expand_sections_list(:html) do
    # Automatically expand the "Sections" list in the sidebar for visibility.
    # Expand during page load, and also any time the sidebar is opened (for mobile).
    """
    <script>
      function expandSections() {
        const selector = 'button[aria-controls$="-sections-list"]';
        const sectionsToggle = document.querySelector(selector);
        if (sectionsToggle && sectionsToggle.getAttribute("aria-expanded") !== "true") {
          sectionsToggle.click();
        }
      }
      function expandSectionsWhenSidebarOpens() {
        const sidebarToggle = document.querySelector('button#sidebar-menu');
        if (sidebarToggle && window.MutationObserver !== undefined) {
          new MutationObserver(function (mutationList) {
            for (const mutation of mutationList) {
              if (mutation.type === "attributes"
                && mutation.attributeName === "aria-expanded"
                && mutation.target.getAttribute("aria-epanded") === "true"
              ) {
                expandSections();
              }
            }
          }).observe(sidebarToggle, { attributes: true });
        }
      }
      addEventListener("DOMContentLoaded", function () {
        requestAnimationFrame(expandSections); // wait for full sidebar render
        requestAnimationFrame(expandSectionsWhenSidebarOpens);
      });
    </script>
    """
  end
end
