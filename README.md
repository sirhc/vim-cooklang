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

## Limitations

* An amount (`{...}`) must be on one line.
* Emphasis in notes covers the common cases, not every CommonMark rule.

## Tests

```sh
test/run.sh
```
