# vim-cooklang

Vim syntax highlighting for [Cooklang](https://cooklang.org/), the markup
language for recipes.

It follows the current [specification](https://github.com/cooklang/spec):

* ingredients, cookware, and timers, including optional ones (`@?thyme`)
* quantities, ranges, units, fixed amounts (`{=1%tsp}`), and preparations
* references to other recipes (`@./sauces/Hollandaise{}`)
* YAML front matter, and the older `>> key: value` metadata
* sections, notes (with their Markdown formatting), and comments

Both `.cook` recipes and `.menu` meal plans are recognized.

## Installation

Use your favorite plugin manager, or Vim's built-in packages:

```sh
git clone https://github.com/sirhc/vim-cooklang \
  ~/.vim/pack/syntax/start/cooklang
```

## Colors

Every highlight group starts with `cook` and links to a standard group. To
change one, link it to something else in your `.vimrc`:

```vim
highlight link cookIngredient Statement
```

The groups are listed at the end of [syntax/cook.vim](syntax/cook.vim).

## Linting with ALE

With [ALE](https://github.com/dense-analysis/ale) and the
[`cook`](https://github.com/cooklang/cookcli) command installed, recipes are
checked as you edit by the language server built into `cook`. There is nothing
to configure.

`cook lsp` currently reports `Unknown timer unit` for every timer with a unit,
even `~{5%minutes}`
([cookcli#643](https://github.com/cooklang/cookcli/issues/643)). Until that is
fixed, you can hide the server's messages and keep its other features:

```vim
let g:ale_linters_ignore = {'cook': ['cook']}
```

If `cook` isn't in your `PATH`:

```vim
let g:ale_cook_cook_executable = '/path/to/cook'
```

The recipe collection is the nearest directory with a `config/aisle.conf` or
`config/pantry.conf`, then the git repository, then the recipe's own directory.
To choose it yourself:

```vim
let g:ale_root = {'cook': '/path/to/recipes'}
```

## Limitations

* An amount (`{...}`) must be on one line.
* Emphasis in notes covers the common cases, not every CommonMark rule.

## Tests

```sh
test/run.sh
```
