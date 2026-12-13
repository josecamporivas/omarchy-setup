#!/usr/bin/env bash

set -euo pipefail

if ! command -v mise &>/dev/null; then
    echo "Error: 'mise' is not found in your PATH." >&2
    echo "Install mise first, then re-run this script." >&2
    exit 1
fi

echo "Installing Bun via mise..."
mise use -g bun@latest

BASHRC="$HOME/.bashrc"
MARKER="# >>> bun setup >>>"

if grep -qF "$MARKER" "$BASHRC" 2>/dev/null; then
    echo "Bun shell configuration already present in $BASHRC."
    exit 0
fi

echo "Adding Bun shell configuration to $BASHRC..."
cat >>"$BASHRC" <<'EOF'

# >>> bun setup >>>
# Bun: mise provides the runtime; global packages stay in ~/.bun.
# Appended so mise's bun always wins over any stale standalone copy.
export BUN_INSTALL="$HOME/.bun"
case ":$PATH:" in
  *":$BUN_INSTALL/bin:"*) ;;
  *) export PATH="$PATH:$BUN_INSTALL/bin" ;;
esac

# Puppeteer-based tools (md2pdf): use the system Chrome instead of a bundled browser
if [[ -x /usr/bin/google-chrome-stable ]]; then
  export PUPPETEER_EXECUTABLE_PATH=/usr/bin/google-chrome-stable
fi
# <<< bun setup <<<
EOF

echo "Bun shell configuration added to $BASHRC."
