# Vision (Q1)

> Locked from interview Q1 on 2026-05-22.
> This is the gravitational center of every later technical decision.
> When any future choice conflicts with this doc, this doc wins or this doc gets updated explicitly.

## Locked priorities (in order)

1. **Max absolute profit** — non-negotiable #1, but bounded by #2
2. **Capital preservation** — no catastrophic drawdowns; #2 binding constraint on #1
3. **Full autonomy** — runs unattended for weeks
4. **Auditable / explainable** — every trade has a documented "why"
5. **Public artifact** — nice-to-have, not driving any decision

## Time-boxed success

| Horizon | Definition |
|---|---|
| **Day 30** | Fully autonomous live trades, near-zero bugs, first small live profit |
| **Month 6** | Profitable. If not, iterate with real capital (budget-capped) — learning compounds |
| **Month 12** | Autonomous + beating benchmarks → eventual fund + open-source standard option |

## North star

**$100k / month recurring income.** This is the gravitational center.

### Capital ↔ return reality (honest math)

| Annualized return | Capital needed for $100k/mo |
|---|---|
| 15% (excellent diversified systematic) | ~$8M deployed |
| 30% (top quant funds, rare to sustain) | ~$4M |
| 50% (extraordinary, sustained by very few) | ~$2.4M |
| 100% (high leverage, typically blows up) | ~$1.2M |

Capital-preservation #2 → high-leverage path is off-limits. Path to $100k/mo is either:
- (a) large starting capital,
- (b) multi-year disciplined compounding from smaller capital,
- (c) a deliberate mix.

To be answered in Q2 — which mix is realistic.

## Design philosophy (updated 2026-05-22)

**Goal**: Outperform the best system this builder could realistically deploy alone.

**NOT** Renaissance / Citadel / Jane Street — those have decades of alpha, FPGA execution, microwave links, hundreds of PhDs. We won't beat them and won't pretend to.

**WHAT we beat**: most retail algo systems, most discretionary traders, the S&P 500, most mutual funds, the top of the open-source quant landscape, naive LLM-only "agent" systems.

### LLM economics — non-negotiable rule

> If we make $50 trading and spend $50 in LLM tokens, that's $0 net. Token cost is real cost.

LLMs are tools, not the goal. They earn their place only where alpha-per-call > cost-per-call.

**LLMs likely net-positive (cold loop):**
- Daily news / macro synthesis → signal generation (1-5 calls/day)
- Strategy code generation + improvement (offline, weekly cadence)
- Regime change detection from narrative
- Post-trade anomaly explanation
- Weekly portfolio rebalance committee debate

**LLMs likely net-negative (hot loop):**
- Every-tick decisions
- Pure microstructure / latency arbitrage
- Simple rule-based execution
- Mechanical risk checks

→ Architecture rule: **heavy LLM use in the cold loop, minimal-or-zero LLM in the hot loop**.

## Fork chosen: D — Hybrid (engineering-first, AI-augmented)

- Engineering-first system built on proven quant primitives (momentum, mean reversion, vol, funding, news-driven swing, statistical arb)
- Deterministic execution engine (NautilusTrader-class)
- LLM layer added ONLY where token cost is justified by expected alpha
- Multi-LLM ensemble for diverse perspectives (Claude + GPT + Gemini + Kimi + Grok + DeepSeek), but only at meaningful decision boundaries
- Hard-coded risk layer outside LLMs — Alpha Arena lesson (Oct-Nov 2025): raw LLMs without risk failed live with real capital
- Replayable, observable, auditable

## Audience dimension

- **Private build.** No Twitter performance. No public fame. No SaaS product (unless future pivot, separate decision).
- **Discover** = inspiration only. We are NOT copying his narrative, his market (Polymarket latency arb), or his promotional framing.
- We may open-source non-edge components later (orchestration scaffold, risk framework) but not strategies.

## Failure tolerance

If 6 months in still not profitable:
- Pull capital to minimum
- Keep iterating because learning compounds
- Budget-cap maintained
- Do not pivot away unless the *thesis* breaks, not just the *implementation*

## What this vision is NOT

- Not "let the LLMs trade because they're smart" — they aren't, alone (Alpha Arena proved it)
- Not multi-LLM agents debating every trade — token cost eats the profit
- Not Polymarket latency arbitrage (different business; LLM layer is decoration there)
- Not a Twitter-build / content account
- Not chasing fame, audience, or product-out
