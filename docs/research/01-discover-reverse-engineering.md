# Discover (@0x_Discover) Reverse-Engineering

> Research date: 2026-05-22 (background subagent)
> Purpose: ground-truth the Twitter inspiration for this project before copying anything.
> **Headline finding**: Discover is a content/alpha-promoter account, not a verified operator. The architectures he narrates are real and replicable patterns, but the edge belongs to the wallets he profiles (latency arbitrage on prediction markets), not to multi-LLM debate. The LLM layer in his story is decoration around an arbitrage primitive.

## 1. Exact handle and identity

Handle: **@0x_Discover** (not `x0r_Discover`). Display name "Discover". Related Telegram presence at **@Discover_0x**. Pseudonymous; **no real-name, location, or face publicly tied**. No LinkedIn, GitHub, Substack, or Medium under this handle. Pre-2026 history is sparse (a Solana token-sniping post in early 2025); trading-bot focus appears to be a 2026 pivot, viral threads mostly mid-March through May 2026. Premium subscriber posting screenshot-heavy alpha threads — not a verified-identity public figure.

## 2. Exchange / venue

Screenshots almost certainly come from **Polymarket and Kalshi**, not Hyperliquid/Binance/Bybit. Every viral thread is about **prediction markets** — BTC/ETH/SOL "5-minute" and "15-minute" UP/DOWN markets are Polymarket and Kalshi products. The "8 BTC / 11 SOL every 1 minute" framing fits Polymarket's 1-minute crypto buckets where contracts (not coins) trade in size proportional to dollar value. The "$24M / $83M" values you saw are likely Polymarket *traded volume* figures of profiled wallets (e.g. swisstony's $22.6M), not account balances. He does not appear to trade equities and does not operate on Hyperliquid/CEX perps based on any thread located.

## 3. LLM mix

Every thread mentions **Claude** (specifically Claude Code) and only Claude. There is no mention of GPT-4/5, Gemini, Llama, DeepSeek, or local models in any of his public threads. Specific Anthropic versions are **not disclosed**. He brands Claude as "essentially AGI" — marketing language, not architecture detail.

## 4. Agent topology

Does not describe **his own** topology; narrates other operators' systems.

The two architectures detailed:

- **"6-layer agent system" (Chinese engineer)**: Monitoring agent (24/7 mispricing scan, writes memory, sends Telegram alerts), Research agent (parses news/X/macro each morning), Trading agent (reads research memory, executes). Remaining three layers not enumerated in indexable copy — likely Risk, Backtest, and Reporting.
- **"ClawdBot 6-agent build"**: Claim that a single 6-hour Claude Code session built a complete 6-agent Polymarket system unsupervised. Communication is via **shared `.md` memory files** ("the entire system is just plain .md text files"), with Telegram for alerts — file-based shared state, not a message bus.

**Flag**: He never shares his own production topology, only narrated reconstructions of bots he observed on-chain (swisstony, gabagool22, "Chinese engineer wallet"). Major credibility gap.

## 5. Prompt structure

**No system prompts have been leaked or shared.** He alludes to "CLAUDE.md" files and "the only prompt you need" hooks, but the actual prompt text is paywalled behind his copytrade bot link or simply not posted. Roan/@RohOnChain — frequently cross-referenced in the same cluster — has posted the math (Bregman divergence, Frank-Wolfe, Kelly sizing with `α=0.9`) but not the prompts either.

## 6. Infrastructure (inferred)

