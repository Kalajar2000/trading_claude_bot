# Risk Framework

> **Status**: v0.1 locked — Q4 interview (2026-05-22)
> **Source of truth** for `src/trading_bot/risk/limits.py` constants
> **Rule**: NO LLM and NO config file at runtime can override these. They are constants. Changes require a code change + commit + review.

## 1. Philosophy

The Alpha Arena (nof1.ai, Oct-Nov 2025) proved that raw LLMs without hard-coded risk fail in live trading — Claude went 100% long with no stop-loss and got crushed. We are not making that mistake.

**Risk is a deterministic function of state**, not a prompt. It runs in pure Python, returns boolean approve/reject + reason, and is audited on every call.

## 2. Hard constants (Python — `risk/limits.py`)

| Constant | Value | Semantics |
|---|---|---|
| `MAX_DRAWDOWN_HALT_PCT` | `0.20` | Equity peak-to-trough — when this hits 20%, halt ALL new orders. Auto-resume requires manual `cli reset-drawdown` command. |
| `MAX_DAILY_LOSS_PCT` | `0.03` | Realized + unrealized day P&L — when day P&L ≤ -3%, pause new orders for the day. Existing positions held untouched. Auto-resume next market open. |
| `MAX_PER_TRADE_RISK_PCT` | `0.01` | Maximum loss on a single position assuming worst-case stop hit. (notional × stop-distance / equity). Reject signal if > 1%. |
| `MAX_CONCURRENT_POSITIONS` | `3` | Open positions count. New entry signals rejected at 3. Exit signals always processed. |
| `MAX_POSITION_NOTIONAL_PCT` | `0.40` | Single-position notional ceiling — no position larger than 40% of equity (protects against giant gap risk even if stop-loss is tight). |
| `WEEK_1_DOWN_25_THRESHOLD` | `0.25` | If equity drops 25%+ in first 7 calendar days of live trading, halt + manual review + halve capital protocol. |
| `LLM_BURN_CAP_MONTHLY_USD` | `400` | Hard cap on monthly LLM spend. Cold loop refuses to run if month-to-date spend would exceed this. |

## 3. Pre-trade checks (every signal)

In order, all must pass:

1. **Account-level**:
   - Drawdown halt active? → REJECT
   - Daily loss halt active? → REJECT
   - LLM monthly burn cap exceeded? → REJECT (with warning to operator)

2. **Position count**:
   - Open positions ≥ `MAX_CONCURRENT_POSITIONS` AND this is an entry? → REJECT
   - This is an exit signal? → ALWAYS APPROVE (subject to broker constraints)

3. **Sizing**:
   - Risk on this trade (notional × stop-distance / equity) > `MAX_PER_TRADE_RISK_PCT`? → REJECT
   - Notional > `MAX_POSITION_NOTIONAL_PCT × equity`? → REJECT or RESIZE DOWN (configurable per-strategy; default REJECT)

4. **Sanity**:
   - Symbol on permitted-list? → REJECT if not
   - Market closed and signal requires immediate fill? → DEFER to next open

Every check writes an `audit_events` row with `decision`, `reason_code`, `state_snapshot`.

## 4. Continuous monitoring (every second during market hours)

Runs in a separate watcher task:

- Recompute equity from positions + cash
- Update equity curve (1-row-per-minute) in Postgres
- If `current_equity / peak_equity ≤ 1 - MAX_DRAWDOWN_HALT_PCT`: trigger drawdown halt (set flag in Redis + write to Postgres + Telegram alert)
- If `day_pnl_pct ≤ -MAX_DAILY_LOSS_PCT`: trigger daily halt
- If both flags clear: business as usual

## 5. Kill-switch behavior

**Drawdown halt** (`-20% peak-to-trough`):
- Flag `risk:halt:drawdown = true` set in Redis
- Signal Generator and Execution refuse new entries
- Existing positions HELD (do not auto-liquidate — markets recover, panicking locks in losses)
- Telegram + email alert immediately
- Manual `cli reset-drawdown` required to clear (forces operator to acknowledge + check)

**Daily halt** (`-3% in one trading day`):
- Flag `risk:halt:daily:YYYYMMDD = true` set in Redis
- New entries refused for the rest of the trading day
- Auto-clear at next market open
- Telegram alert (not email — too noisy daily)

**Week-1 25%-down protocol** (live-only, first 7 calendar days):
- Trigger: equity ≤ 0.75 × deployed_capital within 168 hours of live-start
- Halt all trading
- Email + Telegram alert with diagnostic dump
- Operator manually: review trades, halve deployed capital (move 50% back to settled cash), document failure mode in `incident-NNN.md`, restart with reduced size

**LLM burn cap**:
- Cold loop refuses to start if `month_llm_spend_usd + estimated_run_cost > LLM_BURN_CAP_MONTHLY_USD`
- Manual override via `cli override-llm-cap --until YYYY-MM-DD` (operator acknowledges over-budget)

## 6. Risk-engine API (Python sketch)

```python
from dataclasses import dataclass
from typing import Literal

@dataclass(frozen=True)
class RiskDecision:
    approved: bool
    reason_code: str
    reason_text: str
    state_snapshot: dict

class RiskEngine:
    def check_signal(self, signal: Signal, portfolio: PortfolioState) -> RiskDecision:
        # ordered checks; first failure returns
        for check in self._pre_trade_checks:
            decision = check(signal, portfolio)
            if not decision.approved:
                return decision
        return RiskDecision(approved=True, reason_code="OK", reason_text="all checks passed", ...)
```

Every `RiskDecision` is logged to `audit_events` before returning.

## 7. What is explicitly NOT in this framework

- No "let the LLM decide if this trade is too risky" — risk is deterministic
- No leverage at v0 (Alpaca margin disabled in account config until proven)
- No options strategies at v0 (added in C-strategy after approval, with separate risk constants for options-specific Greeks limits)
- No crypto at v0 (volatility too high for $2k beginner)
- No discretionary override of risk halts via prompts or natural language — every override is a CLI command logged with operator identity

## 8. Reviewing + adjusting

Risk constants are reviewed:
- **Weekly** by the Strategy Improver agent — proposes adjustments based on realized vs expected, BUT only emits a recommendation; never auto-applies
- **Monthly** by operator — reviews recommendations, decides which to apply, commits change with rationale in commit message
- **Immediately** after any kill-switch fire — operator reviews whether the threshold was right or whether the system has a bug

Changes to risk constants ALWAYS require a code change + commit. Never a runtime config change. This is intentional friction.
