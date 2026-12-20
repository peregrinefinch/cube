#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
mkdir "$scratch/src"
cat > "$scratch/pooka.toml" <<MANIFEST
name = "cube_probe"
version = "1.0.0"

[dependencies]
cube = { path = "$root" }
pooka_stdlib = ">= 0.5.0 and < 1.0.0"
MANIFEST
cp "$root/test/fixtures/native.pooka.in" "$scratch/src/main.pooka"
cd "$scratch"
pooka run > demo.ssa
qbe -o demo.s demo.ssa
cc demo.s -o demo
test "$(./demo)" = 42
printf 'Cube generated a native program that printed 42.\n'
extract() {
  awk -v fence='```'"$1" -v wanted="$2" '
    $0 == fence { count++; inside=(count == wanted); next }
    $0 == "```" { inside=0 }
    inside
  ' "$3"
}

run_documented() {
  extract pooka "$2" "$root/$1" > src/main.pooka
  test -s src/main.pooka
  pooka run > demo.ssa
  qbe -o demo.s demo.ssa
  cc demo.s -o demo
  output=$(./demo)
  test "$output" = "$3"
  if [ "$1" = docs/guide.md ]; then
    expected=$(extract qbe "$2" "$root/$1")
    test -n "$expected"
    printf '%s\n' "$expected" > expected.ssa
    printf '%s\n' "$(cat demo.ssa)" > actual.ssa
    diff -u expected.ssa actual.ssa
  fi
}

run_documented README.md 1 ''
run_documented docs/guide.md 1 'Hello from Cube'
run_documented docs/guide.md 2 ''
