#!/usr/bin/env bash
# Install skills from doniyor117/skills on macOS, Linux, or WSL.
#
#   ./install.sh --list
#   ./install.sh no-ai-slop               # one skill, to ~/.claude/skills
#   ./install.sh --workspace --force      # all skills, to ./.claude/skills
#   curl -fsSL https://raw.githubusercontent.com/doniyor117/skills/main/install.sh | bash -s -- --workspace
#
# Options: --workspace  install into ./.claude/skills instead of ~/.claude/skills
#          --target DIR install into DIR (overrides --workspace)
#          --list       show available skills and exit
#          --force      overwrite skills that are already installed
set -euo pipefail

REPO="doniyor117/skills"
REF="main"
scope="user"; target=""; list=0; force=0; names=()

while [ $# -gt 0 ]; do
  case "$1" in
    --workspace) scope="workspace" ;;
    --target) target="${2:?--target needs a directory}"; shift ;;
    --list) list=1 ;;
    --force) force=1 ;;
    -h|--help) sed -n '2,12p' "$0" 2>/dev/null | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "unknown option: $1" >&2; exit 2 ;;
    *) names+=("$1") ;;
  esac
  shift
done

tmp=""
cleanup() { if [ -n "$tmp" ]; then rm -rf "$tmp"; fi; }
trap cleanup EXIT

src=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "$(dirname "${BASH_SOURCE[0]}")/.claude-plugin/marketplace.json" ]; then
  src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
else
  tmp="$(mktemp -d)"
  echo "Downloading $REPO@$REF ..."
  curl -fsSL "https://github.com/$REPO/archive/refs/heads/$REF.tar.gz" | tar -xz -C "$tmp" --strip-components=1
  src="$tmp"
fi

available=()
for d in "$src"/*/; do
  [ -f "$d/SKILL.md" ] && available+=("$(basename "$d")")
done

if [ "$list" -eq 1 ]; then
  echo "Available skills:"; printf '  %s\n' "${available[@]}"; exit 0
fi

if [ -z "$target" ]; then
  if [ "$scope" = "workspace" ]; then target="$PWD/.claude/skills"; else target="$HOME/.claude/skills"; fi
fi

[ ${#names[@]} -eq 0 ] && names=("${available[@]}")
for n in "${names[@]}"; do
  case " ${available[*]} " in *" $n "*) ;; *) echo "Unknown skill '$n'. Available: ${available[*]}" >&2; exit 1 ;; esac
done

mkdir -p "$target"
for n in "${names[@]}"; do
  dest="$target/$n"
  if [ -e "$dest" ]; then
    if [ "$force" -ne 1 ]; then echo "skip   $n (already at $dest, use --force to overwrite)"; continue; fi
    rm -rf "$dest"
  fi
  cp -R "$src/$n" "$dest"
  echo "installed $n -> $dest"
done
