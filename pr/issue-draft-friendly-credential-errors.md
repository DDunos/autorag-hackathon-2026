<!--
Draft only. Not posted. Rewrite it in your own words before posting:
AI_POLICY.md says issues that are "entirely AI-generated ... without human editing" can be closed.
Template: Feature request. Suggested title below.
-->

Title: [Feature Request] Name the configured key variable when the decision model has no credential

**Is your feature request related to a problem? Please describe.**

My config points the decision model at a custom endpoint with `apiKeyEnv: "DASHSCOPE_API_KEY"`. I had saved the key after opening the terminal, so the process did not see it, and `autorag search` failed with:

`decision-model-unavailable (missing-credential) ... No API key for provider: dashscope`

The remedy text then lists `OPENROUTER_API_KEY`, `OPENAI_API_KEY`, `TYPESAFE_API_KEY`, `AI_GATEWAY_API_KEY`. None of them is the variable my config reads. It took me a while to see that the fix was to set `DASHSCOPE_API_KEY` in that terminal.

**Describe the solution you'd like**

For `missing-credential` and `unauthorized` only, keep the current message and add:

- the cause in one line
- the variable name the config actually reads (`apiKeyEnv`, or the derived `<PROVIDER>_API_KEY`)
- the command that sets it, for bash/zsh and for PowerShell
- a note that a key saved after the terminal was opened is not visible in it

`--json` gets a `remedy` object (`env`, `commands.bash`, `commands.powershell`). Only variable names are printed, never a value. Other reasons are unchanged.

I have this on a branch (new `src/cli/credential-remedy.ts`, a few lines in `output.ts` and `commands/search.ts`, tests that check values such as `reason` and `remedy.env` rather than wording, one row in `docs/guide/troubleshooting.md`).

**Describe alternatives you've considered**

- Changing the `REMEDIES` text in `decision-model-check.ts`. That layer does not know the config, so it cannot name the variable.
- Docs only. The user still has to find the page.

**Additional context**

Questions before I open a PR:
1. Is multi-line error output acceptable for `autorag search`, or should it stay one line?
2. Should the TUI and the MCP server show the same remedy? My branch covers the CLI only.

Tests were run on Windows only for the touched files.

I used Claude Code to read the code and write the first version; I reviewed the change myself.
