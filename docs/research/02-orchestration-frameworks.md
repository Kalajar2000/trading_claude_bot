# Multi-Agent LLM Orchestration Frameworks for a Real-Time Trading System

> Research date: 2026-05-22 (background subagent)
> Purpose: pick the decision-layer spine. Must support multi-LLM, deterministic replay (audit), tool-calling reliability, observability.
> **Headline**: LangGraph + Pydantic-AI is the recommended spine. claude-agent-sdk is the fallback if we commit Claude-primary. AutoGen, Swarm, CrewAI, Smol-Agents are out for the execution path.

## Comparison Table

| Framework | Stars / Adoption | Latency Overhead | Tool-Call Reliability | Multi-Model | State / Persistence | Observability | Patterns Supported | Prod for Finance | Risk | Determinism / Audit |
|---|---|---|---|---|---|---|---|---|---|---|
| **LangGraph** | ~24.6k, Klarna/Replit/Uber/LinkedIn/Elastic | ~10-14 ms/turn (highest of Python set) | Strong; tool-node abstraction; 62% complex-task success | Native (Claude/GPT/Gemini/OSS via LangChain wrappers) | Best-in-class: checkpointers (SQLite, Postgres, Redis), time-travel | Excellent via LangSmith (SOC 2) | Graph: debate, vote, hierarchy, deep-research | High; most battle-tested | Medium - LangChain churn history, but LangGraph API stabilized | Strong: replayable checkpoints, full audit |
| **AutoGen (MS)** | ~36k, **maintenance mode since Feb 2026** | Mid (5-7s incl. LLM) | Decent; conversation-driven, less explicit | OK via model_client adapters | Weak - in-memory by default | Telemetry retrofitted | Native: debate, group-chat, role-play | Avoid net-new; migrate to MS Agent Framework | **High - frozen** | Weak |
| **CrewAI** | ~30k+, fastest-growing for SMB workflows | Mid; +18% token overhead vs LangGraph | OK; role-based delegation | Native via LiteLLM | Weak; basic memory tier | Limited; community Langfuse | Role-based crews, hierarchical | Lower; OK for back-office, not hot path | Medium - vendor (CrewAI Inc.) | Weak |
| **OpenAI Agents SDK** | ~26k, v0.17 May 2026 | Low (thin wrapper) | Excellent; handoffs + hosted tools native | Yes via `LitellmModel` (100+ providers) | Sessions API; needs external DB for durable | Built-in tracing dashboard + OTEL | Handoffs, guardrails, hierarchy | High for OpenAI-centric stacks | Low-Medium - vendor tilt to OAI Responses API | Medium |
| **claude-agent-sdk** | Anthropic-official, Alpha→stable core; Netflix uses it | Low; same loop as Claude Code | **Best-in-class** for Claude (proven by Claude Code itself) | Claude-only natively; other models via custom MCP tools or sidecars | Hooks + checkpointing (file-level); subagents have isolated contexts | OTEL native, hook-based tracing | Subagents (parallel specialists), hierarchical lead/sub | High **if Claude is primary** | Low - Anthropic-backed | Medium-strong via hooks + OTEL |
| **Pydantic-AI** | ~16.5k, v1.85 Apr 2026 | Low (~few ms) | Strong; Pydantic-validated tool schemas; auto-retry on validation errors | Native (multi-provider) | Light; bring-your-own DB | OTEL + Logfire (first-party) | Single + simple multi-agent; weaker on debate | High for type-safe pipelines | Low - Pydantic team is stable | **Strong** - type-validated I/O = audit-friendly |
| **Haystack agents** | ~17k, RAG-leaning | ~5.9 ms | OK; pipeline-style | Multi-provider | Document stores good; agent state lighter | Decent tracing | RAG-heavy, weaker on debate | Lower for trading | Low | Medium |
| **DSPy 3.0** | ~22k+, Stanford NLP | **~3.5 ms (lowest)** | Strong via signatures | Multi-provider | Light | MLflow 3 integration | Programs > agents; debate via custom modules | High for compiled pipelines | Low | **Strongest** - compiled paths give 100% reproducibility vs 95% runtime |
| **Smol-Agents (HF)** | ~26k | Mid | Code-agent (writes Python) - powerful but riskier | Multi-provider via LiteLLM | Light | Langfuse/OTEL | Code-as-action; multi-agent | Lower; sandbox needed for trading | Low-Medium | Weak (LLM-generated code) |
| **Letta (MemGPT)** | ~16k | Mid - DB write per turn | Decent | Multi-provider | **Best-in-class memory**: DB-backed Core/Recall/Archival | Built-in | Memory-centric, not orchestration-centric | Niche - use as memory layer, not spine | Low | Medium (full state in DB) |
| **Custom (raw API)** | n/a | **Lowest** | You own it - perfectly tunable | Trivial - any provider you want | You own it | You own it | Anything you build | Highest IF you have the engineering | Zero lock-in, max maintenance burden | **Strongest** - full control |

