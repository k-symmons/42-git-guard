#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-$HOME/42}"
TARGET_DIR="${TARGET_DIR/#\~/$HOME}"
TARGET_DIR="${TARGET_DIR%/}/"
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
GITCONFIG_42="$HOME/.gitconfig-42"

chmod +x "$REPO_DIR/hooks/pre-commit" "$REPO_DIR/hooks/pre-push"

cat << EOF > "$GITCONFIG_42"
[core]
	hooksPath = $REPO_DIR/hooks
EOF

git config --global "includeIf.gitdir:${TARGET_DIR}.path" "$GITCONFIG_42"

echo "Installed 42-git-guard!"
echo "  Target directory : $TARGET_DIR"
echo "  Hooks path       : $REPO_DIR/hooks"
