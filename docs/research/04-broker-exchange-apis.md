# Broker / Exchange API Survey for AI-Agent Algorithmic Trading

> Research date: 2026-05-22 (background subagent)
> Purpose: pick execution venues based on jurisdiction, capital, asset class (to be set by Q2).
> Compiled details may shift; verify the lines we'll depend on before committing capital.
> **Headline**: Alpaca for learn/paper, IBKR for serious onshore profit, Hyperliquid/Bybit for crypto-perp HFT (regulatory caveats apply, especially for US persons).

## Bucket A: Crypto Exchanges

| Exchange | API Quality | Latency (retail) | Fees @ $10k-$100k | Min cap / KYC | Jurisdictions | Assets | Leverage | Data | Sandbox | Reliability red flags |
|---|---|---|---|---|---|---|---|---|---|---|
| **Hyperliquid** | REST + WS, on-chain orderbook; rate-limited by trading volume (10k buffer, then 1 req / 1 USDC traded) | Sub-second; WS lowest | 0.045% taker / 0.015% maker (perp), tiered | No KYC, wallet-only | **Blocked: US, Ontario; ToS covers VPN bypass** | BTC/ETH/alts perps + spot | Up to 50x | L2 via WS, free; on-chain transparent | Testnet (free) | JELLY incident Mar-25, POPCAT Nov-25, multiple HLP exploits 2025-26 |
| **Binance Global** | REST + WS + FIX; 300k req/5min (post Apr-26); excellent docs/SDKs | 50-200ms | Spot 0.1%/0.1% VIP0 to 0.01% maker high tiers; perps 0.02m/0.05t | KYC required | Banned: US, UK, NL, Ontario; restricted in many | Spot, perps, options, futures | Up to 125x perps | Excellent; full L2, free historical | Testnet (futures + spot) | Oct-25 USDe oracle exploit froze risk controls during $19B liquidation; Aug-25 UM outage; 2026 credential breach |
| **Binance.US** | REST + WS, no derivatives | 100-300ms | Spot 0.1%/0.1% to ~0.02% | Strict KYC | Banned in HI/NY/TX/VT; no leverage | Spot crypto only | None | OK; thinner books than .com | Limited | Liquidity much thinner than .com; product gaps |
| **Bybit** | REST + WS; 600 req / 5s/IP, 400 req/s with SDK; clean v5 API | 50-150ms | Perps 0.055t/0.02m VIP0 → 0.03t/0m VIP | Mandatory L1/L2 KYC | **Banned: US, UK, France, mainland China, HK, Dubai** | Spot, perps, options, copy | Up to 100x | Strong L2 + WS | Testnet (full) | History of withdrawal pauses; mostly stable in 2025-26 |
| **OKX** | REST + WS + FIX; 1000 orders / 2s per sub-account; tiered via VIP | 50-200ms | Spot 0.08m/0.10t; perps 0.02m/0.05t | KYC required | **MiCA-licensed EU (Malta)**; re-entered US Apr-25 (spot only); restricted CN | Spot, perps, options | Up to 100x | Excellent; sub-accounts for rate-limit scaling | Demo trading mode | DOJ settlement 2024 still notable; new US entity unproven |
| **Coinbase Advanced** | REST + WS; private 30 req/s, public 10 req/s | 100-300ms (US-East); 7-hour AWS outage May 2026 | Maker 0.00-0.40% / Taker 0.05-0.60%, volume tiered; $50k-$100k mo tier ~0.25m/0.40t | Strict KYC | **US-onshore, EU, UK, most LATAM**; restricted few | Spot + US futures (CFTC reg) via Coinbase Derivatives; perps only via Intl Exch (non-US) | None retail US spot | Strong | Sandbox available | May-26 7-hr AWS outage; multiple historical outages during volatility |
| **Kraken** | REST + WS + **FIX (real institutional)**; 15 req/s private, decay-based per-pair trading limits | 100-300ms | Spot 0.16m-0.00 / 0.26t-0.10; futures 0.02m-0 / 0.05t-0.02 | Strict KYC | US (futures via Kraken Derivatives US/CME); EU/UK broad; non-US perps in 110+ countries | Spot, US-CME futures, non-US perps (incl tokenized stock perps Feb-26), options coming via Bitnomial | 10x US spot margin (eligible), up to 50x non-US | Very good; full FIX | Demo Futures | Generally one of the most reliable; May-26 order history blip |
| **dYdX v4** | REST + WS via Indexer; 200 short-term orders/block, 2 stateful/block | 1-2s block finality (Cosmos chain) | Variable; rebates 50% rewarded back via tokens; cancels free | **No KYC for perps (wallet)**; KYC for US spot | **Perps blocked US/Canada**; spot OK in US with KYC | Perps + limited spot | Up to 20x | OK on-chain, no centralized L2 feed | Testnet | Less battle-tested than Hyperliquid post-v4; lower liquidity in long tail |
| **Drift Protocol** | Anchor IDL + TS/Rust SDK; on-chain Solana | Sub-400ms execution (Solana speed) | ~0.10% perps base, JIT auction discounts | No KYC, wallet | Self-restricted similar to other DEXes (terms exclude US persons) | Perps (40+), spot, lending | Up to 20x (101x SOL/BTC/ETH) | Hybrid orderbook + AMM, on-chain | Devnet | Solana network outages historically; protocol risk |
| **GMX (v2)** | Subgraph + on-chain (Arbitrum/Avalanche/Botanix); no central API | Block-bounded (~250ms-1s) | Open/close fees + funding + borrowing; specifics vary by market | No KYC, wallet | Decentralized; ToS often restricts US but not technically enforced | Perps, swaps via GLP/GM pools | Up to 100x select | Limited L2 (AMM-pool model, not orderbook) | Testnet | V1 hack 2025 ($40M, V2 unaffected); oracle/manipulation surface |
| **Deribit (Coinbase-owned)** | REST + WS + FIX; credit-based rate limit, scales with activity | 50-100ms (top-tier crypto) | Options: min(per-underlying flat, 12.5% of premium); futures 0/0.05% maker/taker | Strict KYC (selfie, ID, proof of address, source-of-funds) | **Blocked: US, PR, USVI, Guam**; available globally elsewhere; VARA-licensed Dubai | Crypto options (BTC/ETH/SOL), futures, perps | Up to 50x | Best-in-class crypto options data | Testnet | Generally extremely reliable; THE venue for crypto options |