## Architecture: claude-agent-sdk spine vs LangGraph spine

**claude-agent-sdk-as-spine** — Lead Claude agent uses subagents (each with isolated context) as specialists: `strategy_debater`, `risk_checker`, `market_data`, `executor`. Non-Claude models wrapped as **custom MCP tools** or HTTP sidecars — the lead calls them via `tool_use`. Hooks intercept every `pre_tool_use` / `post_tool_use` for audit, rate-limits, kill-switch. State lives in your Postgres; SDK provides session resumption + OTEL.

- **Pros**: lowest latency on the Claude hot path, native tool reliability, simple mental model.
- **Cons**: shared state between subagents is manual (pass-by-prompt), debate-pattern is DIY, non-Claude models are second-class.

**LangGraph-as-spine** — Each agent is a graph node; edges are deterministic transitions; shared `TypedDict` state. Checkpointer (Postgres) gives time-travel replay — the killer feature for trading post-mortems. Claude/GPT/Gemini are equal citizens behind `init_chat_model`. LangSmith traces every node.

- **Pros**: explicit graph = auditable, replay any decision, debate/vote are stock patterns.
- **Cons**: ~10ms framework overhead per turn, LangChain churn risk, more concepts to learn.

## Recommendation

**Primary: LangGraph spine + Pydantic-AI for typed tool I/O.** The trading use case demands deterministic replay, explicit state, and post-mortem audit — precisely LangGraph's design center. The only framework with checkpoint-based time-travel proven at finance-adjacent scale (Klarna). Use LangGraph for orchestration, Pydantic models on every tool boundary for schema-validated inputs/outputs (audit gold), and LiteLLM for multi-model. Wrap Claude calls with claude-agent-sdk in a single node if we want the Claude-Code-grade tool loop on the heavy reasoning step.

**Second-best fallback: claude-agent-sdk spine** if (a) Claude is the primary model anyway, (b) we want lower per-turn latency, and (c) we accept implementing shared state and the debate pattern ourselves. Pair with OTEL + hooks for audit. Add OpenAI/Gemini as MCP-tool sidecars.

**Avoid for the spine**: AutoGen (frozen), Swarm (deprecated), CrewAI (audit/observability too light for trading), Smol-Agents (code-as-action is unsafe in execution path).

**Use Letta only as a memory adapter**, not orchestration.

**DSPy is compelling** for the strategy-generation offline compiler step (100% replay), but not as the live orchestrator.

## Sources

- [LangGraph vs CrewAI vs AutoGen 2026 — DataCamp](https://www.datacamp.com/tutorial/crewai-vs-langgraph-vs-autogen)
- [Best Multi-Agent Frameworks 2026 — Gurusup](https://gurusup.com/blog/best-multi-agent-frameworks-2026)
- [LangGraph GitHub](https://github.com/langchain-ai/langgraph)
- [LangGraph Checkpointing & Time Travel](https://callsphere.ai/blog/langgraph-checkpointing-persistence-time-travel-agent-workflows)
- [Determinism-Faithfulness Harness for Financial Agents (arXiv)](https://arxiv.org/pdf/2601.15322)
- [AutoGen Maintenance Mode / MS Agent Framework Migration](https://learn.microsoft.com/en-us/agent-framework/migration-guide/from-autogen/)
- [OpenAI Agents SDK docs](https://openai.github.io/openai-agents-python/)
- [OpenAI Swarm deprecated](https://github.com/openai/swarm)
- [Claude Agent SDK overview](https://code.claude.com/docs/en/agent-sdk/overview)
- [Anthropic Agent SDK: what ships vs what you build — Augment](https://www.augmentcode.com/guides/anthropic-agent-sdk-what-ships-vs-what-you-build)
- [Claude Agent SDK hooks](https://platform.claude.com/docs/en/agent-sdk/hooks)
- [Pydantic-AI GitHub](https://github.com/pydantic/pydantic-ai)
- [smolagents docs](https://huggingface.co/docs/smolagents/index)
- [Letta GitHub](https://github.com/letta-ai/letta)
- [DSPy GitHub + Roadmap](https://github.com/stanfordnlp/dspy)
- [Compiled AI — deterministic LLM workflows (arXiv)](https://arxiv.org/html/2604.05150)
- [Latency benchmark 2026 — AutoAgents/LangGraph](https://dev.to/saivishwak/benchmarking-ai-agent-frameworks-in-2026-autoagents-rust-vs-langchain-langgraph-llamaindex-338f)
- [LiteLLM multi-provider gateway](https://github.com/BerriAI/litellm)
