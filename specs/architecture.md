# System Architecture — `trading_claude_bot`

> **Status**: v0.1 — locked from interview Q1-Q4 (2026-05-22)
> **Operator profile**: Spanish tax resident operating via US single-member LLC + ITIN, Alpaca broker, $2k initial capital, 2h/day, beginner-friendly build pace
> **North star**: $100k/month recurring income via multi-year compounding

## 1. Goals and binding constraints (recap from `docs/vision.md`)

Priorities, in order: **Max profit > Capital preservation > Autonomy > Auditable > Public artifact**.

Binding rules:
- LLMs only where expected alpha-per-call > cost-per-call (the "LLM economics rule")
- Hard-coded risk OUTSIDE any LLM — no prompt-based risk
- Deterministic, replayable, audit-friendly
- Private build, no public/SaaS posture

## 2. The two-loop architecture (the single most important design decision)

Everything else follows from this split.

**HOT LOOP** — sub-second to minutes. Pure Python. Deterministic. Cheap. No LLM calls.
**COLD LOOP** — hourly to daily. Multi-LLM ensemble. Expensive per call but rare.

The hot loop READS pre-computed signals + parameters that the cold loop WRITES into a shared cache. The hot loop never calls an LLM directly. This is what keeps LLM cost below 10% of expected gross while still extracting the diverse-perspective value of multi-LLM debate.

**Result**: trade execution latency stays sub-100ms (broker-bound, not framework-bound). LLM spend stays ~$150-300/mo regardless of how active the hot loop is.

## 3. Component diagram

```
                   ┌──────────────────────────────────────┐
                   │ COLD LOOP — daily / event-driven     │
                   │ ──────────────────────────────────── │
                   │   LangGraph multi-LLM ensemble       │
                   │   (Claude, GPT, Gemini, Kimi,        │
                   │    DeepSeek — via LiteLLM)           │
                   │                                      │
                   │   Agents:                            │
                   │   • Market Researcher                │
                   │   • Technical Analyst                │
                   │   • Macro / Regime Strategist        │
                   │   • Sentiment Specialist             │
                   │   • Bull/Bear Debate Coordinator     │
                   │   • Risk Reviewer                    │
                   │   • Strategy Improver                │
                   │                                      │
                   │   Output → SignalCache               │
                   │            StrategyParams            │
                   │            DailyNotes                │
                   └─────────────────┬────────────────────┘
                                     │ writes (1-5x/day)
                                     ▼
              ┌────────────────────────────────────────────┐
              │ STATE LAYER                                │
              │   • Postgres 16 (LangGraph checkpoints,    │
              │     trades, positions, audit log)          │
              │   • Redis (pub/sub bus, LLM signal cache,  │
              │     rate-limit counters)                   │
              └────────────────────────────────────────────┘
                                     ▲
                                     │ reads (continuous, no LLM calls)
                                     │
   ┌─────────────────────────────────┴────────────────────────────────────┐
   │ HOT LOOP — sub-second to minutes, pure Python, deterministic         │
   │                                                                      │
   │  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐            │
   │  │ Market Data  │ →  │ Signal Gen   │ →  │ Risk Engine  │            │
   │  │ (Alpaca WS)  │    │ (Python      │    │ (hard-coded  │            │
   │  │              │    │ rules +      │    │ kill-        │            │
   │  │              │    │ cached LLM   │    │ switches)    │            │
   │  │              │    │ signals)     │    │              │            │
   │  └──────────────┘    └──────────────┘    └──────┬───────┘            │
   │                                                  │ ✓ passes          │
   │                                                  ▼                    │
   │                                          ┌──────────────┐            │
   │                                          │ Execution    │            │
   │                                          │ (alpaca-py)  │            │
   │                                          └──────┬───────┘            │
   │                                                 │ fills              │
   │                                                 ▼                     │
   │                                          ┌──────────────┐            │
   │                                          │ Portfolio    │            │
   │                                          │ State + P&L  │            │
   │                                          └──────┬───────┘            │
   │                                                 │                     │
   │                                                 ▼                     │
   │                                          ┌──────────────┐            │
   │                                          │ Notifier     │            │
   │                                          │ (Telegram +  │            │
   │                                          │  email)      │            │
   │                                          └──────────────┘            │
   └──────────────────────────────────────────────────────────────────────┘
```

