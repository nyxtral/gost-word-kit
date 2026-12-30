#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_NAME="gost-word-kit"
TARGET_DIR="${HOME}/.gemini/config/plugins/${PLUGIN_NAME}"
SKIP_SYSTEM_TOOLS=0

if [[ "${1:-}" == "--skip-system-tools" ]]; then
  SKIP_SYSTEM_TOOLS=1
fi

echo "=== 1. Installing Antigravity plugin to ${TARGET_DIR} ==="
mkdir -p "${TARGET_DIR}"
REAL_SRC="$(cd "${REPO_DIR}" && pwd -P)"
REAL_DST="$(cd "${TARGET_DIR}" && pwd -P)"

if [[ "${REAL_SRC}" == "${REAL_DST}" ]]; then
  echo "[OK] Repo is already in the Antigravity plugins directory; skipping copy."
else
  for item in plugin.json README.md requirements.txt rules skills; do
    rm -rf "${TARGET_DIR:?}/${item}"
    cp -R "${REPO_DIR}/${item}" "${TARGET_DIR}/${item}"
  done
  echo "[OK] Plugin files copied."
fi

echo ""
echo "=== 2. Installing Python dependencies ==="
if command -v python3 >/dev/null 2>&1; then
  python3 -m pip install --quiet -r "${REPO_DIR}/requirements.txt"
  echo "[OK] Python packages installed."
else
  echo "[WARN] python3 not found. Install Python 3.11+ first."
fi

echo ""
echo "=== 3. Installing Node.js docx package ==="
if command -v npm >/dev/null 2>&1; then
  if ! node -e "require('docx')" >/dev/null 2>&1; then
    npm install -g docx --silent
  fi
  echo "[OK] Node.js docx ready."
else
  echo "[WARN] Node.js / npm not found. Needed for generating new .docx via docx-js."
fi

if [[ "${SKIP_SYSTEM_TOOLS}" -eq 0 ]]; then
  echo ""
  echo "=== 4. Checking system CLI tools (pandoc, LibreOffice, Poppler) ==="
  if command -v brew >/dev/null 2>&1; then
    command -v pandoc >/dev/null 2>&1 || brew install pandoc
    command -v pdftoppm >/dev/null 2>&1 || brew install poppler
    command -v soffice >/dev/null 2>&1 || brew install --cask libreoffice
  else
    for cmd in pandoc soffice pdftoppm; do
      if ! command -v "${cmd}" >/dev/null 2>&1; then
        echo "[MISSING] ${cmd} — install via your package manager (e.g. sudo apt install pandoc libreoffice poppler-utils)"
      fi
    done
  fi
fi

echo ""
echo "=== 5. Verification summary ==="
check() {
  local label="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    echo "[OK] ${label}"
  else
    echo "[MISSING] ${label}"
  fi
}

check "Plugin manifest" test -f "${TARGET_DIR}/plugin.json"
check "Rules (AGENTS.md)" test -f "${TARGET_DIR}/rules/AGENTS.md"
check "Skills (4)" bash -c "test -f '${TARGET_DIR}/skills/docx/SKILL.md' && test -f '${TARGET_DIR}/skills/word-formula-omml/SKILL.md' && test -f '${TARGET_DIR}/skills/humanizer/SKILL.md' && test -f '${TARGET_DIR}/skills/guap-vkr/SKILL.md'"
check "Python (lxml, defusedxml, python-docx)" python3 -c "import lxml, defusedxml, docx"
check "Pandoc" command -v pandoc
check "LibreOffice (soffice)" command -v soffice
check "Poppler (pdftoppm)" command -v pdftoppm

echo ""
echo "Done. Antigravity discovers the plugin automatically on the next turn."
