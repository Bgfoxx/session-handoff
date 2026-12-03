#!/usr/bin/env bash
# Install the session-handoff and session-resume skills.
#
#   ./install.sh                     -> both skills into ~/.claude/skills   (Claude Code, all projects)
#   ./install.sh --project           -> both skills into ./.claude/skills   (Claude Code, this repo only)
#   ./install.sh session-resume      -> install only the named skill
#   ./install.sh --force             -> overwrite an existing install
#   ./install.sh --zip               -> build dist/<skill>.zip for uploading to the Claude apps
#
set -euo pipefail

ALL_SKILLS=(session-handoff session-resume)
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills"
DEST="${HOME}/.claude/skills"
SCOPE="user"
FORCE=0
ZIP=0
SELECTED=()

while [ $# -gt 0 ]; do
  case "$1" in
    --project) DEST="$(pwd)/.claude/skills"; SCOPE="project"; shift ;;
    --force)   FORCE=1; shift ;;
    --zip)     ZIP=1; shift ;;
    -h|--help) sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    session-handoff|session-resume) SELECTED+=("$1"); shift ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

[ ${#SELECTED[@]} -eq 0 ] && SELECTED=("${ALL_SKILLS[@]}")

for SKILL in "${SELECTED[@]}"; do
  if [ ! -f "${SRC}/${SKILL}/SKILL.md" ]; then
    echo "  ! ${SRC}/${SKILL}/SKILL.md not found" >&2
    exit 1
  fi
done

if [ "$ZIP" -eq 1 ]; then
  command -v zip >/dev/null || { echo "  ! zip is not installed" >&2; exit 1; }
  OUT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/dist"
  mkdir -p "$OUT"
  for SKILL in "${SELECTED[@]}"; do
    rm -f "${OUT}/${SKILL}.zip"
    (cd "$SRC" && zip -qr "${OUT}/${SKILL}.zip" "$SKILL")
    echo "  + ${OUT}/${SKILL}.zip"
  done
  echo
  echo "Upload each zip as a custom skill in the Claude app."
  echo "Edit the 'Your setup' block in each SKILL.md before zipping if you want it customized."
  exit 0
fi

for SKILL in "${SELECTED[@]}"; do
  if [ -e "${DEST}/${SKILL}" ] && [ "$FORCE" -eq 0 ]; then
    echo "  = ${SKILL} already exists at ${DEST}/${SKILL} (use --force to overwrite)"
    continue
  fi
  mkdir -p "${DEST}/${SKILL}"
  cp "${SRC}/${SKILL}/SKILL.md" "${DEST}/${SKILL}/SKILL.md"
  echo "  + ${SKILL} -> ${DEST}/${SKILL}/SKILL.md"
done

echo
echo "Installed at ${SCOPE} scope. Start a new Claude Code session, then run"
echo "/session-handoff or /session-resume to confirm they registered."
echo
echo "Next: edit the 'Your setup' block at the top of each SKILL.md."