## 4. Component responsibilities

| Component | What it does | Reads | Writes | Latency budget | Tech |
|---|---|---|---|---|---|
| **Market Data Service** | Subscribes to Alpaca WS, normalizes ticks/bars, publishes to internal bus | Alpaca WS | Redis pub/sub | <50ms | `alpaca-py`, `websockets` |
| **Signal Generator** | Combines Python rules (momentum, mean rev) + cached LLM scores into `Signal(symbol, side, conviction)` | Market data, SignalCache (Redis) | Signal queue (Redis) | <20ms | Pure Python + Pydantic |
| **Risk Engine** | Hard-coded kill-switches: drawdown, daily loss, position count, per-trade size | Signal queue, Portfolio State | Approved orders, rejected-log | <10ms | Pure Python, NO LLM |
| **Execution Engine** | Sends orders to Alpaca, tracks fills, handles partial fills + rejections | Approved orders | Alpaca REST/WS, fills topic | <500ms (broker bound) | `alpaca-py` |
| **Portfolio State** | Single source of truth for current positions, equity, P&L | Fills, market data | Postgres `positions`, `equity_curve` | <50ms | Postgres + SQLAlchemy |
| **Cold Loop (LangGraph)** | Daily multi-LLM ensemble — research, debate, strategy review, regime call | Postgres history, news APIs, macro data | SignalCache, StrategyParams, DailyNotes | minutes per run | LangGraph + Pydantic-AI + LiteLLM |
| **Audit Log** | Immutable event-sourced log of every signal, decision, LLM call, trade | Everything | Postgres `audit_events` | async | Postgres |
| **Notifier** | Telegram alerts (active monitoring) + email (record-keeping) | Critical events | Telegram API, SMTP | <1s | `python-telegram-bot`, `smtplib` |
| **Backtest Engine** | Replays historical data through strategies for validation | Historical data, strategies | Backtest reports | offline | `vectorbt` (later `nautilus_trader`) |
| **CLI** | Operator control surface — start, stop, status, kill-switch, reset | All | Commands to bus | instant | `typer` |

## 5. Data flow examples

### Example A: Cold loop runs at 22:00 UTC (markets closed)

1. Cron triggers `cold_loop.run_daily()`
2. LangGraph spins up the multi-agent graph with Postgres checkpointer
3. Market Researcher (Claude) reads overnight news via API + recent earnings transcripts
4. Technical Analyst (GPT) reviews close-of-day charts for the watchlist
5. Macro Strategist (Gemini) calls macro regime — risk-on / risk-off / mixed
6. Sentiment Specialist (Kimi or DeepSeek) scores X / Reddit / news sentiment
7. Debate Coordinator orchestrates bull vs bear debate on top 5 candidates
8. Strategy Improver examines last 7-day trade history, proposes parameter tweaks (NOT auto-applied if outside guardrails)
9. Risk Reviewer audits proposed signals against risk limits
10. All outputs serialized into `SignalCache` (Redis, TTL 24h) + `StrategyParams` (Postgres, versioned) + `DailyNotes` (Postgres)
11. Telegram notification: "Cold loop complete. N candidates for tomorrow. Confidence X. See dashboard."
12. Audit log records every LLM call, token count, cost, decision

Total wall-time: ~5-15 minutes per run.
Total cost: ~$3-8 per run × ~30 runs/mo = ~$90-240/mo.

### Example B: Hot loop processes a signal at 14:35 UTC (market open)

1. Market Data Service receives WS tick for SPY at $5421.30
2. Tick published to `bus.market_data` topic
3. Signal Generator wakes up, reads:
   - Current price
   - Cached signal score from Redis (`spy:bullish:0.78`, set by cold loop)
   - In-memory technical indicators (RSI, MACD computed live in <5ms)
