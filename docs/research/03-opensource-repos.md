# Open-Source Multi-LLM / Agent Trading Repos — Survey

> Research date: 2026-05-22 (background subagent)
> Purpose: identify what to fork, what to study, what to ignore.
> **Headline**: Almost nothing in the LLM-agent trading space is production-ready. The major "multi-agent LLM trading" repos (TradingAgents, FinRobot, ai-hedge-fund) are research/sim-only — no broker SDK in core. Production-grade execution engines (NautilusTrader, Hummingbot, Lean, Freqtrade) have zero native LLM integration. The right architecture is **hybrid**: wrap a TradingAgents-style decision layer around a hardened execution engine (NautilusTrader or Lean).

## Reality check on academic LLM trading

A 2026 academic survey of 19 LLM-trading studies found only:
- **2** with extractable train/test splits
- **1** with explicit transaction-cost modeling
- **1** with survivorship handling

The "30% annualized" claims in TradingAgents and similar repos are likely overfit. **LiveTradeBench** paper explicitly shows static-benchmark winners underperform live. Treat all reported returns as marketing.

## Ranked Shortlist (10 repos, 100-word verdicts each)

### 1. NautilusTrader — `nautechsystems/nautilus_trader`
**Stars:** 22.9k | **License:** LGPL-3.0 | **Last release:** v1.227 (active May 2026) | **LLM:** None | **Verdict: COPY-FORK (execution layer)**

Production-grade Rust core (67%) + Python control plane (25%), nanosecond event-driven simulation with research-to-live parity (same code backtest and live). 16+ venues including Binance, Coinbase, Bybit, Interactive Brokers, dYdX, Hyperliquid, Databento. Deterministic execution, breakable changes between minors but actively maintained by a real systems team. No LLM hooks, but the architecture is the cleanest target to bolt agents onto. **LGPL-3.0 is the catch** — linking is fine commercially, but modifying core requires upstreaming. This is the foundation a serious multi-LLM trading product should sit on.

### 2. TradingAgents — `TauricResearch/TradingAgents`
**Stars:** 78.5k (note: rapid growth, possibly inflated) | **License:** Apache-2.0 | **Last release:** v0.2.5 (May 2026) | **Verdict: STUDY-THEN-REBUILD**

The canonical multi-agent debate framework: 4 analysts (fundamentals, sentiment, news, technical), bull/bear researchers with structured debate, trader, risk manager, portfolio manager. LangGraph-based, multi-LLM provider support, persistent decision log, reflection loop. **Reading the core code** (`trading_graph.py`): no broker SDK imports, decisions are strings, `yfinance` used only retrospectively. It's a research artifact — the "30.5% annualized" arxiv number is unreplicated by third parties. Steal the agent topology and prompt structure, rewrite execution on a real engine. Apache-2.0 makes the IP safe to commercialize.

### 3. Hummingbot — `hummingbot/hummingbot`
**Stars:** 18.6k | **License:** Apache-2.0 | **Last release:** v2.14 (April 2026) | **Verdict: COPY-FORK (for crypto market-making)**

The most battle-tested open-source crypto execution platform: 140+ venues, $34B+ in reported user volume, used by institutional desks running custom Hummingbot instances. Real CEX/DEX coverage (Binance, Coinbase, Hyperliquid, dYdX, Uniswap via Gateway). Recently shipped an MCP server letting Claude/Gemini drive Hummingbot directly. Focused on market-making/arbitrage rather than directional alpha, but the connector library alone is the best in open source. If our strategies are crypto-quote-driven, fork this; if directional/multi-asset, NautilusTrader is a better base.

### 4. QuantConnect Lean — `QuantConnect/Lean`
**Stars:** 19.1k | **License:** Apache-2.0 | **Verdict: STUDY (or use the SaaS)**

C# core (94%) with Python bindings, 20+ brokerages including IBKR, Tradier, Schwab, Alpaca, Binance, Kraken. Production-quality execution and the cleanest research-to-live story among traditional-finance engines. **Drawbacks:** C# primary makes Python LLM agent integration awkward, the L-MICRO node has only 512MB RAM, December 2025 update broke warm-up for some users, no native EU venues. Best if you want to ride QuantConnect's hosted infra; less attractive as a fork base if you're Python-first. Apache-2.0 is permissive.

### 5. Freqtrade — `freqtrade/freqtrade`
**Stars:** 50.6k | **License:** GPL-3.0 | **Verdict: STUDY (GPL is a problem)**

The most popular open-source crypto bot, 15+ spot + 6+ futures exchanges, FreqAI for ML-driven adaptive strategies (now with PyTorch early stopping). Mature dry-run, position sizing, Telegram control, healthy Discord. **GPL-3.0 license blocks commercial closed-source forking** — any product shipped using core Freqtrade must be GPL'd. Take design ideas (their FreqAI retraining loop is solid prior art) but don't link against it for a commercial product. Plenty of community strategies but few documented real-money profit cases — bias is anecdotal.

