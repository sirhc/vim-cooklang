#!/bin/sh
# Run the syntax tests: test/run.sh
cd "$(dirname "$0")/.." || exit 1
exec vim -Nu NONE -i NONE -n -es -S test/syntax.vim
