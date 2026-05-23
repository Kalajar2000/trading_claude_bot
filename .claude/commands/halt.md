---
description: Emergency halt all trading. Holds positions; does NOT auto-liquidate.
---

You are about to halt the trading bot. This is reversible only by an explicit operator command. Positions remain open — they are HELD, not liquidated.

Steps in order:

1. Run `uv run trading-bot halt-all --reason "manual: $ARGUMENTS"`
2. Run `uv run trading-bot status` and verify the status shows `HALTED`.
3. Within 5 seconds, a Telegram notification should arrive. If it does not, flag that as a separate problem.
4. Query the audit log: `SELECT * FROM audit_events WHERE event_type='halt' ORDER BY ts DESC LIMIT 1;` — confirm the halt is recorded.
5. Report back to the operator:
   - Current open positions and their unrealized P&L
   - Account equity at halt
   - Time since last trade
   - Whether the daily-halt flag and drawdown-halt flag are now set

Do NOT auto-liquidate. Manual liquidation requires a separate `--liquidate` flag and explicit operator confirmation.

If the halt command does not complete within 10 seconds:
- Escalate: tell the operator to SSH the VM and `docker compose stop app` immediately.
- The operator can also disable the Alpaca account manually at https://app.alpaca.markets/dashboard/account as a defense-in-depth measure.