4. Generator emits `Signal(symbol='SPY', side='BUY', conviction=0.78, source='momentum+cache')`
5. Signal pushed to `bus.signals` topic
6. Risk Engine consumes signal:
   - Check: current drawdown 8% (< 20% halt threshold) ✓
   - Check: today's loss -1.2% (< 3% daily halt) ✓
   - Check: current positions = 2 (< 3 max) ✓
   - Check: this trade size = 1% of equity (= 1% max single-trade) ✓
   - All pass → emit `Order(symbol='SPY', side='BUY', qty=N, type='LIMIT', price=...)`
7. Execution Engine submits via `alpaca-py`
8. Fill arrives ~200ms later
9. Portfolio State updates `positions` table
10. Audit log records signal, risk check, order, fill, latency, cost
11. Notifier sends Telegram: "🟢 BUY SPY 0.4 sh @ 5421.30 (conviction 0.78)"

Total wall-time signal-to-fill: ~250-700ms (broker dominated).
Total cost: $0 LLM (cached signals only) + Alpaca commissions ($0 for stocks).

## 6. Tech stack

| Layer | Choice | Why this, not the alternatives |
|---|---|---|
| **Language** | Python 3.11+ | LangGraph native, largest quant ecosystem, easiest for a beginner to read. Rust is faster but you don't know it; not worth the cost for our latency budget. |
| **Orchestration spine** | LangGraph + Pydantic-AI | Postgres checkpointer = full replay/audit. Typed tool I/O via Pydantic = audit-friendly. AutoGen is in maintenance mode; CrewAI is too light on observability for trading. |
| **Multi-LLM gateway** | LiteLLM | Single client for Claude + GPT + Gemini + Kimi + DeepSeek + Grok. Lets us swap providers without code changes. Cheaper than per-provider SDKs in dev time. |
| **State DB** | PostgreSQL 16 | LangGraph checkpointer supports it natively, ACID for trades, JSONB for flexible audit, can add TimescaleDB extension later for time series. |
| **Cache / bus** | Redis 7 | Pub/sub for internal events, LRU for LLM signal cache, atomic counters for rate limits. Simple, battle-tested. |
| **Broker SDK** | `alpaca-py` | Official, modern async, supports paper + live with the same endpoints. Free, $0 minimum, US LLC eligible. |
| **Data validation** | Pydantic v2 + Pydantic-AI | Every signal, order, event is a Pydantic model. Schema-validated boundaries = no silent corruption. |
| **Backtesting** | `vectorbt` (v0), `nautilus_trader` (v1) | Start with vectorbt — fast, simple, good enough for momentum/mean-rev. Migrate to NautilusTrader when we want true research-to-live parity. |
| **Risk lib** | Custom Python | No framework — pure functions over Pydantic state. Auditable, no surprises. Risk is too important to delegate. |
| **Notifier** | `python-telegram-bot` + `smtplib` | Standard, no LLM dependency in the alerting path. |
| **Deployment** | Docker + Docker Compose | Reproducible, easy to deploy on any VPS, easy to spin up locally. |
| **Hosting** | Hetzner CPX21 (~$8/mo, Falkenstein DE) | Cheapest reliable EU host, low-latency to Spanish operator, no US data residency for personal info. |
| **Secrets** | `.env` file (gitignored) + 1Password / Bitwarden for source-of-truth | Don't over-engineer secrets at v0; just don't commit them. |
| **Observability** | Pydantic Logfire + Postgres audit log | First-party Pydantic-AI integration, traces every LLM call + token count + cost. |
| **Quality** | `ruff` + `mypy` + `pytest` | Modern Python defaults. Type-checked code from day 1. |
| **CI** | GitHub Actions | Free, integrated, runs tests on push. |
| **Project tooling** | `uv` for env / install | 10-100x faster than pip, modern, deterministic lockfile. |

## 7. Repo layout

