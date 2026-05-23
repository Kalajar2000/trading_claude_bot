---
description: Show current trading bot state — portfolio, P&L, risk, recent trades, LLM cost.
---

Produce a comprehensive status snapshot for the trading bot.

Filter scope (if `$ARGUMENTS` provided): `positions`, `pnl`, `risk`, `llm-cost`, `errors`, `cold-loop`, `all` (default).

Steps:

1. Run `uv run trading-bot status --json` and parse the output. Should include:
   - Mode: `paper` / `live`
   - Uptime (seconds)
   - Account equity, day P&L (absolute + percent)
   - Current open positions (symbol, qty, entry, current price, unrealized P&L)
   - Drawdown peak-to-trough percent (current period)
   - Risk flags: drawdown halt active? daily halt active?
   - LLM cost MTD vs cap

2. Query Postgres for recent activity:
   - Last 5 `audit_events` (any type)
   - Last 10 trades from `positions` history
   - Last cold-loop run timestamp + summary from `daily_notes`

3. Check for concerning signals — flag explicitly if any are true:
   - Drawdown > 10% (warning) or > 18% (urgent, approaching halt)
   - Day P&L < -2% (warning) or < -2.5% (urgent)
   - LLM cost MTD > 70% of cap
   - Cold loop has not run in > 30 hours
   - Application logs show > 5 errors per hour
   - Any kill-switch flag is set

4. Show a one-line summary at the top:
   - `OK | drawdown 4.2% | day P&L +0.3% | 2 positions | live mode | last trade 11min ago`
   - Or: `WARNING: cold loop stale (39h) | OK otherwise`
   - Or: `HALTED: daily-loss-3pct fired 14:23 UTC | positions held`

If `$ARGUMENTS=all` (default), show the full picture. If a specific section is requested, show only that section but always include the one-line summary.
