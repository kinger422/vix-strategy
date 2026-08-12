#!/usr/bin/env bash
# Bootstrap the OctagonAI kalshi-trading-bot-cli from source.
# Usage: ./setup.sh [target-dir]   (default: ./kalshi-trading-bot-cli)
set -euo pipefail

TARGET_DIR="${1:-kalshi-trading-bot-cli}"
REPO_URL="https://github.com/OctagonAI/kalshi-trading-bot-cli.git"

# 1. Bun >= 1.1 is required (bun:sqlite + direct .tsx execution).
if ! command -v bun >/dev/null 2>&1; then
  echo "Bun not found — installing..."
  curl -fsSL https://bun.sh/install | bash
  export PATH="$HOME/.bun/bin:$PATH"
fi
echo "Using bun $(bun --version)"

# 2. Clone (or update) the source.
if [ -d "$TARGET_DIR/.git" ]; then
  git -C "$TARGET_DIR" pull --ff-only
else
  git clone "$REPO_URL" "$TARGET_DIR"
fi
cd "$TARGET_DIR"

# 3. Install dependencies.
bun install

# 4. Verify the build.
bun run typecheck
TELEMETRY_ENABLED=false bun test

cat <<'EOF'

Build verified. Next steps:
  1. cp env.example ~/.kalshi-bot/.env   # or run `bun start` for the setup wizard
  2. Fill in KALSHI_API_KEY, KALSHI_PRIVATE_KEY_FILE, one LLM key, OCTAGON_API_KEY
  3. Recommended first run: KALSHI_USE_DEMO=true bun start   # simulated money
  4. Non-interactive usage: bun run src/index.tsx help
EOF