```
trading_claude_bot/
├── docs/
│   ├── vision.md
│   └── research/
│       ├── 01-discover-reverse-engineering.md
│       ├── 02-orchestration-frameworks.md
│       ├── 03-opensource-repos.md
│       └── 04-broker-exchange-apis.md
├── specs/
│   ├── architecture.md         ← THIS DOC
│   ├── risk-framework.md
│   └── milestones.md
├── src/
│   └── trading_bot/
│       ├── __init__.py
│       ├── config.py              ← env var loader + Pydantic Settings
│       ├── core/
│       │   ├── types.py            ← Pydantic models: Signal, Order, Fill, Position, etc.
│       │   ├── bus.py              ← Redis pub/sub wrapper
│       │   └── audit.py            ← append-only audit log
│       ├── data/
│       │   ├── alpaca_feed.py
│       │   ├── normalizer.py
│       │   └── historical.py
│       ├── strategy/
│       │   ├── base.py
│       │   ├── momentum.py         ← M1 deliverable
│       │   ├── mean_reversion.py   ← later
│       │   └── options_income.py   ← C-strategy (after options approval)
│       ├── signals/
│       │   ├── generator.py
│       │   └── ensemble.py
│       ├── risk/
│       │   ├── engine.py           ← M2 deliverable — pre-trade + portfolio checks
│       │   ├── limits.py           ← constants from risk-framework.md
│       │   └── killswitch.py
│       ├── execution/
│       │   ├── alpaca_executor.py
│       │   ├── order_manager.py
│       │   └── position_tracker.py
│       ├── agents/                  ← LangGraph cold loop
│       │   ├── graph.py
│       │   ├── researcher.py
│       │   ├── technical_analyst.py
│       │   ├── macro_strategist.py
│       │   ├── sentiment.py
│       │   ├── debate.py
│       │   ├── risk_reviewer.py
│       │   └── strategy_improver.py
│       ├── portfolio/
│       │   ├── state.py
│       │   └── pnl.py
│       ├── notify/
│       │   ├── telegram.py
│       │   └── email.py
│       ├── backtest/
│       │   ├── engine.py
│       │   └── replay.py
│       └── cli.py                   ← operator surface (start/stop/status/halt)
├── tests/
│   ├── unit/
│   ├── integration/
│   └── conftest.py
├── config/
│   ├── default.yaml
│   ├── paper.yaml
│   └── live.yaml
├── infra/
│   ├── docker-compose.yml
│   ├── Dockerfile
│   └── postgres/
│       └── init.sql
├── scripts/
│   ├── bootstrap.sh
│   └── migrate.sh
├── .env.example
├── .gitignore
├── pyproject.toml
└── Makefile
```

## 8. Deployment topology

**Day-1 (paper trading)**: one VM. Hetzner CPX21 (3 vCPU, 4GB RAM, 80GB SSD, ~$8/mo). Docker Compose runs:
- `app` (Python — hot loop + scheduler for cold loop)
- `postgres:16`
- `redis:7`

That's it. Stateless app container, stateful DB volumes. Health checks via Docker. Backups via `pg_dump` on cron to encrypted Hetzner Box (~$3/mo).

**When we scale**: split hot and cold loops into separate containers. Add a tiny FastAPI dashboard. Migrate Postgres to managed if pain warrants.

## 9. Risk framework (full detail in `risk-framework.md`)

Hard-coded constants — these become Python constants in `src/trading_bot/risk/limits.py` and are loaded ONCE at startup. No LLM gets to modify them at runtime.

| Constant | v0 value | Trigger | Action |
|---|---|---|---|
| `MAX_DRAWDOWN_HALT_PCT` | 0.20 | Equity peak-to-trough ≥ 20% | Halt ALL new orders. Liquidation NOT automatic. Manual reset required. |
| `MAX_DAILY_LOSS_PCT` | 0.03 | Realized + unrealized day P&L ≤ -3% | Pause new orders for the day. Existing positions held. Auto-resume at next market open. |
| `MAX_PER_TRADE_RISK_PCT` | 0.01 | Single position risk > 1% account | Reject signal at risk engine. |
| `MAX_CONCURRENT_POSITIONS` | 3 | Open positions > 3 | Reject new entry signals. Exit signals still processed. |
| `WEEK_1_DOWN_25_REACTION` | "halve_capital_iterate" | -25% in first 7 days | Halt, manual review, reduce deployed capital by 50%, document failure mode. |

## 10. Multi-LLM mix + cost model

**v0 mix (cold loop)**:

