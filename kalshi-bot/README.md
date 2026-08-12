# Building the Kalshi Trading Bot CLI

Notes on building [OctagonAI/kalshi-trading-bot-cli](https://github.com/OctagonAI/kalshi-trading-bot-cli)
from source. All steps below were verified against v2.1.10 (Bun 1.3.11, Linux):
`bun install` (72 packages), `tsc --noEmit` clean, and `bun test` passing
333/333 tests.

## Quick start

```bash
./setup.sh            # clones, installs, typechecks, runs the test suite
```

Or manually:

```bash
git clone https://github.com/OctagonAI/kalshi-trading-bot-cli.git
cd kalshi-trading-bot-cli
bun install
bun run typecheck     # optional: verify
bun test              # optional: verify
bun start             # first run launches the interactive setup wizard
```

Requirements: **Bun >= 1.1** (not Node — the project uses `bun:sqlite` and runs
`.tsx` directly). Install with `curl -fsSL https://bun.sh/install | bash`.

## Configuration

Config lives in `~/.kalshi-bot/.env` (see `env.example` in the repo). The setup
wizard collects these interactively on first `bun start`:

| Key | Required | Purpose |
| --- | --- | --- |
| `KALSHI_API_KEY` + `KALSHI_PRIVATE_KEY_FILE` | yes | Kalshi exchange auth (API key ID + RSA PEM) |
| One of `OPENAI_API_KEY` / `ANTHROPIC_API_KEY` / `GOOGLE_API_KEY` / `XAI_API_KEY` / `OPENROUTER_API_KEY` | yes | LLM provider (`DEFAULT_MODEL` picks the model) |
| `OCTAGON_API_KEY` | yes for research/edge commands | Deep research, edge scan, clusters, baskets |
| `TAVILY_API_KEY` | no | Web search for event context |
| `KALSHI_USE_DEMO=true` | no | Simulated trading environment — **use this first** |
| `TELEMETRY_ENABLED=false` | no | Opt out of anonymous telemetry |

## Usage

- `bun start` — interactive TUI (chat mode). Without a TTY/keys it will sit at
  the setup wizard, so in scripts use subcommands instead.
- `bun run src/index.tsx help` — full command list, no keys needed.
- Core commands: `search`, `analyze <ticker>`, `buy`/`sell`, `portfolio`,
  `watch`; Octagon-powered: `search edge`, `similar`, `clusters`, `correlate`,
  `basket build`; research: `events`, `report`, `backtest`.
- Every command supports `--json` for scripting.

## How it works (short version)

Three-stage pipeline: (1) Octagon research produces an independent probability
estimate per market, (2) edge = model probability minus the live order-book
price, (3) execution is sized with half-Kelly and gated by a risk engine
(liquidity, correlation, concentration, and drawdown limits). Results cache in
a local SQLite database to keep API costs down.

## Relation to this repo

This repo's `VIXStrategy.py` backtests a buy-SPY-when-VIX>35 rule. The Kalshi
bot is a possible live venue for volatility/index views: Kalshi lists S&P 500
and index range markets, so a VIX-spike signal could be expressed as Kalshi
positions instead of (or alongside) SPY shares. Start with
`KALSHI_USE_DEMO=true` and `search` for index/volatility markets to explore.
