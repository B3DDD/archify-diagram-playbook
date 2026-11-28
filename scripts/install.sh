#!/usr/bin/env bash
# install.sh — copy this skill into any Agent host's skills directory (idempotent)
# 用法：
#   bash scripts/install.sh                       # DSH 用户级（$DSH_HOME 或 ~/.dsh）
#   bash scripts/install.sh --project             # 当前项目 .dsh/skills
#   bash scripts/install.sh --dest ~/.claude/skills/archify-diagram-playbook
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
name="archify-diagram-playbook"

dest="${DSH_HOME:-$HOME/.dsh}/skills/$name"
case "${1:-}" in
  --project) dest="$PWD/.dsh/skills/$name" ;;
  --dest)    dest="${2:?--dest needs a path}" ;;
  "")        ;;
  *)         echo "unknown option: $1" >&2; exit 1 ;;
esac

mkdir -p "$(dirname "$dest")"
rm -rf "$dest"
cp -R "$here" "$dest"
rm -rf "$dest/.git" "$dest/.gitignore" "$dest/.archify"

echo "installed: $dest"
echo "verify: the skill should appear in the host's skill catalog"
