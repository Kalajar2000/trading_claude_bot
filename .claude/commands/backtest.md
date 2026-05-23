---
description: Run a 5-year backtest on a strategy. Output Sharpe/Sortino/DD/win-rate.
---

Backtest strategy `$ARGUMENTS` against historical data and report key metrics.

Steps:

1. Verify the strategy exists at `src/trading_bot/strategy/$ARGUMENTS.py`. If not, list all available strategies (`ls src/trading_bot/strategy/`) and stop.

2. Run:
   ```
   uv run trading-bot backtest \
     --strategy $ARGUMENTS \
     --years 5 \
     --report backtest_results/$ARGUMENTS-$(date +%Y%m%d-%H%M%S).html \
     --commissions alpaca \
     --slippage realistic
   ```
   Use Alpaca's actual commission schedule and a realistic slippage model (bid-ask + market impact for small caps). Do NOT use zero-cost / zero-slippage — that's how backtests lie.

3. Parse the report and surface:
   - Sharpe (annualized)
   - Sortino (annualized)
   - Max drawdown (% peak-to-trough)
   - Win rate (% of trades profitable)
   - Average trade (in % and $ on $2k base)
   - Monthly returns table
   - Calmar ratio (return / max DD)
   - Profit factor (gross gain / gross loss)

4. Apply quality gates (do NOT promote a failing strategy to paper trading):
   - Sharpe ≥ 0.8 (less = noisy, not worth trading)
   - Max DD ≤ 25% (more = blows up our 20% halt before it can recover)
   - Win rate either > 55% OR profit factor > 1.5 (otherwise variance dominates)
   - At least 50 trades in the 5-year window (otherwise insufficient sample)

5. Final verdict (one line):
   - "PASS: Sharpe X, DD Y% — ready for 14-day paper validation. Run `uv run trading-bot paper-trade --strategy $ARGUMENTS` next."
   - "FAIL: [reason]. Iterate on the strategy logic in src/trading_bot/strategy/$ARGUMENTS.py before re-running."

NEVER recommend going live based on backtest alone. Backtests overfit. Live decisions require 14 days of positive paper-trading expectancy after costs.
