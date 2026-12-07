<!--
Draft only. Not posted. Rewrite it in your own words before posting:
AI_POLICY.md says issues that are "entirely AI-generated ... without human editing" can be closed.
Template: Feature request. Suggested title below.
-->

Title: [Feature Request] Show the active retrieval tier (dense / sparse / BM25) in `autorag status`

**Is your feature request related to a problem? Please describe.**

I could not tell from AutoRAG whether my searches use dense embeddings. On my laptop (RTX 4050, 6 GB VRAM) `src/minsync/hardware.ts` picks the `sparse+bm25` tier because the GPU is under 8 GB, so the dense model is off. I only found this by reading the source. `autorag status` and `autorag setup` do not show the tier or the reason.

Related: the code comment above `embeddingDiagnostics` in `src/agent/agent.ts` says "AutoRAG does not start the daemon itself", while `docs/indexing/embedding-backends.md` says the shared embedder starts one on demand. I may be misreading, but the two look out of step.

**Describe the solution you'd like**

A `retrieval` field in `autorag status`:

- `tier`: `full`, `sparse+bm25`, or `bm25-only`
- `dense`, `sparse`, `bm25`: on or off
- `auto`: whether the hardware probe or the config chose it, and `reason` when the probe did (the string `evaluateMinSyncHardwareTier` already builds)

Human output prints one line, for example:
`retrieval: sparse+bm25 (dense=off sparse=on bm25=on; auto: No >= 8 GB CUDA GPU; running SPLADE + BM25 without local dense model)`

It only reports what the agent already resolved. No change to the embedding backend, the tier rules, or dependencies. I have this on a branch (field on `AutoRAGRefreshStatus`, one render line, tests, a paragraph in `docs/reference/cli.md`).

**Describe alternatives you've considered**

- An info diagnostic instead of a field. Several tests assert an empty diagnostics list, so a field seemed less disruptive.
- Changing the default so dense is on for smaller GPUs. That is an embedding backend change (Ask first in AGENTS.md), so I left it out. Numbers from my 6 GB GPU are in my other issue about the embedding device.

**Additional context**

Questions before I open a PR:
1. Is a new field on the status JSON acceptable, and is `retrieval` a good name?
2. Should `autorag setup` and the TUI footer show it too?
3. Is that comment (and the `embedding-unavailable` message) stale, and would you like it fixed in the same PR?

Tests were run on Windows only for the touched files.

I used Claude Code to read the code and write the first version; I reviewed the change myself.
