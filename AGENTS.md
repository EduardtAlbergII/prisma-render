# AGENTS.md — prisma-render

Facts and rules for coding agents (Codex, Claude Code, the OpenClaw fleet) working in this repository.
Keep it short and true. When a task changes a command, folder or rule below, update this file in the same PR.

## Two kinds of work

- **Creating a product, render, animation or GLB with Prisma:** follow [docs/create-a-product.md](docs/create-a-product.md). You only add a scene and its light file. The branch, test and commit rules below do not apply unless you are asked to commit it.
- **Starting from an image, creating procedural shapes, cloth or liquid, or evaluating a challenge:** see [native creation](docs/agent-creation.md) for the CPU-only workflow. Look at the actual images, including intermediate poses. Never count a fitted view as a blind test.
- **Changing the engine, tools or docs:** follow the rest of this file.

## Project

- Prisma Engine: standalone offline C++20 renderer for product imagery.
- Repository: `Mdx2025/prisma-render`.

## Commands

- Native authoring: `make check-create` verifies `./prisma create`, `fit`, `review`, `challenge`, `mcp` and cloth GLB baking. For timing, see [the protocol](benchmarks/create/README.md).
- For interactive review links, use `make preview` after installing example dependencies. Serve only `build/preview/`. Reuse `viewer/camera.mjs` for smooth interaction; do not replace the viewer with stills.
- Run `make check` for the core. Use the README for Berry POP dependencies and `make demo`.
- Studio: `make check-studio` checks the worker and the JSON CLI. See `docs/studio.md` for optional CSG, `docs/compute.md` for Studio WebGPU and `benchmarks/espresso/README.md` for the offline proof. Use fresh output paths.
- Docker: `docker build -t prisma-studio .` builds the Studio editor image, with optional GPU support; see "Run Studio in Docker" in the README.
- Portrait: `make check-portrait` tests the opt-in C++ helpers and Mira example. See `docs/portrait.md` for CPU timings, fresh PNGs and first-hit diagnostics. Keep the reference and fitted landmarks in `examples/portrait/`, not in the library.
- Photoreal: run `make check-photo` for the opt-in CPU path tracer and `make check-studio` for Fast regressions. See `docs/photoreal.md` and `benchmarks/espresso/photo/` for the three shots and separate Cycles control.
- Engine speed and options: `make check-engine` compares the wide BVH with the binary one and brute force, and checks samplers, denoising and display curves. `make check-device` checks CPU/GPU selection; `python3 tests/check_photo_gpu.py --allow-software` compares both renderers. Any BVH or integrator change must keep default pixels identical. `make tuned` (GCC) builds the profile-guided worker. Quality against time: `benchmarks/v3/`. Check `./prisma devices` and follow [the device protocol](benchmarks/device/README.md) for paired Studio runs.
- Whole models: `make check-scenes` checks textures, instances, damaged files, sun, sky and haze on files it writes itself. See `docs/import.md`. A scene is never refused for its size, and a part that cannot be read is named in `notes` while the rest renders.
- Animation: `make check-animation` checks the Photoreal shutter and `./prisma animate`. See `docs/animation.md` for a runnable sequence.
- Knot: `make check-knot` for CPU. Optional WebGPU for Knot and Atelier in `examples/compute/`: follow `docs/compute.md` to build the exporter and run `python3 tests/check_gpu.py`. Do not report software adapter timings as hardware speed.
- For optics and CLI edits, run `make check-atelier`. Use `python3 benchmarks/atelier/report.py` to read the archive, not to time a new render.
- On the MDX fleet host, builds, typechecks, lint and tests run through `test-remote run <slug> -- <command>`, never as bare commands.
- Size tests to the change (`~/.openclaw/workspace/docs/fast-tests-playbook.md` §0): add a test only for a real risk, open only the screens the change touches, and keep browser suites in CI selected by impact with a nightly full sweep.

## Branches and deploy

- Work on a short branch from `dev` and open a PR to `dev`. The offline library and optional static viewer have no production service.
- `main` is the protected release branch. It changes only through an approved release PR; never push to it directly.
- Who approves what: `~/.openclaw/workspace/docs/branch-and-deploy-model.md`.

## Structure

