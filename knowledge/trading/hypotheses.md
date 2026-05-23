# Trading Hypotheses (To Confirm)

> Hypotheses are patterns suspected but not yet confirmed 3+ times across two contexts. Test them deliberately.
> Format below.

---

## Template

```
## H-NNN: <short name>

- **Stated**: YYYY-MM-DD
- **Confirmations**: 0  (target: 3 from ≥2 contexts to graduate to rule)
- **Contradictions**: 0
- **Description**: What the hypothesis predicts.
- **Why we suspect it**: Source / motivation.
- **How to test**: Concrete experiment that would confirm or refute.
- **Latest evidence**: YYYY-MM-DD — [paper/live/backtest] — [result + commit SHA if applicable]
```

---

## Seed hypotheses for v0 (to test as we build)

### H-001: Multi-LLM ensemble net of token cost beats single-LLM ensemble

- **Stated**: 2026-05-22
- **Confirmations**: 0
- **Contradictions**: 0
- **Description**: An ensemble of Claude + GPT + Gemini + Kimi + DeepSeek for cold-loop research produces signals with higher expected alpha AFTER token cost than using Claude alone with 5x the budget.
- **Why we suspect it**: nof1.ai Alpha Arena showed Chinese models won — different model families have different blind spots. Diversity premium.
- **How to test**: Run two parallel cold loops for 30 days: (a) multi-LLM ensemble, (b) Claude-Opus-only with equivalent budget. Compare daily P&L on identical signal lists. Net of token cost.
- **Latest evidence**: —

### H-002: Quant momentum on liquid ETFs beats S&P 500 risk-adjusted

- **Stated**: 2026-05-22
- **Confirmations**: 0
- **Contradictions**: 0
- **Description**: A 12/1 dual-momentum strategy on SPY, QQQ, IWM + sector ETFs, rebalanced weekly, generates Sharpe > 1.0 over 5-year backtest and matches in paper.
- **Why we suspect it**: 30+ years of momentum literature (Jegadeesh, Asness, Moskowitz).
- **How to test**: M1 backtest, then 14-day paper.
- **Latest evidence**: —

### H-003: LLM news overlay improves momentum strategy returns by ≥ 10%

- **Stated**: 2026-05-22
- **Confirmations**: 0
- **Contradictions**: 0
- **Description**: The 30% LLM news/sentiment overlay (cold loop) added on top of pure quant momentum improves total return by ≥ 10% over the same period, after LLM token cost.
- **Why we suspect it**: Earnings/macro events move prices in ways pure momentum signals lag on.
- **How to test**: 60-day paper run of pure momentum vs momentum+LLM-overlay. Compare net P&L.
- **Latest evidence**: —

### H-004: Cash-secured-put + covered-call income on dividend ETFs compounds at 8-15% annualized with low drawdown

- **Stated**: 2026-05-22
- **Confirmations**: 0
- **Contradictions**: 0
- **Description**: Selling 30-45 DTE puts and calls at 0.20-0.30 delta on SCHD/VYM-class ETFs generates 8-15%/yr with max drawdown < 15%.
- **Why we suspect it**: Well-documented in options vol-harvesting literature; rarely catastrophic on quality dividend ETFs.
- **How to test**: 5-year backtest with realistic IV regime variation, then 14-day paper. Requires Alpaca options approval level 2-3.
- **Latest evidence**: —

### H-005: Paper-to-live performance decay < 0.3% per trade

- **Stated**: 2026-05-22
- **Confirmations**: 0
- **Contradictions**: 0
- **Description**: When we move from paper to live on Alpaca, per-trade P&L decays by less than 0.3% versus the paper expectancy (the rest is slippage / fee model accuracy).
- **Why we suspect it**: Alpaca paper uses real market data; the main divergence sources are slippage realism + fill-price gap.
- **How to test**: For the first month live, compare per-trade live P&L to its paper-mode equivalent on the same signals.
- **Latest evidence**: —

### H-006: SessionStart hook reading CLAUDE.md + KB index reduces session ramp-up cost by ≥ 30%

- **Stated**: 2026-05-22
- **Confirmations**: 0
- **Contradictions**: 0
- **Description**: Sessions started with the SessionStart hook loading project context auto-magically use fewer tokens before first useful action than ones without.
- **Why we suspect it**: Standard pattern from the cheat sheet; reduces "what's this project again?" overhead.
- **How to test**: Compare /usage at end of comparable sessions with hook enabled vs disabled.
- **Latest evidence**: —

(Add new hypotheses with format above as observations emerge.)