## Bucket B: Equities / Futures / FX Brokers

| Broker | API Quality | Latency | Fees @ $10k-$100k | Min cap / KYC | Jurisdictions | Assets | Leverage | Data | Sandbox | Reliability |
|---|---|---|---|---|---|---|---|---|---|---|
| **Alpaca** | REST + WS, modern; up to 10k API calls/min; well-documented Python SDK | 100-500ms (cloud, not co-lo) | $0 commissions equities + crypto; regulatory fees apply | $0 min; standard US KYC | US-onshore primary; Alpaca International for select non-US (Brazil/EU partnerships) | US equities, options, crypto | 2x intra (margin), 4x day | 7+ years historical; L2 only for crypto (no L2 stocks) | **Full paper trading API, real-time, identical endpoints** | Generally stable; PDT rule retired Jun-26 |
| **Interactive Brokers (IBKR)** | TWS API + Client Portal + **FIX for institutions**; v10.42 ML improvements late 2025 | **<50ms execution**; 250ms market data tick floor | Tiered: ~$0.0035/share or fixed $1 min; futures $0.85; options $0.65 | $0 retail (Lite); KYC strict, pro-grade | **Most global**: US, EU, UK, HK, SG, AU, Canada, LATAM (Chile, Mexico), Japan | Equities (150 markets / 34 countries), options, futures, FX, bonds, crypto via Paxos | 4:1 intra-day, portfolio margin up to ~6:1 | Strong but **market data subscriptions extra** (~$10-12/mo for stocks+options) | Paper account (free) | Occasional sequential-order delays; not co-located for HFT; otherwise robust |
| **Tradier** | Clean REST API; 120 req/min prod, 60 sandbox | 200-500ms | $0 + $0.35/contract options OR $10/mo Pro plan (free equity/options) | $0 min, US KYC | US-only | US equities, options, mutual funds | 4:1 day | Decent; OPRA included on Pro | **Sandbox at sandbox.tradier.com/v1 — free** | Stable but smaller |
| **Tradovate** | REST + WS; **5,000 req/hr rolling cap** (low); 429s + "P-ticket" penalties for abuse | 100-300ms (CQG-routed) | $0.39-$1.29/side micros/standards + exchange/clearing fees | $0 trading; futures KYC | US + many international | US futures + micros (CME, ICE, etc.) | Standard futures margin (intraday day-trade margins vary) | OK; CME-native | Demo account | Rate limit easily hit by algos; ban risk for reconnection storms |
| **TastyTrade** | REST + WS + DXFeed for data | 200-500ms | $0 stock, $1/contract opens-only for options (capped), futures via partnership | $0 min, US KYC | US-only | Equities, options, futures, **micros + crypto futures** | Standard | Excellent options chains via DXFeed | Yes (cert/sandbox) | ~60 RPM limit cited — very low for active algos |
| **TopstepX** | REST + WS; webhook from TradingView supported; API $29/mo ($14.50 disc.) | Variable | $1.29-1.49/side standard; $0.37/side micros (built into eval) | Eval fee $49-549; KYC for payout | US + 100+ countries (eval); payout via Plane intl | US futures | Per program | Decent | Eval IS the simulation | **HFT and VPS banned, automation OK on eval but BANNED in Live Funded**, scalp-game detection |
| **Apex Trader Funding** | Via Rithmic/Tradovate APIs (third-party front-ends) | 100-300ms via Rithmic | Built into eval; payout-after-pass | Eval $49-300; KYC for payout | US + global | US futures | Per program | Tradovate or Rithmic feed | Eval | Rules audited; bot use allowed but with strict "no exploit" rules; 4.0 rebuild Mar-26 |
| **Oanda** | v20 REST + streaming WS; ~7,200 req/min, 120/s, 20 streams, 2 conn/s | 50-200ms (London/NY) | Spread-only (no commission on standard); tight EUR/USD | $0 min | US, UK, EU, AU, JP, SG, CA | FX (~70 pairs), CFDs (non-US), metals | 50:1 US FX max, 30:1 UK/EU | Strong tick history (decades) | **fxTrade Practice (free, unlimited)** | Excellent reliability; long-standing institution |
| **Robinhood** | **No official equity/options API**; private endpoints break frequently; crypto API exists | N/A unsupported | $0 commission | $0 min | US-only | Stocks, options, crypto | 2x | Limited | None for stocks | **Using unofficial APIs violates ToS, can get accounts terminated**; only crypto API safe |

