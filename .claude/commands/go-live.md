---
description: Gated paper-to-live switch. Requires explicit "GO LIVE" operator confirmation.
---

This is the single most consequential command. Real money will move after this. Do this slowly and carefully.

`$ARGUMENTS` should be the strategy name (e.g. `momentum`) and capital amount (e.g. `--capital 500`).

## Pre-flight checks (abort on any failure — do NOT switch mode)

### 1. Strategy quality gate
- The named strategy exists at `src/trading_bot/strategy/<name>.py`
- A backtest report from the last 7 days shows Sharpe ≥ 0.8, max DD ≤ 25%
- At least 14 days of PAPER trading exists in the audit log for this strategy
- The paper trades show **positive expectancy after Alpaca commissions and observed slippage**
- The paper trades show that ≥80% of fills matched expected fill price within 0.1%

### 2. System health gate
- All tests pass: `uv run pytest`
- Lint clean: `uv run ruff check src/`
- Type-check clean: `uv run mypy src/`
- Last 24h application logs have zero ERROR-level entries
- Postgres + Redis are reachable
- Alpaca API: `uv run trading-bot ping-broker --mode live` succeeds (NOTE: this only authenticates; does not yet place orders)

### 3. Risk gate
- Risk constants in `src/trading_bot/risk/limits.py` match `specs/risk-framework.md` exactly
- Account equity in Alpaca live account is between $200 and the requested capital amount
- PDT-related state is verified (post-June-2026 PDT rule is gone, but verify the new risk-based margin status)
- No active kill-switch flags
- LLM monthly spend MTD is below 80% of cap (so cold loop can keep running on early live days)

### 4. Operator confirmation
- Show the operator a single block summarizing:
  - Strategy: `<name>`
  - Capital to deploy: `$<amount>` (must be ≤ A.1 from vision.md, i.e. $500 max for first deployment)
  - Risk constants in effect (max DD halt, daily halt, per-trade max, max positions)
  - Expected daily trade count from paper history
- **REQUIRE the operator to reply with the exact text `GO LIVE`** (case-sensitive, no extra text).
- Anything else: abort, no changes made. Re-prompt if the operator was unclear.

### 5. Switch
- Update `.env`: `TRADING_MODE=live` (operator must do this manually — your hook is blocked from .env writes; print the line for them to add)
- `docker compose restart app`
- Verify `uv run trading-bot status --json | jq .mode` returns `"live"`
- Send Telegram: "LIVE TRADING ACTIVE. Strategy: <name>. Capital: $<amount>. Operator: <username>."
- Write audit event:
  ```
  event_type: 'mode_switch'
  payload: {
    from: 'paper',
    to: 'live',
    capital: <amount>,
    strategy: '<name>',
    operator_confirmed: 'GO LIVE',
    git_sha: <current commit>,
    risk_constants_sha: <sha of risk/limits.py>
  }
  ```

### 6. First-24h watch
- Set a Telegram alert for any single trade > 0.5% of account
- Set a Telegram alert for any risk halt
- Operator should watch the first 3 trades manually before walking away

After 24 hours of stable live operation, `/scale-capital` can increase deployed capital.

## What can ABORT this command
- Any failed check above
- Operator typing anything other than `GO LIVE`
- A kill-switch firing during the pre-flight (means something is unhealthy)
- LLM cost burn rate suggesting we'd exceed cap within the month
