# Knowledge Base — Trading Claude Bot

Self-improving knowledge base. Read before significant changes. Update after.

## The pattern: Facts → Hypotheses → Rules

- **Facts** (`trading/facts.md`): observed truths about how the system, market, or data behaves. Append-only log.
- **Hypotheses** (`trading/hypotheses.md`): patterns suspected but not yet confirmed 3+ times.
- **Rules** (`trading/rules.md`): confirmed patterns. Apply by default unless contradicted by new data.
- **Failures** (`trading/failures.md`): things that broke + lessons. Read before similar work.

When a **hypothesis is confirmed 3+ times** → promote to a rule.
When a **rule is contradicted by new data** → demote back to hypothesis with a note explaining why.

## Domain map

- `trading/` — trading-system-specific knowledge
  - `rules.md` — confirmed rules
  - `hypotheses.md` — to-confirm patterns
  - `facts.md` — observed facts log
  - `failures.md` — lessons from things that broke

Path-scoped (future, load only when editing matching code):
- `trading/risk-rules.md` — load when editing `src/trading_bot/risk/`
- `trading/strategy-rules.md` — load when editing `src/trading_bot/strategy/`
- `trading/agent-rules.md` — load when editing `src/trading_bot/agents/`

## Update protocol (do this after every meaningful task)

1. Did this task confirm an existing hypothesis? → increment its confirmation count (3+ promotes to rule)
2. Did this task contradict an existing rule? → demote to hypothesis, note why in `facts.md` and `failures.md`
3. Did this task reveal a new pattern? → add to `hypotheses.md` with description + test plan
4. Did something break in an instructive way? → add to `failures.md`
5. Did you observe a new fact about the market, system, or data? → append to `facts.md`

## Don't lie to the knowledge base

- Confirmations come from observed runs, NOT from reasoning.
- A backtest counts as ONE confirmation (overfit risk).
- A 14-day paper-trading run counts as ONE confirmation.
- A 30-day live run counts as ONE confirmation.
- Promotion to rule requires confirmations from at least TWO different contexts (e.g. backtest + paper, or paper + live).

## When to read

- `SessionStart` hook reads this file automatically.
- Before any change to `src/trading_bot/`, re-read `rules.md` and `failures.md`.
- Before designing a new strategy, read `hypotheses.md` to see if a relevant pattern is already being tested.
