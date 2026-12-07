<!--
Draft only. Not posted. Rewrite it in your own words before posting:
AI_POLICY.md says issues that are "entirely AI-generated ... without human editing" can be closed.
Template: Feature request. Suggested title below.
-->

Title: [Feature Request] Show the embedding device (cpu/cuda) in `autorag status` and warn when an NVIDIA GPU sits unused

**Is your feature request related to a problem? Please describe.**

On my Windows laptop (i7-13700H, RTX 4050 Laptop 6 GB), `autorag refresh` was slow and I could not tell why from AutoRAG itself. Only by calling the MinSync daemon's `/health` directly did I see `"device":"cpu"` and `"build":{"features":[]}`: the released MinSync binary has no CUDA build, so the GPU is never used.

There is also a mismatch: `src/minsync/hardware.ts` turns the dense model on ("full" tier) when `nvidia-smi` finds a GPU with 8 GB or more, but the released binary then runs that dense model on the CPU anyway. So the users with the biggest GPUs get the slowest path.

`autorag status` shows backend, provider, model and dimension, but not the device. Nothing tells the user that a GPU is present and idle, or what to do about it.

When I built MinSync myself with `cargo install minsync --locked --features cuda` (0.7.6 and again 0.7.10, no source changes), it picked `cuda:0` on its own (`/health` says `"device":"cuda:0"`, `"build":{"features":["cuda"]}`, dtype bf16). On the same 64 passages (~600 chars each), via `minsync serve`:

| build | dense (Qwen3-Embedding-0.6B) | sparse (KURE-Sparse-nano) | VRAM |
|---|---|---|---|
| release (cpu) | 28.4 s | 24.6 s | - |
| `--features cuda` | 1.51 s | 2.34 s | ~1.4 GB / ~0.9 GB |

Full `autorag refresh` on main (82c7a6b), cold index of this repo's `docs/` (68 files), `sparse+bm25` tier, MinSync 0.7.10 built with and without `--features cuda`, 3 runs each:

| build | device | runs | median |
|---|---|---|---|
| default | cpu | 739.5 / 616.0 / 601.0 s | 616.0 s |
| `--features cuda` | cuda:0 | 59.8 / 58.5 / 58.4 s | 58.5 s |

About 10.5x. One machine, one corpus, dense tier not measured.

**Describe the solution you'd like**

Small, AutoRAG-side only. No change to the embedding backend, the installer, or dependencies.

1. `autorag status` (and `--json`) shows the device and build features MinSync already reports in `/health`, e.g. `device: cpu (build features: none)`.
2. A diagnostic, e.g. `embedding-cpu-only`, when `nvidia-smi` finds a CUDA GPU (`src/minsync/hardware.ts` already probes this) but the engine runs on CPU. It says why and links to a docs page.
3. A docs page: how to use a GPU for indexing today (put a CUDA build of `minsync` on PATH, which `binary.ts` already prefers, or point `minSync.embedder` at a GPU TEI/OpenAI-compatible server), with the numbers above.

Tests would check the parsed values (`device`, `features`, diagnostic id), not wording.

**Describe alternatives you've considered**

- Installer opt-in that runs `cargo install minsync --features cuda` when a GPU and toolchain are present. Bigger, touches install behaviour; I'd only do it if you want it.
- Lowering `MINSYNC_DENSE_MIN_CUDA_VRAM_MIB` (8000). The dense model used ~1.4 GB on my 6 GB GPU, but I don't know the reasoning behind 8 GB, so I left it out.
- Prebuilt GPU binaries belong to MinSync (NomaDamas/MinSync#111), not here.

**Additional context**

Questions before I open a PR:
1. Does showing the device / adding a diagnostic count as an "embedding backend change" (Ask first) in AGENTS.md, or is a PR fine?
2. Preferred diagnostic id and docs location?
3. Any reason behind the 8 GB VRAM threshold for the dense tier?

I used Claude Code to read the code and run the benchmarks; I checked the numbers myself.