| Role | Model | Why |
|---|---|---|
| Market Researcher | Claude Opus 4.7 | Best long-context synthesis, native to our build env |
| Technical Analyst | GPT-5 | Strong structured-output, clean chart reasoning |
| Macro Strategist | Gemini 2.5 Pro | 2M-token context = full Fed minutes + macro reports |
| Sentiment Specialist | Kimi K2 or DeepSeek V3.1 | Cheap, strong on Chinese-data-leaning sentiment, diverse from Western models |
| Debate Coordinator | Claude Opus 4.7 | Same env, clean orchestration |
| Risk Reviewer | Claude Sonnet 4.6 | Lower cost, deterministic checks |
| Strategy Improver | Claude Opus 4.7 (offline) | Highest reasoning, only runs weekly |

**Cost model**:

| Item | Volume | Unit cost | Monthly |
|---|---|---|---|
| Daily cold loop | 30 runs × ~50K tokens × 5 models avg | ~$10/M | ~$75-150 |
| Weekly strategy improver | 4 runs × 200K tokens × Opus | $75/M output | ~$60 |
| Ad-hoc event (earnings, FOMC) | ~20/mo × 30K tokens × 3 models | ~$10/M | ~$18 |
| LLM total | | | **~$150-230/mo** |
| Hetzner VM | 1 × CPX21 | $8/mo | $8 |
| Backup storage | 50 GB Hetzner Box | $3/mo | $3 |
| Polygon.io (optional) | Pro plan (later) | $29 starter | $0 v0 / $29 v1 |
| Domain (optional) | | | $1 |
| **TOTAL** | | | **~$165-245/mo** |

Within your $500/mo soft budget; well under $2000/mo aggressive budget. **LLM is ≤15% of monthly burn at v0**, and falls as a % when capital + edge scale.

## 11. Observability + audit

- **Pydantic Logfire** for distributed tracing of LangGraph runs + LLM calls (token counts, costs, latencies)
- **Postgres `audit_events`** table: append-only, JSONB payload, one row per signal / risk-check / order / fill / LLM call / parameter change
- **`equity_curve` table**: 1-row-per-minute equity snapshot during market hours, for drawdown computation
- **Telegram alerts** for: kill-switch fires, error rates > threshold, daily P&L summary
- **Daily email digest**: trades, P&L, cold-loop summary, parameter changes proposed

Every trade can be reconstructed from the audit log alone — that's the rule. If we can't replay a decision end-to-end, the audit is broken.

## 12. Security

- `.env` file with all secrets — gitignored, never committed
- API keys stored in 1Password / Bitwarden as source of truth, copied into `.env` on bootstrap
- Pre-commit hook (`gitleaks` or `detect-secrets`) blocks accidental secret commits
- Postgres + Redis bound to `127.0.0.1` on the VM — only the app container connects to them
- SSH key auth only on the VM, no password login, fail2ban enabled
- Alpaca API key restricted to LLC-specific IP if Alpaca supports it; if not, restrict to VM IP
- 2FA on Alpaca + Anthropic + OpenAI + Google AI Studio + GitHub
- Weekly encrypted `pg_dump` backups to Hetzner Storage Box
- NEVER log full API keys, even in debug — always redact

## 13. Testing strategy

- **Unit tests** (`pytest`): every pure function in risk/, strategy/, signals/, portfolio/ — must hit 90%+ coverage on these
- **Integration tests**: run the hot loop against Alpaca PAPER endpoint with synthetic signals
- **Backtest harness**: every strategy must show backtest results before going to paper
- **Paper-trading gate**: every strategy must run 14 days in paper with positive expectancy before being eligible for live capital
- **Live capital gate**: live deployment requires manual `cli halt-off live` command — no automatic promotion

## 14. Open questions / tabled decisions

- **Tax structure**: Spanish gestor + US CPA consult required before any real-money phase
- **Push permission to GitHub**: 403 from the Claude-Code-on-the-web proxy — needs resolving
- **Options approval (Alpaca level 2-3)**: blocks C-strategy; submit application around Day 14
- **`nautilus_trader` migration**: tabled to v1 unless we hit specific limits in vectorbt
- **Outside capital / fund structure**: tabled to ~Month 6+, depends on track record
- **Polygon.io upgrade**: $29/mo for better data — defer to Month 2+ when we know what data we actually need
- **Claude Code best-practices integration**: pending user's guide; will produce `CLAUDE.md` + hooks + sub-agents + slash commands at that point