---

## Recommendations by Jurisdiction

### US-Onshore (compliant, KYC, taxable)

**Default**: **Alpaca for equities/options/crypto-spot + Interactive Brokers when pro-grade is needed.**

Alpaca's free real-time paper trading on identical endpoints is the best agent-development sandbox in the industry. IBKR is the upgrade when futures, FX, global equities, or sub-50ms execution matter. The PDT $25k rule **disappears June 4, 2026** under new risk-based margin, removing a major obstacle. For US crypto, **Coinbase Advanced Trade** (regulated, good API) or **Kraken** (better fee tiers, futures via Kraken Derivatives US, deeper API including FIX). Avoid Robinhood for anything programmatic. For US futures-only with limited capital, **prop firms (Apex, Topstep)** let us trade size on someone else's account, but TopstepX bans HFT/VPS and prohibits automation in Live Funded accounts; Apex via Rithmic is the more algo-friendly path.

### US-Offshore-Friendly (US person willing to use non-US entities — significant regulatory risk)

**Honest warning**: A US person trading on Bybit / Binance.com / Hyperliquid / Deribit is violating those venues' ToS and potentially US derivatives law (CEA, Title 7). OFAC/CFTC enforcement against US persons on Hyperliquid, Binance, and Bybit is documented; KYC bypass is fraud.

If asking "what do US traders actually use" — **Hyperliquid** dominates the gray market due to no-KYC wallet onboarding and best-in-class on-chain perps, but March-25 JELLY and Nov-25 POPCAT incidents prove the protocol is still maturing. **dYdX v4** and **Drift** are the on-chain alternatives.

**Recommend: don't do this for a production system.** Use Coinbase Intl Exchange only with a legitimately non-US entity. The legal/seizure risk on a real account size dwarfs API quality considerations.

### EU (MiCA-compliant)

**Default**: **Interactive Brokers Ireland for equities/futures/FX + OKX EU (Malta MiCA license) or Kraken for crypto.**

OKX's full MiCA passport across all 30 EEA states (issued 2025) plus 2026 PSD2 payments license makes it the cleanest crypto venue for EU residents wanting perps. For derivatives, **Deribit (VARA Dubai-regulated, widely accepted by EU residents)** remains the gold standard for crypto options. ESMA's leverage caps (30:1 majors, 2:1 crypto CFDs) shape what's available retail. **Oanda** is the FX choice; regulated by multiple EU NCAs. Avoid Binance for new EU users post-MiCA — coverage is uneven and being unwound in some states.

### Jurisdiction-Agnostic Crypto (no equities)

**Default**: **Hyperliquid for perps + Deribit for options.**

