#!/usr/bin/env bash
# Rewrites the list between the "repos" markers in README.md.
set -euo pipefail
export OWNER="${OWNER:-aaronopdyke}"

list=$(gh api --paginate "users/$OWNER/repos?type=owner&sort=full_name&per_page=100" --jq '
  .[]
  | select((.private or .fork or .archived or .name == env.OWNER) | not)
  | "- [\(.name)](\(.html_url))"
    + (if (.description // "") != "" then ": \(.description)" else "" end)
    + (if (.homepage // "") != "" then " ([website](\(.homepage)))" else "" end)')

[ -n "$list" ] || { echo "No repos returned; README left unchanged." >&2; exit 1; }
grep -q '<!-- repos:start -->' README.md && grep -q '<!-- repos:end -->' README.md \
  || { echo "Markers missing from README.md" >&2; exit 1; }

LIST="$list" awk '
  /<!-- repos:start -->/ { print; print ENVIRON["LIST"]; skip = 1; next }
  /<!-- repos:end -->/   { skip = 0 }
  !skip' README.md > README.tmp
mv README.tmp README.md
