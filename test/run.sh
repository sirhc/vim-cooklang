#!/bin/sh
# Run the tests: test/run.sh
# The linter tests need ALE: set ALE_PATH if it isn't in the usual place.
cd "$(dirname "$0")/.." || exit 1

ALE_PATH=${ALE_PATH:-$HOME/.vim/pack/plugins/start/ale}
export ALE_PATH

# The two suites are independent, so run them side by side. Each writes to its
# own file, to keep their messages from getting mixed up.
out=$(mktemp -d) || exit 1
trap 'rm -rf "$out"' EXIT

vim -Nu NONE -i NONE -n -es -S test/syntax.vim >"$out/syntax" &
syntax=$!
ale=
if [ -d "$ALE_PATH" ]; then
  vim -Nu NONE -i NONE -n -es -S test/ale.vim </dev/null >"$out/ale" &
  ale=$!
else
  echo "ALE not found, linter tests skipped"
fi

status=0
wait "$syntax" || status=1
[ -z "$ale" ] || wait "$ale" || status=1
cat "$out"/*
exit "$status"
