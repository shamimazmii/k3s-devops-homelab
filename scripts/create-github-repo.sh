#!/usr/bin/env bash
set -euo pipefail

REPO_NAME="${1:-k3s-devops-homelab}"
VISIBILITY="${2:-public}"

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI 'gh' is required. Install it first: https://cli.github.com/"
  exit 1
fi

gh repo create "$REPO_NAME" --"$VISIBILITY" --source=. --remote=origin --push