### 6. ai-hedge-fund — `virattt/ai-hedge-fund`
**Stars:** 59.1k | **License:** MIT | **Verdict: STUDY (prompt designs only)**

The "Buffett/Munger/Burry/Ackman/Wood as agents" repo that went viral. 19 agents — 12 superinvestor personas + 6 analytical specialists + portfolio manager. 13 LLM providers, React/TypeScript frontend, FastAPI backend. **Trades nothing** — explicit disclaimer "the system does not actually make any trades." Pure recommendation engine. Steal the superinvestor-persona prompts and the multi-perspective debate structure; the rest is React UI and educational packaging. MIT license is friendly.

### 7. AlpacaTradingAgent — `huygiatrng/AlpacaTradingAgent`
**Stars:** 213 | **License:** Apache-2.0 | **Verdict: STUDY (proof of concept)**

Small repo but worth studying as the cleanest open-source example of TradingAgents wired to a real broker. Five analysts + researcher debate + trader + risk manager, with toggleable `ALPACA_USE_PAPER`, real-time risk via Alpaca, EOD focus, LangGraph checkpoints. Apache-2.0. Code quality is reasonable but it's a one-person project (117 commits) — don't depend on it as infrastructure, but it's the best reference for the "TradingAgents → real broker" wiring we'll need to build ourselves.

### 8. Qlib — `microsoft/qlib`
**Stars:** 43.3k | **License:** MIT | **Verdict: STUDY (for ML factor pipeline, not LLM)**

Microsoft's quant ML platform with 20+ pre-built models (LightGBM through Transformer), point-in-time DB, RL execution framework, RD-Agent for LLM-driven factor mining. Sophisticated backtesting; live trading exists but isn't the focus and lacks documented broker integrations. The RD-Agent component is the most interesting piece — uses LLMs to autonomously search for alpha factors. Worth studying for ML pipeline architecture even if we don't adopt the runtime. MIT license. Probably overkill if going agent-driven rather than factor-driven.

### 9. FinRobot — `AI4Finance-Foundation/FinRobot`
**Stars:** 7k | **License:** Apache-2.0 | **Verdict: IGNORE (notebooks, not a system)**

66.5% Jupyter notebooks, 21.5% HTML — that ratio tells you it's a paper-and-demo artifact, not a trading platform. Produces nice PDF equity research reports via FMP/Finnhub/SEC integration. No broker connectors. Sister project FinGPT (20.3k stars, MIT) is purely fine-tuning infrastructure for financial LLMs — no trading. Take FinRobot's report-generation prompts if needed for analyst-quality outputs, otherwise skip. The AI4Finance brand has academic credibility but minimal production engineering.

### 10. ATLAS — `chrisworsey55/atlas-gic`
**Stars:** 1.9k | **License:** present | **Verdict: STUDY (the idea, not the code)**

Marketing-heavy. 25 agents (10 macro, 7 sector, 4 superinvestor philosophy, 4 decision), Karpathy-style autoresearch loop, Darwinian agent-weight selection on rolling Sharpe, automatic prompt rewriting via git. Claims "+22% over 173 days live." **The trained prompts — the actual IP — are explicitly withheld from the repo.** What's released is scaffolding. The architecture (evolutionary prompt selection with git-tracked revert/keep) is genuinely novel and worth implementing ourselves. Don't expect to deploy ATLAS as released.

## Also-rans (skip or look-only)

- **VeighNa/vnpy** (40.8k): excellent for Chinese markets (CTP, Mini, SOPT), v4 added `vnpy.alpha` ML module. Skip if our venues are global.
- **Jesse** (7.9k, MIT): nice Python crypto framework, JesseGPT assistant for *writing strategies*, not for trading. Worse fit than Freqtrade or NautilusTrader.
- **OctoBot** (6k, GPL-3.0): consumer-grade crypto bot with OpenAI/Ollama hooks for retail. GPL blocks commercial use.
- **Backtrader** (21.6k, GPL-3.0): effectively abandoned by upstream, no PyPI release in 12 months, GPL.
- **OpenBB Terminal** (67.9k, AGPLv3): data platform not execution. AGPL is toxic for closed-source SaaS.
- **NOFX (`SkywalkerJi/nofx` and forks):** **AVOID.** SlowMist found critical vulnerabilities (Oct 2025 commit enabled default admin mode with no auth), real users lost wallet keys and exchange API credentials; project also has unresolved equity disputes. Negative production evidence.
- **AutoHedge** (2.8k, MIT): Solana-only execution, 37 commits, marketing-heavy.
- **StockBot on Groq, FinMem, PrimoAgent, OpenTrade.ai, gpt-trader, Stockagent, LLM-Trading-Lab, ChatGPT-Micro-Cap-Experiment:** demos, papers, or one-person experiments. None are infrastructure.
- **OpenFinClaw, FinClaw:** flashy marketing, low GitHub credibility, no proven track record.

