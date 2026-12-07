<!--
Draft only. Not posted. Rewrite it in your own words before posting:
AI_POLICY.md says issues that are "entirely AI-generated ... without human editing" can be closed.
Template: Feature request. Suggested title below.
-->

Title: [Feature Request] Built-in Qwen provider for Alibaba Cloud Model Studio (DashScope) keys

**Is your feature request related to a problem? Please describe.**

I have a pay-as-you-go Alibaba Cloud Model Studio (DashScope) key. AutoRAG has no provider for it. The pi-ai catalog has `qwen-token-plan` (a different endpoint and key type) and `openrouter` `qwen/*`, but neither accepts a DashScope key.

It does work today, but only by hand: I had to write `provider`, `id`, `baseUrl`, `apiKeyEnv` three times (`model`, `jev.sllm.model`, `queryDecomposition.model`), and Qwen models do not show up in `/model` or `autorag models list`. I also lost time on the region: my key only works on `dashscope-intl.aliyuncs.com` (Singapore) and gets 401 on the China and US hosts.

**Describe the solution you'd like**

A `dashscope` provider registered the same way as the Upstage provider (bf494dc):

- id `dashscope`, key from `DASHSCOPE_API_KEY`, default base URL `https://dashscope-intl.aliyuncs.com/compatible-mode/v1`, override with `DASHSCOPE_BASE_URL` for other regions
- a few built-in chat models (qwen3.7-plus, qwen3.8-flash, qwen3.8-max, qwen3.7-max, qwen4-max) plus live `/models` discovery, so they appear in `/model` and `autorag models list --provider dashscope`
- a short section in `docs/guide/models.md`: how to get a key, the region table, what 401 and 403 mean

No new dependency. It uses the existing OpenAI-compatible path.

I have this working on a branch (one new file `src/providers/dashscope.ts`, registration next to each `registerUpstageProvider` call, tests, docs). With a real key: `autorag models list --provider dashscope` listed 30 models and `autorag health` passed with `dashscope/qwen3.7-plus`.

**Describe alternatives you've considered**

- Docs only: explain the manual `baseUrl` config. Cheaper, but the models still do not appear in `/model`.
- Waiting for pi-ai to add a DashScope provider upstream.

**Additional context**

Questions before I open a PR:
1. Is a new built-in provider welcome, or do you prefer this to live in pi-ai?
2. Is `dashscope` the right id, and is the Singapore endpoint an acceptable default?
3. Which models should be built in? The list changes often, so I kept it short and rely on discovery.

Not verified: a full `autorag search` on main with this provider (my local MinSync is older than main requires). Tests were run on Windows only for the touched files.

I used Claude Code to read the code and write the first version; I tested it with my own key.
