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
for doc in README.md docs/guide.md; do
  awk '/^```pooka$/{inside=1; next} /^```$/{inside=0} inside' "$root/$doc" > src/main.pooka
  pooka run > demo.ssa
  qbe -o demo.s demo.ssa
  cc demo.s -o demo
  ./demo
done
