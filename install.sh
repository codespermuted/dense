#!/usr/bin/env bash
# Install the dense skill into ~/.claude/skills/dense/.
# Idempotent: re-running overwrites with the latest SKILL.md.
set -euo pipefail

SKILL_DIR="${HOME}/.claude/skills/dense"
# NOTE: replace <YOUR_GITHUB_USERNAME> after pushing — until then only local-clone install works.
RAW_URL="https://raw.githubusercontent.com/<YOUR_GITHUB_USERNAME>/dense/main/SKILL.md"

mkdir -p "${SKILL_DIR}"

# Running from a local clone (./install.sh): copy the local SKILL.md.
# Running via `curl | bash`: BASH_SOURCE is empty -> fetch from GitHub.
src="${BASH_SOURCE[0]:-}"
if [[ -n "${src}" && -f "$(dirname "${src}")/SKILL.md" ]]; then
  cp "$(dirname "${src}")/SKILL.md" "${SKILL_DIR}/SKILL.md"
  echo "dense installed (local copy) -> ${SKILL_DIR}/SKILL.md"
else
  curl -fsSL "${RAW_URL}" -o "${SKILL_DIR}/SKILL.md"
  echo "dense installed (from GitHub) -> ${SKILL_DIR}/SKILL.md"
fi

echo "Trigger: /dense (or 'be dense'). Off: 'stop dense'."
