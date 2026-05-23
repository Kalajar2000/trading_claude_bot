---
description: Audit risk system health. Verify constants, kill-switches, and recent risk decisions.
---

Verify the risk system is healthy. This command does NOT make changes — it reports.

Steps:

### 1. Constants match spec
- Read `src/trading_bot/risk/limits.py`
- Read `specs/risk-framework.md` (the constants table in section 2)
- Compare every constant. If ANY constant in code differs from spec, flag as URGENT — divergence usually means someone bypassed process.

### 2. Recent risk decisions
- Query last 500 rows from `audit_events` where `event_type` LIKE `'risk_%'`
- Summarize:
  - Count of approved vs rejected signals
  - Top 5 rejection reason codes by frequency
  - How many checks were near-threshold (within 20% of limit) — high count = thresholds may be tuned too tight
  - Any kill-switch fires in the period — show timestamp + trigger + state at fire

### 3. Kill-switch flag state (Redis)
- `risk:halt:drawdown` — should be `false` in normal operation
- `risk:halt:daily:YYYYMMDD` for today — `false` unless daily halt is fired
- Show their current values

### 4. Equity curve sanity
- Confirm `equity_curve` table has a row for every minute during current/last market session
- If gaps > 5 minutes during market hours, flag as URGENT — drawdown calc may be wrong
- Recompute drawdown manually from positions + cash and compare to what the bot reports — they must match

### 5. LLM cost tracking
- Show month-to-date LLM spend (sum of `audit_events.payload->>'cost_usd'` for LLM events this calendar month)
- Show as percent of `LLM_BURN_CAP_MONTHLY_USD` from limits.py
- Project end-of-month spend at current burn rate — if projected > 100% of cap, flag

### 6. Strategy approval gate state
- For each strategy in `src/trading_bot/strategy/`:
  - Days of paper trading completed
  - Most recent backtest result
  - Has it ever traded live
  - Eligible for `/go-live`? (yes if ≥14 paper days + last backtest passes + currently positive paper expectancy)

### 7. Output format
Final report should be a single Markdown block with sections matching above. End with a one-line verdict:
- `RISK SYSTEM OK` — everything matches spec and is healthy
- `RISK SYSTEM WARNING: [list of warnings]` — non-critical issues that need attention this week
- `RISK SYSTEM URGENT: [list of urgent]` — fix before any next trade

Do NOT auto-fix. Misalignments require explicit operator decision and a code change with commit-message rationale.
