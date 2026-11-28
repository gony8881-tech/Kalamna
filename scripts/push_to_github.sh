#!/usr/bin/env bash
set -euo pipefail
# Usage: ./scripts/push_to_github.sh <github-username> <repo-name>
USER="${1:?github username required}"
REPO="${2:?repo name required}"
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/${USER}/${REPO}.git"
git push -u origin main
echo "Pushed. Open: https://github.com/${USER}/${REPO}/actions"
