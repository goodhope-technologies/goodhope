#!/usr/bin/env bash
# Regenerates the QuestHold legal pages from the app's own text at one commit of the QuestHold source repo, with that
# repo's own builder (QuestHoldAI/tool/legal_site/publish.sh --build-only): questhold/privacy.html, terms.html,
# privacy_es.html, terms_es.html, the questhold/privacy/ and questhold/terms/ copies, the questhold/join/ and
# questhold/world/ pages and the two .well-known app-link files. Builds into THIS site checkout from a clean, temporary
# sparse worktree of the commit (never the source repo's working tree). Commits nothing, pushes nothing.
#
#   bash tools/regen_legal.sh                 the app's text on origin/master
#   bash tools/regen_legal.sh <ref>           any commit, tag or branch (for example the release candidate)
#   QH_SRC=<path> bash tools/regen_legal.sh   the source repo (default C:/SourceControl)
#
# Needs Python with the "markdown" package (the builder's only dependency).
set -euo pipefail
site="$(cd "$(dirname "$0")/.." && pwd)"
src="${QH_SRC:-C:/SourceControl}"
ref="${1:-origin/master}"
git -C "$src" fetch -q origin
sha="$(git -C "$src" rev-parse --verify "$ref^{commit}")"
tmp="$(mktemp -d)"; command -v cygpath >/dev/null && tmp="$(cygpath -m "$tmp")"  # Git for Windows needs a drive path
wt="$tmp/qh_legal_src"
cleanup() { git -C "$src" worktree remove --force "$wt" >/dev/null 2>&1 || true; rm -rf "$tmp"; }
trap cleanup EXIT
git -C "$src" worktree add -q --no-checkout --detach "$wt" "$sha"
git -C "$wt" sparse-checkout init --no-cone
MSYS_NO_PATHCONV=1 git -C "$wt" sparse-checkout set \
  '/QuestHoldAI/store/web/' '/QuestHoldAI/tool/legal_site/' '/QuestHoldAI/app/assets/legal/' '/QuestHoldAI/docs/'
git -C "$wt" checkout -q --detach "$sha"
test -f "$wt/QuestHoldAI/tool/legal_site/publish.sh" || { echo "regen_legal: no publish.sh at $sha" >&2; exit 1; }
bash "$wt/QuestHoldAI/tool/legal_site/publish.sh" --build-only "$site"
echo
echo "Built from $ref ($sha). Dates now on the pages:"
for f in privacy terms privacy_es terms_es; do
  printf '  %-12s %s\n' "$f" "$(grep -o -m1 -E '<strong>(Last updated|Última actualización):</strong> [^<]*' "$site/questhold/$f.html" | sed 's/<[^>]*>//g')"
done
cmp -s "$site/questhold/privacy.html" "$site/questhold/privacy/index.html" && cmp -s "$site/questhold/terms.html" "$site/questhold/terms/index.html" \
  && echo "  privacy/ and terms/ copies match." || { echo "regen_legal: a folder copy differs" >&2; exit 1; }
git -C "$site" status --short
