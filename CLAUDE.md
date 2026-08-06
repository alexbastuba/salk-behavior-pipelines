# CLAUDE.md

## What this repo is

A public reference documenting real research infrastructure built for the Salk Institute's
mouse behavioral neuroscience program — maintained as a portfolio of that work. It covers
the path from raw homecage-monitor recordings, through the iteratively-trained SLEAP pose
models that process them, to GPU-distributed inference output ready for behavioral analysis.

**Nothing here runs locally.** The code targets Salk compute nodes, a `sleap` conda env, and
the `/nas/` NAS — none of which exist on this machine. There is no build, no test suite,
and no dependency install. Don't propose one. Most changes are documentation and clarity
rather than new features.

## Working agreements

**1. Scripts and notebooks here come from real runs.** Their exact command text is verified
ground truth. Reproduce it verbatim. If something looks inconsistent, *flag it and ask* —
never quietly normalize it while writing docs.

> The real case: `sleap-track -o temp.predictions.mouse` looks like it contradicts the
> notebook reading `temp.predictions.mouse.slp`, so it was "fixed" to an explicit `.slp`.
> But `sleap-track` appends `.slp` itself — the edit would have produced a doubled extension
> and broken a working tutorial. Cosmetic consistency is worth nothing against a verified
> command.

When a discrepancy looks real, document *why* it's correct rather than editing it away —
see `sleap-model-benchmarking/skeleton-merge/README.md` (the note under step 2), which
explains the `-o` extension so the next reader doesn't re-make the same wrong fix.

> **Paths are genericized; command structure is not.** Because this repo is public, real
> infrastructure identifiers have been replaced with placeholders that preserve their shape —
> the NAS root is `/nas/...`, home directories are `researcher`, cluster hosts are
> `node01`/`node02`/`node03`, and the Windows share is `N:\`. The commands therefore will not
> run as-is without repointing those paths. This is redaction, not fabrication: flags,
> argument order, and command structure remain verified ground truth and are still governed by
> the rule above. Genericizing a path does not make a command wrong, only non-specific — so
> redaction is allowed where quiet "normalization" of command text is not.

A pre-commit hook enforces this rather than leaving it to review: it strips outputs from
staged notebooks and fails the commit when a staged filename or staged content carries an
internal identifier. The checks live in `.githooks/pre-commit`, and the one-line install
step is in the top-level `README.md`. If it fires, fix the content — don't bypass it.

**2. Benchmarking here is qualitative.** The rendered `.mp4` *is* the deliverable, and
evaluation is human review — including by the PI. **Never fabricate mAP, accuracy, or any
metric number** for these models. If a numeric claim seems wanted, say the evaluation is
visual and leave it at that.

**3. Frame the work honestly.** Don't overclaim provenance or results. The precedent is
`sleap-inference/multi-node-inference/README.md`, which states outright that those notebooks
are a *reconstruction* of a design that ran, not the original artifacts. Flag any wording
that overclaims and offer the accurate version instead.

**4. Commits land directly on `main`.** This is a solo repo — don't branch-and-PR unless
asked.

## Repository map

The three top-level directories follow the actual workflow: organize the video → develop and
validate the model → run it at scale.

| Path | What it is |
|---|---|
| `hcm-video-organization/` | `MoveSortVideos.py` — copies raw Bonsai MP4s off the Windows acquisition workstation onto the NAS, sorted by cage and date |
| `sleap-model-benchmarking/` | Qualitative evaluation of iteratively-trained SLEAP models — the model-development loop |
| `sleap-model-benchmarking/mouse/`, `cricket/` | Per-subject `.sh` benchmark scripts, in model-version order (the `.mp4` renders they produce are gitignored) |
| `sleap-model-benchmarking/skeleton-merge/` | `merge.ipynb` + tutorial — combines separate mouse and cricket `.slp` predictions into one render |
| `sleap-inference/archive/` | Single-node 4-GPU production pipeline that ran across cohorts |
| `sleap-inference/multi-node-inference/` | 10-GPU / 3-node scale-out variant (a reconstruction — see rule 3) |

The benchmarking layout is **subject-first and flat** by explicit choice: each subject folder
holds that subject's scripts in model-version order, so a folder reads as that model's
progression. Renders sit alongside them in the working tree but are gitignored, so only the
scripts are published. Don't re-split it into `scripts/` + `renders/`.

## Conventions

**Benchmark script / render naming.** One encoded name shared by a script and its output:

```
v3_20251212_hunt_x5_c1_trial5_LIGHT
│  │        │         │      └─ condition:  LIGHT | DARK
│  │        │         └──────── trial:      benchmark trial index
│  │        └────────────────── experiment: hunt · cohort x5 · cage 1
│  └─────────────────────────── date:       YYYYMMDD
└────────────────────────────── model:      candidate version (v1, v2, v3, …)
```

Holding date/experiment/trial fixed while varying `model` gives a directly comparable
before/after; varying `condition` probes generalization across the lighting the experiment
spans.

**Inference notebook naming.**
`Parallel_Processing_Inference.<variant>.<cohort>.[<node>_]gpu<N>_<workers>_worker.ipynb`

**README house style.** Each directory carries its own README, structured: what it is →
the problem it solves → the technique (with real command blocks) → naming convention → what
it demonstrates → contents table → environment. Markdown tables for anything enumerable,
relative links between directories, `>` blockquotes for caveats and in-progress notes.

**Media files.** Rendered `.mp4` clips, `.slp` predictions, and raw project notes are
gitignored and never committed. The `.sh` scripts are the public artifact; clips are held
internally. Don't propose LFS or inline GIFs.

## Environment (not reproducible locally)

- **SLEAP 1.2.9** / TensorFlow 2.6.3 / Python 3.7, run inside a `sleap` conda env
- Mouse models: `v<N>_bottom_up_<YYMMDD_HHMMSS>.multi_instance` (bottom-up, two target
  instances, `simple` tracker with IoU/Hungarian matching)
- Cricket models: `v<N>_<YYMMDD_HHMMSS>.single_instance` (tracking disabled — one animal,
  no identity to maintain)
- Both referenced by their `training_config.json`
- 4× NVIDIA GPUs on a shared Debian 12 node; the scale-out variant spans `node01` (2 GPUs),
  `node02` (4), and `node03` (4)
- Videos, models, and output on the `/nas/` NAS
- `hcm-video-organization/` is the exception: it runs on a Windows workstation against a
  `N:\` NAS share

None of this exists on the local machine, so SLEAP behavior **cannot be verified here** —
which is exactly why rule 1 matters.

## Working on this repo

- Prefer improving prose over adding code. The value of this repo is that real infrastructure
  is explained clearly.
- Keep the three-stage narrative intact — organize → benchmark → infer. New material should
  find its place in that arc.
- When new real scripts or notebooks arrive, add them **verbatim** and write the surrounding
  documentation around them, not the other way around.
