#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

GH="${GH_BIN:-/tmp/gh_2.74.2_macOS_arm64/bin/gh}"
if [ ! -x "$GH" ]; then
  GH="$(command -v gh || true)"
fi
if [ -z "$GH" ]; then
  echo "GitHub CLI (gh) not found. Install from https://cli.github.com/"
  exit 1
fi

if ! "$GH" auth status >/dev/null 2>&1; then
  echo "Log in to GitHub first:"
  "$GH" auth login
fi

REPO_NAME="${1:-WebsiteInternationalFood}"
VISIBILITY="${2:-public}"

if git remote get-url origin >/dev/null 2>&1; then
  echo "Remote 'origin' already exists. Pushing..."
  git push -u origin main
else
  echo "Creating GitHub repo '$REPO_NAME' and pushing..."
  "$GH" repo create "$REPO_NAME" --"$VISIBILITY" --source=. --remote=origin --push
fi

OWNER="$("$GH" api user --jq .login)"
REPO="$("$GH" repo view --json name --jq .name)"

echo ""
echo "Enabling GitHub Pages..."
"$GH" api "repos/${OWNER}/${REPO}/pages" \
  -X POST \
  -f "build_type=legacy" \
  -f "source[branch]=main" \
  -f "source[path]=/" \
  2>/dev/null || "$GH" api "repos/${OWNER}/${REPO}/pages" \
  -X PUT \
  -f "build_type=legacy" \
  -f "source[branch]=main" \
  -f "source[path]=/"

echo ""
echo "Done. Your site will be live in 1–2 minutes at:"
echo "  https://${OWNER}.github.io/${REPO}/"
echo ""
echo "If Pages is not enabled yet, open:"
echo "  https://github.com/${OWNER}/${REPO}/settings/pages"
echo "  → Source: Deploy from branch → main → / (root)"
