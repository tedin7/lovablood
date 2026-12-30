#!/bin/sh
# The first half of scripts/build.sh: the program, and what only a change to the code changes. The
# Dockerfile runs it before it copies the rest, so an update of the documents doesn't compile again.
# A new top folder that this needs has to be copied there too.
set -eu
# Blood refuses a cache that others can write to.
umask 022
cd "$(dirname "$0")/.."
VERSION=0.0.28
BLOOD=${BLOOD:-"$HOME/.blood/toolchains/v$VERSION/blood"}
[ -x "$BLOOD" ] || { echo "Blood $VERSION is missing. Run scripts/install-blood.sh first." >&2; exit 1; }
export BLOOD_TOOLCHAIN=local
"$BLOOD" pkg fetch

# The interface uses the same browser glue as every app, with its own package name.
for f in web smoke_tests; do sed 's/app\./studio./g' "starter/web/$f.blood" > "studio/web/$f.blood"; done

mkdir -p dist/share/studio dist/share/vein
"$BLOOD" build web --cdylib --target wasm32-unknown-unknown -o dist/share/studio/app.wasm
"$BLOOD" build cli -o dist/lovablood
cp studio/web/style.css studio/web/hanken-grotesk* studio/web/duel.png dist/share/studio/
cp vein/*.blood vein/host.js dist/share/vein/
rm -rf dist/share/starter && cp -r starter dist/share/starter && rm -rf dist/share/starter/vein dist/share/starter/.db

# The packages, for the Lab: it builds without the network (cli/lab.blood).
if ! cmp -s package.lock dist/share/pkgs/package.lock; then
  # Blood wants its cache outside of the checkout.
  HOLD=$(mktemp -d)
  BLOOD_PKG_CACHE="$HOLD/pkgs" "$BLOOD" pkg fetch >/dev/null
  rm -rf "$HOLD/pkgs/git" dist/share/pkgs
  cp -R "$HOLD/pkgs" dist/share/pkgs && cp package.lock dist/share/pkgs/
  rm -rf "$HOLD"
fi
