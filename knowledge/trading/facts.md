# Trading Facts (Observed)

> Facts here are observed truths about the system, market, or data. Append-only log. Date everything.

---

## Format

```
- YYYY-MM-DD — [source: backtest / paper / live / research] — <fact>
```

---

## Seed facts (from research phase, 2026-05-22)

- 2026-05-22 — [research] — @0x_Discover is a content/promoter account on X, not a verified operator. The wallets in his screenshots (swisstony, gabagool22, 0x8dxd) are real and run latency arbitrage on Polymarket/Kalshi, not LLM-driven trading.
- 2026-05-22 — [research] — nof1.ai Alpha Arena (Oct-Nov 2025) put 6 frontier LLMs on Hyperliquid with real capital. Claude Sonnet 4.5 went 100% long with no stop-loss and was crushed on the reversal. Chinese models (Qwen 3 Max, DeepSeek V3.1) won.
- 2026-05-22 — [research] — TradingAgents (78.5k stars) does NOT have broker SDK imports in its core loop. It is a research artifact. Decisions are strings.
- 2026-05-22 — [research] — NautilusTrader is LGPL-3.0; linking is fine for closed-source commercial use, modifying the core requires upstreaming. Apache-2.0 layer on top is the cleanest commercial path.
- 2026-05-22 — [research] — Alpaca paper-trading uses identical endpoints to live, with 7+ years of historical data and 10k API calls/min. Best agent-development sandbox in retail.
- 2026-05-22 — [research] — June 4 2026: PDT $25k rule disappears under new risk-based margin rules.
- 2026-05-22 — [research] — Hetzner CPX21 (3 vCPU, 4GB RAM, Falkenstein DE) is ~$8/mo and adequate for v0 single-VM deployment.
- 2026-05-22 — [research] — 2026 academic survey of 19 LLM-trading studies: only 2 had reproducible train/test splits, only 1 modeled transaction costs explicitly, only 1 handled survivorship bias. Treat all "30% annualized" claims as marketing until reproduced.
- 2026-05-22 — [research] — Spain taxes worldwide income for tax residents (IRPF). Single-member US LLC profits pass through to the resident → Spanish tax applies regardless of whether the money sits in a US account.
- 2026-05-22 — [research] — Polymarket arbitrage windows in 2026 are ~2.7 seconds (down from ~12 seconds in 2024). 92.4% of Polymarket traders lose money overall. Retail-scale latency arb on prediction markets is not viable without colocated infra.

(Append new observations chronologically.)
