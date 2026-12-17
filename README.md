# DryDoc

<!-- @moduledoc DryDoc -->

Write great docs that work on both [Github.com](https://github.com) and
[Hexdocs.pm](https://hexdocs.pm/), without repeating content between READMEs and
source code doc comments. DryDoc allows you to pull any content from any file into
any `@doc` or `@moduledoc` comment in your source code, automatically, at compile
time. From there, [ExDoc](https://ex-doc.hexdocs.pm/) will build a docs site for
you effortlessly, to be published on [Hexdocs.pm](https://hexdocs.pm/).

> [!TIP]
> DryDoc also translates [**admonitions** / **callouts**](#admonitions) using
[Github-flavored markdown](https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax#alerts)
syntax into forms that work on [hexdocs.pm](https://hexdocs.pm/)
(ExDoc uses
[a different syntax](https://ex-doc.hexdocs.pm/readme.html#admonition-blocks)).

## Installation

Add `{:dry_doc, "~> 0.1.2"}` to your list of dependencies in `mix.exs`, then run `mix deps.get`.

## Usage

Write a `README.md` file. Then, in any module, either:
```elixir
# A. Use the macros:

defmodule Your.Module do
  import DryDoc

  @moduledoc doc_from_readme()

  @doc doc_from_readme(:your_func)

  def your_func() do
    ...
  end

  @doc doc_from_file("SOME_OTHER_FILE.md", :your_other_func, 1)

  def your_other_func(arg1) do
    ...
  end

  @doc doc_from_file("SOME_OTHER_FILE.md", :your_other_func, 2)

  def your_other_func(arg1, arg2) do
    ...
  end
end
```
```elixir
# B. Call DryDoc functions directly:

defmodule Your.Module do
  @moduledoc Your.Module |> DryDoc.from_readme()
  # OR, @moduledoc DryDoc.from_readme(Your.Module)

  @doc Your.Module |> DryDoc.from_readme(:your_func)
  # OR, @moduledoc DryDoc.from_readme(Your.Module, :your_func)

  def your_func() do
    ...
  end

  @doc Your.Module |> DryDoc.from_file("SOME_OTHER_FILE.md", :your_other_func, 1)

  def your_other_func(arg1) do
    ...
  end

  @doc DryDoc.from_file("SOME_OTHER_FILE.md", Your.Module, :your_other_func, 2)

  def your_other_func(arg1, arg2) do
    ...
  end
end
```
If you want to pull only certain sections from `README.md`, use annotations in the
README markdown.\
The `<!-- open --> ... <!-- /close -->` backslash scheme should
feel familiar to anyone who's written HTML.

```markdown
# Welcome to my README

<!-- @moduledoc Your.Module -->

Only include this content in my @moduledoc.

<!-- /@moduledoc Your.Module -->

Not this content.

<!-- @moduledoc Your.Module -->

Oh, actually put this content in @moduledoc too.

<!-- /@moduledoc Your.Module -->

Bye!
```

For function docs, add function name after module in the annotations:

```markdown
# Welcome to my README

<!-- @doc Your.Module.your_func -->

This content is for the @doc of the Your.Module.your_func function.

<!-- /@doc Your.Module.your_func -->

<!-- @doc Your.Module.your_other_func/2 -->

This content is for the @doc of the Your.Module.your_other_func/2 function.

<!-- /@doc Your.Module.your_other_func/2 -->
```

## Admonitions

<!-- @doc DryDoc.Transformations.github_admonitions_to_ex_doc_syntax -->

Github-flavored Markdown and ExDoc use different syntax for Admonitions,
aka "alerts", "callouts", "tips", or "notes". This transformation replaces
all Github admonition syntax with an alternate form compatible with ExDoc.

Github<>ExDoc style mappings (imperfect because admonition types don't match):
```
[!NOTE]      -> {: .info}    (blue)
[!TIP]       -> {: .tip}     (green)
[!IMPORTANT] -> {: .info}    (blue)
[!WARNING]   -> {: .warning} (yellow)
[!CAUTION]   -> {: .error}   (red)
```

<!-- /@doc DryDoc.Transformations.github_admonitions_to_ex_doc_syntax -->

Examples:

> [!NOTE]
> This will be displayed as a blue `.info` on hexdocs.pm with title text `Note`.

> [!TIP]
> This will be displayed as a green `.tip` on hexdocs.pm with title text `Tip`.

> [!IMPORTANT]
> This will be displayed as a blue `.info` on hexdocs.pm with title text `Important`.

> [!WARNING]
> This will be displayed as a yellow `.warning` on hexdocs.pm with title text `Warning`.

> [!CAUTION]
> This will be displayed as a red `.error` on hexdocs.pm with title text `Caution`.

<!-- @doc DryDoc.Transformations.github_admonitions_to_ex_doc_syntax -->

**References:**
- https://ex-doc.hexdocs.pm/readme.html#admonition-blocks
- https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax#alerts

<!-- /@doc DryDoc.Transformations.github_admonitions_to_ex_doc_syntax -->

## Extras

```diff
# mix.exs

defmodule YourApp.MixProject do
  ...

  defp docs() do
    [
      ...
+++   before_closing_head_tag: &DryDoc.before_closing_head_tag_hide_pages_tab/1,
    ]
  end
end
```

For simple projects that don't have any "extras" to live in the "Pages" tab on the
generated Hexdocs site, it can feel simpler and clearer to hide this tab entirely.
Docs then live in a single place: the `@moduledoc` of the main module of the project.
Add `&DryDoc.before_closing_head_tag_hide_pages_tab/1` to your `docs()` in `mix.exs`
to hide the "Pages" tab.

```diff
# mix.exs

defmodule YourApp.MixProject do
  ...

  defp docs() do
    [
      ...
+++   before_closing_body_tag: &DryDoc.before_closing_body_tag_expand_sections_list/1
    ]
  end
end
```

When your Hexdocs site by default lands on the main project module, and your README
is shown there via the `@moduledoc`, it can be beneficial to auto-expand the
"Sections" list in the left sidebar to give a visible "table of contents" of your
docs right off the bat (and also let readers easily navigate to a specific section,
if they wish).
Add `&DryDoc.before_closing_body_tag_expand_sections_list/1` to your `docs()` in
`mix.exs` to automatically expand the "Sections" list on page load and when the
sidebar is opened on mobile devices.

### Extras Before / After

![Extras before & after screenshots](https://raw.githubusercontent.com/e2enterprises/dry_doc/refs/heads/main/priv/static/images/extras-before-after.png)

## Prior Art

Inspired by [Vapor's](https://github.com/elixir-toniq/vapor/blob/main/lib/vapor.ex)
moduledoc style, and
[this forum post](https://forum.elixirforum.com/t/ex-doc-how-to-configure-so-it-lands-in-the-readme-md/53244/4)
pointing to it.

<!-- /@moduledoc DryDoc -->

## License

MIT
