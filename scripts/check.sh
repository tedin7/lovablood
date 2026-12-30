#!/bin/sh
# Everything a change must pass. The tests in tests/ need Node 22 and Playwright.
set -eu
cd "$(dirname "$0")/.."
BLOOD=${BLOOD:-"$HOME/.blood/toolchains/v0.0.28/blood"}
export BLOOD_TOOLCHAIN=local
scripts/build.sh
scripts/landing.sh
"$BLOOD" check
"$BLOOD" test
tests/lob.sh
node scripts/reference.mjs --check
node tests/site.mjs
node tests/site_server.mjs
node tests/npm.mjs
node tests/cleanup.mjs
node tests/harness.mjs
node tests/browser.mjs
node tests/look.mjs
node tests/polish.mjs
node tests/disabled.mjs
node tests/access.mjs
node tests/question.mjs
node tests/files.mjs
node tests/pictures.mjs
node tests/search.mjs
node tests/share.mjs
node tests/git.mjs
node tests/github.mjs
node tests/panels.mjs
node tests/pages.mjs
node tests/oauth.mjs
node tests/routes.mjs
node tests/phone.mjs
node tests/publish.mjs
node tests/disk.mjs
node tests/remove.mjs
node tests/renew.mjs
node tests/lab.mjs
node tests/lab_move.mjs
node tests/mcp.mjs
node tests/examples.mjs
node tests/data.mjs
node tests/live.mjs
node tests/private_files.mjs
node tests/shop.mjs
node tests/jobs.mjs
node tests/checks.mjs
node tests/signin.mjs
node tests/measure.mjs
if command -v claude >/dev/null; then node tests/claude_code.mjs; else echo "skipped: Claude Code is not installed"; fi
