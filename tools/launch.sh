#!/usr/bin/env bash
# THE LAUNCH SWITCH for both pages (index.html and questhold/index.html): each <body> carries data-launch="soon"
# ("Coming soon to Google Play and the App Store") or data-launch="live" (the store links). Flip it at approval:
#
#   bash tools/launch.sh live      both pages show the store links
#   bash tools/launch.sh soon      both pages say "Coming soon"
#
# By hand it is the same one attribute on each page's <body>. Commits nothing.
set -euo pipefail
site="$(cd "$(dirname "$0")/.." && pwd)"
to="${1:?usage: launch.sh live|soon}"
case "$to" in live) from=soon ;; soon) from=live ;; *) echo "usage: launch.sh live|soon" >&2; exit 2 ;; esac
for f in index.html questhold/index.html; do
  sed -i "s/<body data-launch=\"$from\"/<body data-launch=\"$to\"/" "$site/$f"
  grep -q "<body data-launch=\"$to\"" "$site/$f" || { echo "launch.sh: $f has no <body data-launch=\"$to\">" >&2; exit 1; }
  echo "$f: data-launch=\"$to\""
done
