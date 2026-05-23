# Trading Rules (Confirmed)

> Rules here are confirmed patterns. Apply by default unless contradicted by new data.
> Format: `## [N|context] — Rule name` where N is confirmation count and context is source (backtest, paper, live, framework).
> Framework-seeded rules start at confirmation = 0 and need observation-based confirmation to graduate.

---

## [0|framework] LLMs in cold loop only

Hot-loop LLM calls eat profit faster than they generate alpha. The hot loop reads pre-computed signals from `SignalCache` (Redis) only. Cold loop writes the cache once per day plus on scheduled events (earnings, FOMC).

**Source**: nof1.ai Alpha Arena Oct-Nov 2025 (live data); token-cost math at retail capital scale.
**How to confirm or refute**: Compare paper-trading P&L with vs. without cold-loop output. Net of LLM cost MTD.

---

## [0|framework] Risk constants are deterministic Python

`src/trading_bot/risk/limits.py` constants are the source of truth. No LLM, prompt, runtime config, or hook may override them. Changes require a commit + rationale.

**Source**: Alpha Arena disaster (Claude 100% long, no stop-loss, crushed on reversal).
**How to confirm or refute**: Inspect every risk decision in the audit log; verify all reference the hard-coded constants.

---

## [0|framework] Paper before live, 14 days minimum, positive expectancy after costs

Every strategy needs ≥14 days of paper-trading with positive expectancy AFTER Alpaca commissions and observed slippage before any live capital.

**Source**: standard quant practice; reproducibility crisis in academic LLM-trading literature (only 1/19 papers modeled transaction costs).
**How to confirm or refute**: For each live strategy, compare live first-30-day P&L to its paper expectancy. If live consistently underperforms paper by > 0.5%/trade, the gate is too loose.

---

## [0|framework] Daily-loss halt at 3% of account

When realized + unrealized day P&L reaches -3% of account equity, pause new orders for the day. Existing positions HELD (do NOT auto-liquidate).

**Source**: aggressive enough to avoid death-spiral days, loose enough to ride normal vol.
**How to confirm or refute**: Track how often the daily halt fires AND whether resuming next day improved or worsened total return.

---

## [0|framework] Drawdown halt at 20%, manual reset only

When equity drops 20% peak-to-trough, halt ALL new orders. Positions HELD. Manual operator action required to reset.

**Source**: forces operator to actually look at what's broken vs. letting the system spiral.
**How to confirm or refute**: When/if it fires, did the manual review reveal a real problem (good) or just normal vol (threshold too tight)?

---

## [0|framework] Per-trade max risk 1% of equity

A signal whose worst-case loss (notional × stop-distance) exceeds 1% of account equity is rejected at the risk engine.

**Source**: Kelly with safety margin for retail; classic position-sizing literature.
**How to confirm or refute**: Track rejection rate. If > 50% of signals are rejected by this constraint, the strategy is sized too aggressively; if < 1%, possibly too conservative for the expected edge.

---

## [0|framework] Max 3 concurrent positions

New entry signals rejected when 3 positions are open. Exit signals always processed.

**Source**: keeps concentration risk and operator-mental-load manageable at v0.
**How to confirm or refute**: Compare paper P&L with 3 vs 5 vs 10 max concurrent. Look for diminishing returns.

---

## [0|framework] Audit log everything

Every signal, risk check, order, fill, LLM call, parameter change goes to `audit_events` in Postgres before any other side effect.

**Source**: if it's not in the audit log, we can't replay or debug; non-negotiable for any real-money system.
**How to confirm or refute**: Spot-check by reconstructing 5 random trades end-to-end from the audit log alone. If you can't, the audit is broken.

---

## [0|framework] Outperform target is realistic retail frontier, not Renaissance

We aim to beat the top deployable retail systematic strategies, NOT Renaissance/Citadel/Jane Street. Honest framing prevents over-leverage and capital ruin.

**Source**: Renaissance has 30+ years, FPGAs, microwave links, $10B+ AUM. We have $2k and 2h/day. Different game.
**How to confirm or refute**: After 6 months, compare to S&P 500 + a basket of public quant ETFs (e.g. QAI, MTUM). If we beat them risk-adjusted, the target is achievable.

---

(New rules graduate from `hypotheses.md` only after 3+ confirmations from at least two contexts.)