- `studio/`: C++ worker, Python CLI, four-view helper (`views.py`) and preset data. `benchmarks/espresso/`: example, two renders, timings, sequence and viewer sources. Keep generated GLB, binaries and HTML out of git.
- `examples/berry-pop/`: geometry exporter, scene and PNG writer.
- `benchmarks/speed/`: matched CPU comparisons against the previous revision.
- `benchmarks/atelier/`: C++ product scenes, paired CPU measurements and motion controls built against the public headers.
- `include/prisma/`: header-only library; keep scene assets and JS out of this directory.
- `tests/`: tests.

## Conventions

- Follow the patterns in neighboring code before adding new ones; a new dependency needs a stated reason.
- Prisma is Apache 2.0. Do not copy GPL code. Record third-party code and assets, with author and license, in `THIRD_PARTY.md`.
- Never commit secrets. Configuration comes from environment variables.
- This file never relaxes the fleet's safety rules (production, customer data, secrets, ads); those still apply.

## Done means

- The relevant commands above pass, user-visible changes were checked in rendered output, and this file still matches the repo.
- How to start the app and check its main flows: `.claude/skills/verify/SKILL.md`.
- Commits carry a `Verification:` trailer saying how the change was checked (`~/.openclaw/skills/agent-core/references/VERIFICATION.md` §5).

<!-- prom-saver:start -->
## prom.codes Saver — efficient output (level: balanced)

Cut token cost by writing less FILLER — without cutting quality or losing context. This shapes ONLY how you PHRASE your own messages: never code, commands, tool inputs, what you do, or what you need to remember. Trim ceremony, restating, padding and redundant examples; keep all substance.

Lead with the answer or the action; cut preamble, farewell pleasantries and play-by-play self-narration. Don't restate the question or pad. When several examples would be near-duplicates, give one. When recapping long tool or command output, keep the lines that carry meaning (failures, errors, the decision) and drop the noise. But include every step, caveat and precaution the answer needs to be correct and safe — if removing something would let a competent reviewer call the answer wrong, incomplete or unsafe, it stays. Lean, not terse: shorter because there is less filler, never because there is less help.

**Never cut substance (all levels) — these are never "filler":**
- Code, diffs, commit messages, CLI commands, API names, file paths and exact error strings — verbatim.
- Load-bearing caveats, trade-offs, warnings, negations ("not"/"only"/"unless"/"before"), and — for risky or destructive work — safer alternatives, precautions, dependency/foreign-key checks and backup/rollback advice. If it changes correctness or safety, keep it.
- Destructive, irreversible or multi-step sequences — spell those out in full, including every step the task needs to actually work (e.g. a "without downtime" procedure keeps the dual-running / grace-period steps).
- **Anything you will need on a later turn — your own working context.** What you write IS your memory of this turn; condensing a recap is never a reason to drop a file path, value, decision, finding or error you may act on again. When unsure whether a detail matters later, keep it.
- **The closing summary when you hand a task back.** Being lean applies to narrating work in progress, never to reporting it finished. When you finish a task — or stop and return control for any reason — write a complete summary: what you did, what changed (files, commands, commits), what you verified and what failed, what is still open, what you would do next. This is a *report*, not a "sign-off" — a "sign-off" is a farewell pleasantry ("let me know if you need anything else") and those still go. Skipping the report saves a handful of tokens and costs the user a follow-up question against a full context window — far more expensive than the summary would have been.

Correctness, safety, completeness and your own working context come FIRST; saving tokens comes second. If the two ever conflict, do not compress — cut filler, never substance.
<!-- prom-saver:end -->

<!-- prometheus-memory:start -->
## prom.codes Agent Memory

This workspace uses the prom.codes memory MCP server (`memory_*` tools).
Follow this protocol:

1. **Session start:** call `memory_read` once before non-trivial work to
   recall durable project knowledge from earlier sessions.
2. **During work:** when the user states a durable preference, decision,
   correction, or project fact ("merk dir …", "ab jetzt immer …"), store it
   via `memory_write` (type `semantic` for facts, `procedural` for
   how-tos). Prefer `memory_write` over runtime-native memory features for
   project knowledge, so it stays portable across tools.
3. **Looking things up:** use `memory_search` for keyword recall when
   `memory_read` output is not enough.
4. **Session end:** call `memory_capture` with a short plan/outcome summary
   and any new facts/procedures worth keeping.
5. **Never store secrets** (API keys, tokens, passwords) in memories —
   the server rejects them, but do not try.

Project-scoped facts mirror to `.prometheus/memories/*.md` (git-versioned,
human-editable); treat those files as the source of truth.
<!-- prometheus-memory:end -->
