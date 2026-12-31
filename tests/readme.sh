#!/bin/sh
# Runs the first program of README.md as a program outside of plot would be, and
# looks for its names in the picture it writes.
set -e
here=$(cd "$(dirname "$0")/.." && pwd)
to=$(mktemp -d)
trap 'rm -rf "$to"' EXIT
awk '/^```nox$/ { on = 1; next } /^```$/ { if (on) exit } on' "$here/README.md" > "$to/program.nox"
cp -r "$here" "$to/plot"
echo 'deps := .{ .plot = .{ .path = "plot" } };' > "$to/build.nox"
cd "$to"
nox run program.nox
grep -q "<title>A cup of coffee cools to the room's temperature</title>" coffee.svg || { echo "README.md: no picture"; exit 1; }
cmp -s coffee.svg "$here/docs/pictures/coffee.svg" || echo "README.md: the picture beside the program looks different now"
echo "README.md: ok"