Hyperliquid has the deepest non-CEX perpetuals liquidity, no KYC, fast WS, programmable on-chain order placement. Deribit (now Coinbase-owned) is THE crypto options venue with ~85%+ market share, proper FIX support, and rock-solid uptime. **Bybit** is the best-mixed CEX (perps + options + spot + good API), but KYC + IP enforcement excludes many jurisdictions. **OKX** is the strongest fully-regulated CEX (US + EU + Asia license stack). For pure DEX exposure with low capital, **Drift Protocol** on Solana offers sub-400ms execution.

---

## Single-Best Defaults

**(a) AI agent learning project, small capital ($500-$5k)**:
**Alpaca Trading API.** Free, $0 minimum, identical paper-trading endpoints, 10k API calls/min, 7+ years of historical data, supports stocks + options + crypto in one account, modern WebSocket, excellent Python SDK. Paper environment is real-time with real market data — develop agents with no capital risk and flip a flag to go live. Only weakness for learning (no L2 for stocks) is irrelevant.

**(b) Serious profit-seeking with $25k+**:
**Interactive Brokers (IBKR).** Pro-grade execution under 50ms, FIX for institutions, 150 order types, 150 markets in 34 countries, portfolio margin available, free WS market data for stocks/crypto/FX, mature TWS/Client Portal/IBKR-API ecosystems. Market data subscriptions are nuisance-priced (~$10-15/mo) but trivial at this capital level. With June 2026 PDT abolition, day trading constraints drop away. Equities, options, futures, FX, crypto from one consolidated risk view — critical for AI agents spanning asset classes.

**(c) Crypto-perpetuals high-frequency**:
**Hyperliquid (DEX path) or Bybit (CEX path).** Hyperliquid offers sub-second on-chain execution, transparent orderbook, no KYC, and rate limits that scale with trading volume (so HF strategies get more capacity). It has emerged as the dominant perpetuals venue. **Caveat: not for US persons; HLP-vault exploits prove it's still maturing.** For battle-tested CEX with mature derivatives, **Bybit** offers REST + WS + 400 req/s via SDK, perps 0.02m/0.055t (best-in-class without VIP), full testnet, mandatory KYC but reasonable. **Deribit** mandatory if strategy touches options.

---

## Honest Regulatory-Risk Notes

1. **US person + offshore crypto derivatives = real legal risk.** CFTC and DOJ pursue individuals (not just exchanges). KYC bypass via VPN is asymmetric: upside capped at trading profit, downside includes seizure plus personal liability.
2. **Hyperliquid HLP exploits (Mar-25, Nov-25, FARTCOIN/XPL Apr-26)** show "code is law" perp DEXes can have orderbook integrity issues. Don't run strategies that depend on opponent rationality.
3. **Coinbase 7-hour AWS outage (May 8, 2026)** and **Binance Oct-25 oracle-exploit liquidation cascade** show even tier-1 venues fail during the moments your AI agent most needs to act. Always code for "exchange unreachable for hours."
4. **Tradovate's "P-ticket" penalties** mean a misconfigured agent can permanently degrade API access. Test rate-limit handling rigorously in their sandbox before flipping to live.
5. **Prop firms (Topstep especially)** explicitly ban HFT and prohibit automation in Live Funded accounts. Read the rules literally — "I have a slow agent" doesn't matter if you trigger a heuristic flag.
6. **Robinhood unofficial APIs** can revoke your account at any time with funds frozen pending review. Not viable for production.

## Sources

