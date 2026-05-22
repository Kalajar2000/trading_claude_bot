# Milestones — Phased Build

> **Status**: v0.1 — locked from interview Q1-Q4 (2026-05-22)
> **Day-30 retargeted**: fully autonomous paper trading + first $200-500 live (not full income generation)
> **Operating pace**: ~2 hours/day, 14 hours/week

Each milestone has a **definition of done** that's binary — either the deliverable runs, or it doesn't. No fuzzy progress percentages.

---

## M0 — Foundation (Days 1-7)

**Goal**: Repo + infra running locally, market data flowing into Postgres, basic CLI works.

Deliverables (must all be done):
- [ ] Python project bootstraps with `uv sync` (zero failed installs)
- [ ] Docker Compose stack runs: `app` + `postgres` + `redis`
- [ ] `.env.example` filled in with real keys (paper trading only — no live yet)
- [ ] Alpaca paper-trading credentials work, can query account + place a test order via `cli ping-broker`
- [ ] Market Data Service ingests live SPY ticks during market hours, normalizes, writes to Postgres + publishes to Redis bus
- [ ] Audit log records all events into `audit_events` table
- [ ] CLI commands work: `status`, `halt`, `resume`, `ping-broker`, `ping-llm`
- [ ] Pre-commit hooks installed (ruff, mypy, gitleaks/detect-secrets)
- [ ] First passing test in `tests/unit/`
- [ ] CI runs on every push (GitHub Actions, runs lint + tests)

**Estimated hours**: ~14 hours (1 week × 2h/day)

---

## M1 — First Strategy + Paper Trading Loop (Days 8-14)

**Goal**: One quant-momentum strategy live in paper, placing trades, logging everything.

