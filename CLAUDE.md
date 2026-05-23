# Trading Claude Bot — Project Instructions

> **Critical: rules at the top override anything below. Re-read every session.**
> Last updated: 2026-05-22 | Operator: Spanish tax resident via US LLC | Private build, no public artifact

## CRITICAL RULES (must hold every session)

1. **NEVER commit secrets.** No `.env`, `*.key`, `*.pem`, `secrets/`, `credentials/`. Pre-commit hook blocks these. If you see one staged, abort and notify operator.
2. **NEVER call LLMs in the hot loop.** Hot loop = market_data → signal → risk → execute. LLMs live in the **cold loop only** (daily / event-driven). Token cost would eat retail profit. Read pre-computed signals from `SignalCache` in Redis.
3. **Risk constants are deterministic Python** in `src/trading_bot/risk/limits.py`. No LLM, prompt, runtime config, or hook can override them. Changes require a commit with rationale in the message.
4. **Kill-switches are sacred.** Drawdown halt at 20% peak-to-trough, daily loss halt at 3%, per-trade max risk 1%, max 3 concurrent positions, week-1 down-25% protocol. Do NOT auto-liquidate on halt — positions are HELD. Manual reset only.
5. **Paper before live.** Every strategy: 14 days of positive paper expectancy after costs before any live capital. Verify with `/risk-audit`.
6. **Audit log everything.** Every signal, risk check, order, LLM call, parameter change goes to Postgres `audit_events`. If it didn't get audited, it didn't happen.
7. **Outperform target = top retail systematic + LLM augmentation. NOT Renaissance/Citadel.** Be honest about the achievable frontier — we win by being smarter than retail, not faster than colocated MMs.
8. **No emojis in code, commits, or docs unless operator requests.**

## Project overview

Multi-LLM augmented systematic trading platform. Two-loop architecture:
- **Hot loop**: pure Python, sub-100ms, deterministic, no LLMs.
- **Cold loop**: LangGraph multi-LLM ensemble (Claude + GPT + Gemini + Kimi + DeepSeek via LiteLLM), runs daily / on events. Writes SignalCache + StrategyParams + DailyNotes.

**Goal**: $100k/month recurring income via multi-year compounding from $2k starting capital. Max profit bounded by capital preservation.

**Strategy v1**: F = 70% quant momentum on liquid ETFs + 30% LLM news/sentiment overlay. + C = options income (cash-secured puts + covered calls) on dividend ETFs after Alpaca options approval clears.

**Broker**: Alpaca via US LLC account. **Asset class v1**: US equities + ETFs (no crypto yet).

## Tech stack

- **Language**: Python 3.11+ (operator is a Python beginner — lead and explain non-obvious code with one-line comments; no long docstrings)
- **Orchestration**: LangGraph + Pydantic-AI + LiteLLM
- **State**: PostgreSQL 16 + Redis 7
- **Backtest**: vectorbt (v0), NautilusTrader (later)
- **Broker SDK**: alpaca-py
- **Deploy**: Docker Compose on Hetzner CPX21 (~$8/mo)
- **Observability**: Pydantic Logfire + Postgres audit log
- **Tooling**: `uv` for env, `ruff` for lint, `mypy --strict`, `pytest`, pre-commit

## Key commands

```bash
uv sync                            # install + lock deps
uv run pytest                      # run tests
uv run ruff check src/             # lint
uv run ruff format src/            # format
uv run mypy src/                   # type-check
docker compose up                  # start full stack locally
uv run trading-bot status          # check current bot state
uv run trading-bot halt-all        # emergency halt
uv run trading-bot backtest -s momentum --years 5   # run a backtest
```

## Slash commands (project-specific, in `.claude/commands/`)

- `/halt` — emergency halt all trading (and verify halt took effect)
- `/status` — show portfolio, P&L, risk state, recent trades, LLM cost MTD
- `/backtest <strategy>` — run backtest + Sharpe/Sortino/DD/win-rate report
- `/go-live` — gated paper-to-live switch (requires explicit operator "GO LIVE")
- `/risk-audit` — verify risk constants + recent risk decisions are sane

## Directory structure

- `docs/` — vision, research (read-only reference)
- `specs/` — architecture, risk-framework, milestones (design source of truth)
- `src/trading_bot/` — implementation
- `tests/unit/` + `tests/integration/`
- `knowledge/` — self-improving KB (facts → hypotheses → rules)
- `.claude/` — Claude Code config (hooks, commands)
- `config/` — runtime config (paper.yaml, live.yaml — `default.yaml` is the base)

## Knowledge base protocol

Before significant changes:
1. Read `knowledge/INDEX.md`
2. Apply confirmed rules from `knowledge/trading/rules.md`
3. Check `knowledge/trading/hypotheses.md` — if today's work tests one, note the outcome

After significant changes:
1. New observed truths → `knowledge/trading/facts.md`
2. Patterns suspected but unconfirmed → `knowledge/trading/hypotheses.md`
3. Hypothesis confirmed 3+ times → promote to `knowledge/trading/rules.md`
4. Rule contradicted by new data → demote back to hypothesis
5. Something broke instructively → `knowledge/trading/failures.md`

## Path-scoped rules (load when editing these areas)

- Editing `src/trading_bot/risk/**` → also read `knowledge/trading/risk-rules.md` (when it exists)
- Editing `src/trading_bot/strategy/**` → also read `knowledge/trading/strategy-rules.md`
- Editing `src/trading_bot/agents/**` (LangGraph cold loop) → also read `knowledge/trading/agent-rules.md`

## Working style

- **Plan first** for anything non-trivial (Shift+Tab Plan Mode → review → execute).
- **Small commits, clear messages.** Every commit message answers "why this change" not "what changed."
- **Test before commit**: `uv run pytest` on affected modules.
- **No half-finished features.** If you can't finish, revert.
- **Beginner-friendly comments**: One-line `# what this does` only where non-obvious. Never multi-paragraph docstrings.

## What I will NEVER do without explicit operator confirmation

- Switch from paper to live mode
- Increase deployed capital
- Modify risk constants in `risk/limits.py`
- Push to `main`/`master` (only `claude/*` feature branches)
- Run `rm -rf`, `git reset --hard`, `git push --force`
- Read or write `.env` / `secrets/` / `*.key` files
- Install new dependencies without showing the security/licensing audit first
- Liquidate any position (positions on halt are HELD)

## When in doubt

- Risk-related change → ask operator first.
- Destructive command → ask operator first.
- Hook blocks an action → respect it, investigate root cause.
- Architecture unclear → read `specs/architecture.md`.
- Risk threshold unclear → read `specs/risk-framework.md`.

## Lessons + failure log

See `knowledge/trading/failures.md`. Populated as we go.
