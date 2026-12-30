#!/bin/sh
# Tests and builds the page at lovablood.dev into dist/landing: static files that any web host can serve.
# The page is an app like any other, so it is put together from the starter's parts.
set -eu
cd "$(dirname "$0")/.."
VERSION=0.0.28
BLOOD=${BLOOD:-"$HOME/.blood/toolchains/v$VERSION/blood"}
[ -x "$BLOOD" ] || { echo "Blood $VERSION is missing. Run scripts/install-blood.sh first." >&2; exit 1; }
export BLOOD_TOOLCHAIN=local

SRC=dist/landing-src
OUT=$PWD/dist/landing
mkdir -p "$SRC/app"
rm -rf "$SRC/vein" "$SRC/web" "$SRC/page" "$OUT"
cp -r vein starter/web landing/page "$SRC/"
cp landing/workspace.blood "$SRC/"
cp starter/app/package.blood landing/*.blood "$SRC/app/"
rm "$SRC/app/workspace.blood"
quote() { sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/\$/$$/g' -e 's/$/\\n/' | tr -d '\n'; }
# The Code view shows the source that is compiled: each part of apps.blood becomes a constant.
{
  echo 'namespace app'
  for app in tips pour dinner; do
    printf 'const %s_SOURCE: str = "' "$(echo "$app" | tr a-z A-Z)"
    awk -v want="// App: $app" '/^\/\/ App: /{on = ($0 == want); next} on' landing/apps.blood |
      quote
    echo '"'
  done
  # The page hands llms.txt to machines. "Who is Ash?" stays a surprise: only the file itself answers it.
  printf 'const FOR_MACHINES: str = "'
  awk '/^## /{ash = ($0 == "## Who is Ash?")} !ash' llms.txt | quote
  echo '"'
} > "$SRC/app/sources.blood"
cp -r landing/public "$OUT"
# The film is too heavy for main, which every install downloads. It is kept on gh-pages, and each build takes it from there.
git rev-parse -q --verify origin/gh-pages:film >/dev/null || git fetch -q --depth 1 origin +gh-pages:refs/remotes/origin/gh-pages || true
git archive origin/gh-pages film/lovablood-4k.mp4 film/lovablood-1080p.mp4 | tar -xf - -C "$OUT" ||
  { echo "The film is missing. Run: git fetch origin +gh-pages:refs/remotes/origin/gh-pages" >&2; exit 1; }
# The one-line installer is served from the site: https://lovablood.dev/install.sh
cp landing/style.css vein/host.js install.sh "$OUT/"
scripts/llms.sh "$OUT"

cd "$SRC"
"$BLOOD" test
"$BLOOD" build web --cdylib --target wasm32-unknown-unknown -o "$OUT/app.wasm"
"$BLOOD" build page -o page.bin
./page.bin > "$OUT/index.html"
cd ../..
scripts/site.sh "$OUT" "$SRC/page.bin"
echo "Built dist/landing. Look at it with: python3 -m http.server -d dist/landing"