Deliverables:
- [ ] `strategy/momentum.py` implements basic dual-momentum (12-month / 1-month) on a watchlist of 5-10 liquid ETFs (SPY, QQQ, IWM, sector ETFs)
- [ ] Backtest harness runs the strategy against 5 years of historical data via `vectorbt`
- [ ] Backtest report: Sharpe, Sortino, max drawdown, win rate, avg trade, monthly returns (must be reviewed before going to paper)
- [ ] Signal Generator wires momentum strategy into hot loop
- [ ] Execution Engine places paper orders successfully, fills tracked into `positions` table
- [ ] Portfolio State + P&L computed correctly (verified against Alpaca's reported account)
- [ ] At least 5 paper trades happen in this week (verifies plumbing end-to-end)
- [ ] **Options approval application submitted to Alpaca** (~Day 14) — kicks off the ~2-week wait for C-strategy

**Estimated hours**: ~14 hours

---

## M2 — Risk Engine + Notifications (Days 15-21)

**Goal**: Hard-coded risk active. Telegram + email working. System can halt itself.

Deliverables:
- [ ] `risk/limits.py` has all constants from `risk-framework.md`
- [ ] `risk/engine.py` runs every pre-trade check, returns audited `RiskDecision`
- [ ] Continuous monitor task computes drawdown + day-P&L every second
- [ ] Drawdown halt + daily halt + per-trade size check all firing correctly (verified by injecting synthetic bad signals into integration test)
- [ ] Kill-switch CLI commands work: `halt-all`, `reset-drawdown`, `halt-strategy NAME`
- [ ] Telegram bot connected, sends alerts on: kill-switch, daily P&L summary, errors
- [ ] Email digest sent daily after market close with trades + P&L + cold loop notes
- [ ] Integration test: simulate a -20% drawdown, verify halt fires, verify no further orders accepted

**Estimated hours**: ~14 hours

---

## M3 — Cold Loop + First Live Capital (Days 22-30)

**Goal**: Multi-LLM cold loop running, signal cache feeding hot loop, first $200-500 deployed live.

Deliverables:
- [ ] LangGraph cold loop graph implemented: Researcher → Technical → Macro → Sentiment → Debate → Risk Review → Output
- [ ] LiteLLM gateway configured with Claude + GPT + Gemini + Kimi/DeepSeek
- [ ] Logfire tracing captures every LLM call (model, tokens in/out, cost, duration)
- [ ] Cold loop runs daily at scheduled time, writes `SignalCache` to Redis + `DailyNotes` to Postgres
- [ ] Signal Generator reads cache, blends with Python rules
- [ ] LLM monthly spend tracking working; burn cap enforced
- [ ] Day 28: 14+ days of paper trading shows positive expectancy after costs (NOT a P&L target — just expectancy positive)
- [ ] Day 30: **manual `cli go-live --capital 500`** — switches Alpaca endpoint from paper to live, deploys $200-500 of the $2k
- [ ] First live trade settles successfully
- [ ] Telegram celebration when first live trade fills 🎯

**Estimated hours**: ~18 hours (cold loop is meaty)

---

## M4 — Scale Live + Add C-strategy (Days 31-60)

**Goal**: Full $2k deployed, options approval cleared, C-strategy live in paper alongside F.

Deliverables:
- [ ] Live capital scaled from $500 → $1000 → $2000 across the month (gated on no risk halts)
- [ ] Alpaca options approval received → enable level 2 options trading
- [ ] `strategy/options_income.py` implements cash-secured puts + covered calls on stable dividend ETFs (e.g. SCHD, VYM)
- [ ] C-strategy backtested + 14 days paper before any live options trade
- [ ] Strategy Improver agent reviews weekly performance, writes recommendations to `strategy_recommendations.md`
- [ ] Dashboard (lightweight FastAPI + simple HTML) shows: current positions, equity curve, P&L by strategy, last 20 trades, kill-switch status
- [ ] **Weekly review ritual**: every Sunday, operator reads Strategy Improver recommendations + decides what to apply (no auto-apply)

**Estimated hours**: ~40 hours over 30 days

---

## M5 — Stabilize + Prove Edge (Days 61-90)

**Goal**: System operating cleanly, multi-strategy live, beginning to demonstrate edge.

Deliverables:
- [ ] Continuous uptime > 95% during market hours (excluding maintenance windows)
- [ ] 30-day live P&L recorded and reconciled against broker statements
- [ ] Trade tags include: strategy, conviction, LLM contribution, time-of-day, regime — enables ablation analysis
- [ ] First ablation report: "what does the LLM ensemble contribute on top of pure quant momentum?" → quantitative answer in $ or basis points
- [ ] If LLM contribution < cost: reduce LLM dependency; if positive: increase
- [ ] Decide whether to add E-strategy (crypto funding-rate arb) in Phase 2 — depends on capital + edge stability

**Estimated hours**: ~40 hours

---

## M6+ — Scale and Iterate (Day 91+)

Open-ended. Triggered milestones rather than calendar:

- **$10k milestone**: deploy A.2 capital, second VM (split hot + cold), upgrade data to Polygon.io
- **$50k milestone**: review legal structure with Spanish CPA, consider Spanish AIF or Luxembourg AIF for outside capital
- **6 consecutive profitable months**: open to outside capital under documented track record
- **First losing month after 6 winning**: full retrospective, no panic adjustments
- **Annual review**: Sharpe, Sortino, max DD, cost-of-LLM ratio, ablation on each agent role

---

## Hard rules across all milestones

1. **No live capital without a passing 14-day paper-trading run** for that strategy
2. **No risk-constant change without a commit + rationale** in commit message
3. **No skipping the audit log** — if it didn't get audited, it didn't happen
4. **No bypassing kill-switches in code** — only via explicit operator CLI commands
5. **Weekly retrospective** — even when things are going well, especially when things are going well

## What success looks like at Day 90

- System runs unattended Monday-Friday
- ~30-90 trades made across F + C strategies
- Drawdown stayed below 20% halt threshold
- Daily-halt fired ≤ 3 times in 60 trading days (sanity check on threshold)
- Live P&L positive (even if small)
- Cost-of-LLM < 15% of gross
- Operator confident that the system can be expanded with more capital