## Real validation signal: nof1.ai's Alpha Arena

The most credible real-money LLM-trading data point is **nof1.ai's Alpha Arena** (Oct–Nov 2025), where Qwen 3 Max, DeepSeek V3.1, GPT-5, Gemini 2.5 Pro, Grok 4, and Claude Sonnet 4.5 traded crypto perps on Hyperliquid with real capital. Chinese models dominated; Claude went 100% long with no hedging or stop-loss and got crushed on the reversal.

**Takeaway**: raw frontier-LLM trading without an explicit risk-management layer fails in live conditions. Whatever we build needs **hard-coded risk constraints around the LLM**, not delegated to it.

## Top-3 Recommendation

### #1 — Hybrid: NautilusTrader (execution) + TradingAgents-style topology (decision)

This is what production teams running profitable LLM strategies in 2026 are doing per the lessons-learned literature: **LLMs interpret and decide, deterministic engines execute**. NautilusTrader gives Rust-grade reliability, research-to-live parity, multi-venue connectors. Build the agent layer in Python on top, modeled on TradingAgents (analysts → bull/bear debate → trader → risk manager), but with the **risk manager and execution layer being hard-coded rules in NautilusTrader, not LLM prompts**. Apache-2.0 + LGPL-3.0 — commercially deployable as long as we don't modify NautilusTrader core.

### #2 — Hummingbot fork (if crypto-first)

If scope is crypto only and includes market-making, this is faster to ship. 140+ venues already integrated, Apache-2.0, the MCP server lets Claude drive it natively. Build agent decision layer that emits orders via Hummingbot connectors. Skip its built-in directional strategies. Real-world volume evidence is the strongest in open source.

### #3 — QuantConnect Lean + LeanCLI (if traditional brokers and regulated assets)

If we need IBKR, Schwab, Tradier, or equity-options-futures coverage, Lean is the only Apache-2.0 option with real production track record. The pain is C# core and platform stability incidents — but we get the broadest regulated-broker coverage in open source. Use the OSS engine, write strategies in Python, host yourself rather than on QC cloud.

## What we would NOT do

Do not base the project on TradingAgents, ai-hedge-fund, FinRobot, ATLAS, NOFX, or any LLM-agent repo as execution foundation. They are demos, papers, or marketing artifacts. **Take prompt designs and agent topologies from them as inspiration; rewrite against a real engine.** Do not trust any backtested return claim from a paper repo — the academic literature itself shows systemic reproducibility problems and live performance lags backtests sharply.

## Sources

- [TradingAgents (TauricResearch)](https://github.com/TauricResearch/TradingAgents)
- [FinRobot](https://github.com/AI4Finance-Foundation/FinRobot)
- [FinGPT](https://github.com/AI4Finance-Foundation/FinGPT)
- [Qlib](https://github.com/microsoft/qlib)
- [Hummingbot](https://github.com/hummingbot/hummingbot)
- [Freqtrade](https://github.com/freqtrade/freqtrade)
- [Jesse](https://github.com/jesse-ai/jesse)
- [NautilusTrader](https://github.com/nautechsystems/nautilus_trader)
- [VeighNa / vnpy](https://github.com/vnpy/vnpy)
- [OctoBot](https://github.com/Drakkar-Software/OctoBot)
- [QuantConnect Lean](https://github.com/QuantConnect/Lean)
- [Backtrader](https://github.com/mementum/backtrader)
- [OpenBB](https://github.com/OpenBB-finance/OpenBB)
- [ai-hedge-fund (virattt)](https://github.com/virattt/ai-hedge-fund)
- [AlpacaTradingAgent](https://github.com/huygiatrng/AlpacaTradingAgent)
- [ATLAS-GIC](https://github.com/chrisworsey55/atlas-gic)
- [NOFX (skywalkerji)](https://github.com/SkywalkerJi/nofx)
- [AutoHedge](https://github.com/The-Swarm-Corporation/AutoHedge)
- [awesome-ai-in-finance curated list](https://github.com/georgezouq/awesome-ai-in-finance)
- [Nof1 Alpha Arena live-trading competition](https://nof1.ai/)
- [SlowMist NOFX vulnerability disclosure](https://slowmist.medium.com/threat-intelligence-analysis-of-the-nofx-ai-automated-trading-vulnerability-e4f4664ad1e6)
- [LiveTradeBench / Academic survey on LLM trading reproducibility (arxiv)](https://arxiv.org/abs/2602.23330)
- [Backtrader maintenance status (Snyk)](https://snyk.io/advisor/python/backtrader)
- [QuantConnect Review 2026](https://www.newtrading.io/quantconnect-review/)
- [Hummingbot institutional usage](https://hummingbot.org/blog/from-hedge-fund-to-market-making-bot-the-hummingbot-origin-story/)
