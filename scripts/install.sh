#!/usr/bin/env bash
# install.sh — copy this skill into a DSH skills root (idempotent)
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
name="archify-diagram-playbook"
dest="${DSH_HOME:-$HOME/.dsh}/skills/$name"

if [[ "${1:-}" == "--project" ]]; then
  dest="$PWD/.dsh/skills/$name"
fi

mkdir -p "$(dirname "$dest")"
rm -rf "$dest"
cp -R "$here" "$dest"
rm -rf "$dest/.git" "$dest/.gitignore" "$dest/.archify"

echo "installed: $dest"
echo "verify: the skill should appear in the next session's skill catalog"
