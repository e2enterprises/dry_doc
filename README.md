# DryDoc

<!-- @moduledoc DryDoc -->

_**Docs everywhere, without the repetition.**_
_Seamlessly manage content between [GitHub.com](https://github.com), [Hex.pm](https://hex.pm/), and [Hexdocs.pm](https://hexdocs.pm/)._
_Transformations fix links and Markdown admonitions blocks so they work across all three._

[![format](https://github.com/e2enterprises/dry_doc/workflows/format/badge.svg)](https://github.com/e2enterprises/dry_doc/actions)
[![dialyzer](https://github.com/e2enterprises/dry_doc/workflows/dialyzer/badge.svg)](https://github.com/e2enterprises/dry_doc/actions)
[![latest release](https://img.shields.io/github/release/e2enterprises/dry_doc.svg)](https://github.com/e2enterprises/dry_doc/releases/latest)
[![license](https://img.shields.io/github/license/e2enterprises/dry_doc.svg?color=blue)](https://github.com/e2enterprises/dry_doc/blob/master/LICENSE)
[![create! don't generate](https://raw.githubusercontent.com/e2enterprises/zmex/refs/heads/main/priv/static/images/create-dont-generate.svg)](https://createdontgenerate.com)

Write great docs that work on both [GitHub.com](https://github.com) and
[Hexdocs.pm](https://hexdocs.pm/). DryDoc fluidly manages content between READMEs and
`@doc` or `@moduledoc` comments in your source code, with zero overhead at compile
time.\
From there, the wonderful [ExDoc](https://ex-doc.hexdocs.pm/) will build an entire
docs site for publication on [Hexdocs.pm](https://hexdocs.pm/).

> [!NOTE]
> DryDoc transforms links to section-headings within Markdown so these links work
> consistently across GitHub, [Hex.pm](https://hex.pm/), and [Hexdocs.pm](https://hexdocs.pm/).
> See [_**Internal Links**_](#internal-links) for more information.

> [!TIP]
> DryDoc also translates Markdown [admonitions / callouts](#admonitions) using
[GitHub-flavored markdown](https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax#alerts)
syntax into forms that work on [Hexdocs.pm](https://hexdocs.pm/)
(ExDoc uses
[a different syntax](https://ex-doc.hexdocs.pm/readme.html#admonition-blocks)).
> See [_**Admonition Blocks**_](#admonition-blocks) for more information.

## Installation

Add `{:dry_doc, "~> 0.1.2"}` to your list of dependencies in `mix.exs`, then run `mix deps.get`.

## Usage

Write a `README.md` file. Then, in any module, either:
```elixir
# A. Use the macros:

defmodule Your.Module do
  import DryDoc

  @moduledoc doc_from_readme()

  @doc doc_from_readme(function: :your_func)

  def your_func() do
    ...
  end

  @doc doc_from_file("SOME_OTHER_FILE.md", function: :your_other_func, arity: 1)

  def your_other_func(arg1) do
    ...
  end

  @doc doc_from_file("SOME_OTHER_FILE.md", function: :your_other_func, arity: 2)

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
  # OR, @moduledoc DryDoc.from_readme(Your.Module, function: :your_func)

  def your_func() do
    ...
  end

  @doc Your.Module |> DryDoc.from_file("SOME_OTHER_FILE.md", function: :your_other_func, arity: 1)

  def your_other_func(arg1) do
    ...
  end

  @doc DryDoc.from_file("SOME_OTHER_FILE.md", Your.Module, function: :your_other_func, arity: 2)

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

## Internal Links

<!-- @doc DryDoc.Transformations.rewrite_internal_links_for_ex_doc -->

Links of the form `[link title](#section-title)`, which normally move the page to a
specific section within a Markdown document, work in slightly different ways between
[GitHub](https://github.com), [Hex.pm](https://hex.pm), and [Hexdocs.pm](https://hexdocs.pm):

- On [GitHub](https://github.com), internal links work as expected. A Markdown link
`[link title](#section-title)` will move the page to a section with Markdown header
`## Section Title`.

- On [Hex.pm](https://hex.pm), the prefix `user-content-` is added to the section ID
attribute when Markdown is rendered. DryDoc adds this prefix to internal links within
the Markdown it processes, so they continue to link to appropriate sections.

- On [Hexdocs.pm](https://hexdocs.pm), no ID attribute is rendered with section
headers, which makes it impossible for internal links to reference them. DryDoc adds
an invisible `<span id="user-content-section-title"></span>` element above each
section header (`user-content-` prefix is included so links transformed for
[Hex.pm](https://hex.pm) also work on [Hexdocs.pm](https://hexdocs.pm).

Disable internal link transformations by passing `link_transform: false`
as an option anywhere you call DryDoc:
```elixir
@moduledoc doc_from_readme(link_transform: false)
@doc doc_from_file("SOME_OTHER_FILE.md", :your_other_func, 2, link_transform: false)
# or without macros,
@moduledoc Your.Module |> DryDoc.from_readme(link_transform: false)
@doc DryDoc.from_file("SOME_OTHER_FILE.md", Your.Module, :your_other_func, 2, link_transform: false)
# etc.
```

To disable all transformations at once, instead use `transform: false`.

<!-- /@doc DryDoc.Transformations.rewrite_internal_links_for_ex_doc -->

## Admonition Blocks

<!-- @doc DryDoc.Transformations.github_admonitions_to_ex_doc_syntax -->

GitHub-flavored Markdown and ExDoc use different syntax for Admonitions,
aka "alerts", "callouts", "tips", or "notes". This transformation replaces
all GitHub admonition syntax with an alternate form compatible with ExDoc.

GitHub<>ExDoc style mappings (imperfect because admonition types don't match):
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

Disable admonition transformations by passing `admonition_transform: false` as an
option anywhere you call DryDoc:
```elixir
@moduledoc doc_from_readme(admonition_transform: false)
@doc doc_from_file("SOME_OTHER_FILE.md", :your_other_func, 2, admonition_transform: false)
# or without macros,
@moduledoc Your.Module |> DryDoc.from_readme(admonition_transform: false)
@doc DryDoc.from_file("SOME_OTHER_FILE.md", Your.Module, :your_other_func, 2, admonition_transform: false)
# etc.
```

To disable all transformations at once, instead use `transform: false`.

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
