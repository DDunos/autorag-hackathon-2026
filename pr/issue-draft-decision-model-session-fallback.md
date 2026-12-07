<!--
Draft only. Not posted. Rewrite it in your own words before posting:
AI_POLICY.md says issues that are "entirely AI-generated ... without human editing" can be closed.
Template: Feature request. Suggested title below.
-->

Title: [Feature Request] Use the session model for decisions and query decomposition when the default (OpenRouter) has no key

**Is your feature request related to a problem? Please describe.**

I signed in with one provider only (first Anthropic, later a configured Qwen endpoint) and `autorag search` refused to run with `decision-model-unavailable (missing-credential)`.

The reason: Jev falls back to the sLLM, but the default sLLM and the default decomposition model are both `openrouter/qwen/qwen3.7-flash`. Without `OPENROUTER_API_KEY` (or Dazzi) the fallback fails as well. So a user with one working model still has to learn about `jev.sllm.model` and `queryDecomposition.model` before the first search works.

**Describe the solution you'd like**

When the user has not configured `jev.sllm.model` or `queryDecomposition.model`, and the default model has no credential, use the session model (the one that answers) for both. If the user configured either one, nothing changes. If the default has a credential, nothing changes.

I have this on a branch: a small helper in `src/cli/config.ts` used by `resolveSllmDecisionModel` and `resolveQueryDecompositionModel`, tests in `test/cli/config.jev.test.ts` and `test/cli/config.query-decomposition.test.ts`, and two sentences in `docs/guide/models.md`.

**Describe alternatives you've considered**

- A picker in `/model` for the judge model. Useful, but bigger. Not in my branch.
- Only improving the error text (separate issue). It helps, but the first search still fails.

**Additional context**

Questions before I open a PR:
1. The session model is usually bigger and slower than the default flash model. Is the extra cost acceptable as a fallback, or should it be opt-in?
2. Should a warning diagnostic say that the session model is deciding, like `decision-model-fallback` does?
3. Would you want the `/model` picker for the judge model as a follow-up?

Tests were run on Windows only for the touched files.

I used Claude Code to read the code and write the first version; I reviewed the change myself.