**Local-machine + tmux + Claude Code**, matching the multi-monitor screenshots. Narrated examples reference **$20/month VPS** setups (Blake.ETH's writeup of wallet 0x8dxd), Telegram bots for alerts, Polygon RPC nodes for Polymarket access, and **plain markdown files for agent memory**. No mention of Kubernetes, LangGraph, AutoGen, Temporal, or any orchestration framework. The ClawdBot/OpenClaw stack he boosts is a self-hosted Claude Code wrapper. No cloud provider named.

## 7. Risk management

Cites but does not demonstrate operating the standard Polymarket arbitrage risk toolkit:

- **Kelly criterion with fractional sizing** (Roan's "2% bet at 10% edge")
- **90% extraction cap** (`α=0.9`, stop before full convergence)
- **Max-drawdown discipline** — the "$600K bot" thread claims 3.5% max DD, implausibly low; red flag
- **Basis risk on resolution criteria** (Polymarket/Kalshi US-shutdown divergence example)

He has never posted a max-loss day or a losing-week recap. That itself is a tell.

## 8. Public code / blog / open-source

**None under this handle.** No GitHub, no Substack, no Medium, no personal blog. Repos that surface in adjacent searches (`Polymarket/agents`, `alsk1992/CloddsBot`, `HKUDS/AI-Trader`, `TauricResearch/TradingAgents`, `kvrancic/algorithmic-trading-bot`) are by other authors. Closest "code" he shares are screenshots of Claude Code terminal output and references to OpenClaw/ClawdBot, which is **Peter Steinberger's** project (Clawdbot → MoltBot → OpenClaw), not his. He appears to promote OpenClaw/Hermes Agent skills, suggesting probable **affiliate revenue** (OpenClaw runs a 20-40% referral program).

## 9. Verifiable evidence of profitability

**Nothing of his is independently verified.** The wallets he cites (swisstony `0x204f72f3...`, gabagool22 `0x6031b6ee...`, 0x8dxd) are real and on-chain verifiable via polymarketanalytics.com and the Polymarket leaderboard — those operators' P/L is genuine. But 0x_Discover is **describing other people's wallets**, not his own. **Zero** posts where he shares his own Polymarket profile, wallet address, or on-chain P/L trail. The $51.07 / $24M / $83M numbers in your screenshots are almost certainly screenshots of *other* wallets he's profiling.

## 10. Controversy / skepticism

Substantial. Multiple high-quality debunks:

- **Federico M. Glancszpigel** — "Debunking the 'Polymarket Dream'" (Medium, Apr 2026): most viral "AI bot" claims are infeasible for retail; real profits go to co-located market makers with sub-10ms latency.
- **Jatin Prasad** — "Don't Fall for the Viral Clawdbot Polymarket Arbitrage Setup" (Medium): targets the ClawdBot ecosystem Discover promotes.
- **Cryptonews** — "Is Clawdbot Creating a 99% Win-Rate on Polymarket?": direct critique of win-rate claims.

Documented base rates:
- **92.4% of Polymarket traders lose money**
- Arbitrage windows are now **~2.7 seconds** (down from 12.3s in 2024)
- Median arbitrage spread is **0.3%**

**Security warning**: Kaspersky reported 21,639 exposed OpenClaw instances; StepSecurity found a malicious Polymarket bot in a hijacked dev-protocol GitHub org stealing wallet keys — directly adjacent to tools Discover boosts.

## Bottom line for our build

Treat 0x_Discover as an **alpha-promoter / content account**, not a verified operator. Architectures he describes (6-agent monitor/research/trade split, markdown memory, Telegram alerts, Claude Code in tmux) are real and replicable patterns, but on-chain edge belongs to **wallets he covers** (swisstony, gabagool22, 0x8dxd) — latency arbitrage on Polymarket/Kalshi, not LLM "intelligence."

If we're "inspired by this", the load-bearing infrastructure of the actual money-makers is **co-located low-latency execution + Polygon RPC**, not multi-agent prompt chains. The LLM layer is decoration around an arbitrage primitive.

## Sources

- [Discover on X — Polymarket quant bot thread](https://x.com/0x_Discover/status/2042900690087952628)
- [Discover on X — Chinese engineer + Claude 6-layer thread](https://x.com/0x_Discover/status/2053418402853642628)
- [Discover on X — ClawdBot 6-agent build thread](https://x.com/0x_Discover/status/2028587568997044248)
- [Discover on X — swisstony $5 to $4.7M thread](https://x.com/0x_Discover/status/2029852543212245063)
- [Discover on X — Polymarket latency bot $800 to $5,000 thread](https://x.com/0x_Discover/status/2031767166681329947)
- [Discover on X — $600K Claude BTC bot thread](https://x.com/0x_Discover/status/2037532968713855172)
- [Discover on X — Polymarket $9,432 copy-trading thread](https://x.com/0x_Discover/status/2016173856113774764)
- [Discover on X — copytrade bot promo](https://x.com/0x_Discover/status/2017515436988899739)
- [Telegram: @Discover_0x](https://t.me/Discover_0x)
- [Roan (@RohOnChain) on X — math roadmap thread](https://x.com/RohOnChain/status/2017314080395296995)
- [Roan on X — Bregman divergence formula](https://x.com/RohOnChain/status/2019493446889927065)
- [Roan on X — Kelly sizing on Polymarket](https://x.com/RohOnChain/status/2021050990942711849)
- [Debunking the "Polymarket Dream" — Federico M. Glancszpigel](https://fglancszpigel.medium.com/debunking-the-polymarket-dream-d67ba3922e4b)
- [Don't Fall for the Viral Clawdbot Polymarket Arbitrage Setup — Jatin Prasad](https://medium.com/coding-nexus/dont-fall-for-the-viral-clawdbot-polymarket-arbitrage-setup-ba00c31d3d68)
- [Is Clawdbot Creating a 99% Win-Rate on Polymarket? — Cryptonews](https://cryptonews.com/exclusives/is-clawdbot-creating-a-99-win-rate-on-polymarket/)
- [The House Always Wins — Blockhead](https://www.blockhead.co/2026/05/05/the-house-always-wins-whos-really-profiting-from-prediction-markets/)
- [swisstony on Polymarket Analytics](https://polymarketanalytics.com/traders/0x204f72f35326db932158cba6adff0b9a1da95e14)
- [gabagool22 on Polymarket](https://polymarket.com/@gabagool22)
- [Polymarket Leaderboard](https://polymarket.com/leaderboard/overall/all/volume)
- [Blake.ETH on X — wallet 0x8dxd latency arb breakdown](https://x.com/BlakeNastri2403/status/2007315124089139208)
- [Polymarket Programmer Turns $5 into $3.7M — Phemex News](https://phemex.com/news/article/algorithm-exploits-broadcast-lag-to-turn-5-into-37m-on-polymarket-53969)
- [Malicious Polymarket Bot in Hijacked dev-protocol GitHub Org — StepSecurity](https://www.stepsecurity.io/blog/malicious-polymarket-bot-hides-in-hijacked-dev-protocol-github-org-and-steals-wallet-keys)
- [Polymarket users lost millions to bot-like bettors — DL News](https://www.dlnews.com/articles/markets/polymarket-users-lost-millions-of-dollars-to-bot-like-bettors-over-the-past-year/)
- [$40 Million 'Free Money' Glitch in Crypto Prediction Markets — Yahoo Finance](https://finance.yahoo.com/news/40-million-free-money-glitch-175718421.html)