- [Hyperliquid Rate Limits](https://hyperliquid.gitbook.io/hyperliquid-docs/for-developers/api/rate-limits-and-user-limits)
- [Hyperliquid Latency Optimization](https://hyperliquid.gitbook.io/hyperliquid-docs/for-developers/api/optimizing-latency)
- [Hyperliquid Supported and Restricted Countries 2026 — Datawallet](https://www.datawallet.com/crypto/hyperliquid-supported-and-restricted-countries)
- [Hyperliquid March 2025 Hack — Halborn](https://www.halborn.com/blog/post/explained-the-hyperliquid-hack-march-2025)
- [Hyperliquid POPCAT Attack 2025 — CCN](https://www.ccn.com/news/crypto/hyperliquid-attack-popcat-again-5million/)
- [Binance Open Platform: Rate Limits](https://developers.binance.com/docs/binance-spot-api-docs/rest-api/limits)
- [Binance October 2025 Crypto Crash — Lexology](https://www.lexology.com/library/detail.aspx?g=240430ac-e96d-4edb-940f-1aec9ec294a4)
- [Binance.US Supported States](https://support.binance.us/en/articles/9842798-list-of-supported-and-unsupported-states-and-regions)
- [Bybit Rate Limit Rules](https://bybit-exchange.github.io/docs/v5/rate-limit)
- [Bybit Trading Fee Structure](https://www.bybit.com/en/help-center/article/Trading-Fee-Structure)
- [Bybit Restricted Countries 2026 — Datawallet](https://www.datawallet.com/crypto/bybit-restricted-countries)
- [OKX API Guide](https://www.okx.com/docs-v5/en/)
- [OKX Review 2026 — Datawallet](https://www.datawallet.com/crypto/okx-review)
- [Coinbase Advanced Trade Fees](https://help.coinbase.com/en/coinbase/trading-and-funding/advanced-trade/advanced-trade-fees)
- [Coinbase Advanced Trade API Rate Limits](https://docs.cloud.coinbase.com/advanced-trade/docs/rest-api-rate-limits)
- [Coinbase AWS Outage May 2026 — CoinDesk](https://www.coindesk.com/business/2026/05/08/coinbase-disruption-tied-to-aws-outage-draws-criticism-amid-staff-layoffs-and-q1-losses)
- [Coinbase International Exchange Perpetuals](https://docs.cdp.coinbase.com/coinbase-app/advanced-trade-apis/guides/perpetual)
- [Kraken API Rate Limits](https://support.kraken.com/articles/206548367-what-are-the-api-rate-limits-)
- [Kraken Spot REST Rate Limits](https://docs.kraken.com/api/docs/guides/spot-rest-ratelimits/)
- [Kraken Tokenized Equity Perpetuals 2026](https://blog.kraken.com/product/xstocks/tokenized-equity-perpetual-futures)
- [dYdX v4 Rate Limits](https://docs.dydx.xyz/concepts/trading/limits/rate-limits)
- [dYdX v4 Software Terms of Use](https://dydx.exchange/v4-terms)
- [Drift Protocol Documentation](https://docs.drift.trade/)
- [GMX v2 Documentation](https://docs.gmx.io/docs/intro/)
- [Deribit Rate Limits](https://support.deribit.com/hc/en-us/articles/25944617523357-Rate-Limits)
- [Deribit Restricted Jurisdictions](https://support.deribit.com/hc/en-us/articles/25944487427741-Restricted-Jurisdictions)
- [Alpaca Algorithmic Trading](https://alpaca.markets/algotrading)
- [Alpaca Paper Trading](https://docs.alpaca.markets/us/docs/paper-trading)
- [Alpaca Market Data API](https://docs.alpaca.markets/us/docs/about-market-data-api)
- [IBKR Trading API Solutions](https://www.interactivebrokers.com/en/trading/ib-api.php)
- [IBKR Market Data Pricing](https://www.interactivebrokers.com/en/pricing/market-data-pricing.php)
- [IBKR Algorithmic Trading 2026 Guide](https://advancedautotrades.com/automated-trading-with-interactive-brokers-ibkr-complete-guide/)
- [PDT Rule Abolition June 2026 — NerdWallet](https://www.nerdwallet.com/investing/news/pattern-day-trading-rule-change)
- [Tradier Brokerage API](https://docs.tradier.com/docs/getting-started)
- [Tradier Rate Limiting](https://docs.tradier.com/docs/rate-limiting)
- [Tradier Pricing](https://tradier.com/individuals/pricing)
- [Tradovate API Rate Limits — Crosstrade](https://crosstrade.io/blog/understanding-tradovate-api-rate-limits)
- [Tradovate Commission Rates](https://support.tradovate.com/s/article/Tradovate-Understanding-All-In-Rates-and-Trading-Fees?language=en_US)
- [TastyTrade API Overview](https://developer.tastytrade.com/api-overview/)
- [TopstepX API Rules 2026 — Lune Trading](https://lunefi.com/blog/topstepx-auto-trader-2026-best-bots-api-setup-rules-success-stories)
- [Apex Trader Funding Automation Rules](https://www.quantvps.com/blog/apex-trader-funding-automated-trading-bots)
- [Apex 4.0 Updates 2026](https://proptradingvibes.com/prop-firms/apex-trader-funding)
- [Oanda v20 API Review 2026](https://forex-trading-daily.contentwave.net/article/oanda-v20-api-reviewed-practical-verdict-for-fx-algo-traders)
- [Oanda Developer Documentation](https://developer.oanda.com/rest-live-v20/introduction/)
- [Robinhood Crypto API Limitations 2026 — Bitget](https://www.bitget.com/academy/robinhood-crypto-api)
- [Best Brokers Algo Trading US 2026 — BrokerChooser](https://brokerchooser.com/best-brokers/best-brokers-for-algo-trading-in-the-united-states)
