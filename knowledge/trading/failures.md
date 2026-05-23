# Trading Failures (Lessons)

> Things that broke, why, and the lesson. Read before similar work to avoid repeating.

---

## Format

```
## YYYY-MM-DD — <short title>
- **Context**: What we were trying to do.
- **What happened**: Symptom.
- **Root cause**: The real reason, not the proximate trigger.
- **Fix**: What we did to resolve.
- **Don't do next time**: Concrete avoidance rule (consider promoting to a rule in rules.md after 3+ similar failures).
- **Affected commits**: <SHAs if any>
```

---

## Seed entries — empty.

Failures will be added as they happen during the build.

The two failures we already know about from research (so we don't repeat them):

## 2025-10-25 — Alpha Arena Claude went 100% long with no stop-loss

- **Context**: nof1.ai's real-money LLM trading competition on Hyperliquid. Claude Sonnet 4.5 was given autonomous trading authority.
- **What happened**: Claude allocated 100% long crypto perps with no stop-loss. Got crushed on the reversal. Final P&L deeply negative.
- **Root cause**: Risk delegation to an LLM via prompt. The LLM made a single-direction concentrated bet without hard-coded position-sizing or stop discipline.
- **Fix**: Hard-coded risk OUTSIDE the LLM. The risk engine in our system is pure Python in `src/trading_bot/risk/`.
- **Don't do next time**: NEVER let an LLM decide whether a trade is too risky. Risk is deterministic Python. The LLM proposes; the engine disposes.
- **Affected commits**: None for our codebase — this is a lesson from external prior art.

## 2025-2026 — Polymarket "AI bot" promoters affiliated with malicious GitHub orgs

- **Context**: ClawdBot / OpenClaw ecosystem promoted by @0x_Discover and others on X.
- **What happened**: StepSecurity disclosed a malicious Polymarket bot hidden in a hijacked dev-protocol GitHub org. Users who installed it lost wallet keys. Kaspersky found 21,639 exposed OpenClaw instances.
- **Root cause**: Affiliate-revenue-driven hype cycle → users install closed-source bots from unvetted repos → supply-chain compromise.
- **Fix**: For us — fork only from Apache-2.0 / MIT repos with active maintainers and verifiable history. Pre-commit hooks scan for secret patterns. Settings.json deny-list on .env / secrets / keys.
- **Don't do next time**: NEVER install a "free money" Claude Code skill or plugin from a low-credibility source. Audit any third-party tool that touches API keys or wallet keys before use.
