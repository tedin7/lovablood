#!/bin/sh
# Installs the Blood release that Lovablood is pinned to, from Blood's own GitHub release.
set -eu
VERSION=0.0.28
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64|Linux-aarch64|Darwin-arm64) ;;
  *) echo "Blood $VERSION has no build for this computer." >&2; exit 1 ;;
esac
FILE=$(mktemp)
trap 'rm -f "$FILE"' EXIT
curl -fsSL "https://raw.githubusercontent.com/anomalyco/blood/v$VERSION/tools/install/install.sh" -o "$FILE"
sh "$FILE" --version "$VERSION"
