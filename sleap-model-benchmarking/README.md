# SLEAP Model Benchmarking

A lightweight, qualitative benchmarking workflow used to evaluate iteratively-trained
SLEAP pose-estimation models for the Tye Lab predator–prey (mouse–cricket "hunting")
project. Each candidate model is run over a **fixed video segment** and its predictions
are **rendered back onto the video** as an annotated clip. A human reviewer — including
the PI — then watches the clip to judge how well the model generalizes across lighting
conditions and subjects.

The rendered clip *is* the benchmark. This workflow answers a practical question that a
single accuracy number does not: *does the new model actually track the animals cleanly,
on real footage, under the conditions the experiment runs in?*

## Where this fits

This is the **evaluation half of model development** — the counterpart to the
[`sleap-inference/`](../sleap-inference/) pipeline, which runs the *finished* model at
scale. The loop looks like:

```
label more frames ─▶ train candidate model (vN) ─▶ benchmark-render on fixed clips
      ▲                                                        │
      └──────────────  PI + reviewer inspect output  ◀─────────┘
                       (relabel failure cases, retrain vN+1)
```

Over the project this loop produced six SLEAP models: four mouse/cricket models spanning
**light and dark** conditions for predator–prey analysis, a facial-tracking model, and a
refined home-cage model (the multi-instance model the [`sleap-inference/`](../sleap-inference/)
pipeline runs in production). Curated labels from this effort were later contributed to
the Talmo Lab and folded into a generalized cross-species pose-estimation foundation
model (Murali et al., SfN 2025).

## The technique

Each benchmark is a single self-contained shell script (see [`mouse/`](./mouse/) and
[`cricket/`](./cricket/)). It does three things:

**1. Track a fixed segment with a candidate model**

```bash
conda run -n sleap sleap-track \
  <video>.avi \
  --frames 27456-29286 \
  -m .../models/v3_bottom_up_251217_164122.multi_instance/training_config.json \
  --tracking.tracker simple --tracking.target_instance_count 2 \
  --tracking.pre_cull_to_target 1 --tracking.pre_cull_iou_threshold 0.8 \
  --tracking.similarity iou --tracking.match hungarian --tracking.track_window 5 \
  --tracking.post_connect_single_breaks 1 \
  -o temp.predictions.slp --verbosity json --no-empty-frames
```

- A **fixed frame window** (`--frames 27456-29286`, ~1 min at 30 fps) is held constant so
  different model versions are compared on the *exact same footage*.
- The **model version** (`v3_…`) is the only thing that changes between benchmark runs.
- Tracking parameters mirror the production [`sleap-inference/`](../sleap-inference/)
  pipeline (simple tracker, two target instances, IoU/Hungarian matching), so the
  benchmark reflects how the model behaves in production, not in an idealized setting.

**2. Render predictions back onto the video**

```bash
conda run -n sleap sleap-render temp.predictions.slp \
  -o v3_20251212_hunt_x5_c1_trial5_LIGHT.mp4 \
  -f 30 --frames 27456-29286 --show_edges 1 \
  --palette "five+" --distinctly_color "instances" --marker_size 1
```

Produces an MP4 with the predicted skeleton drawn on each frame — edges shown, each
animal instance in a distinct color — ready to watch.

**3. Discard the intermediate**

```bash
rm temp.predictions.slp
```

The `.slp` predictions file is throwaway scaffolding; the **rendered `.mp4` is the
deliverable** that goes to review.

> **Rendering two models at once.** The above benchmarks one model on one subject. To get
> mouse *and* cricket skeletons in a single clip — they're tracked by separate models into
> separate `.slp` files — see [`skeleton-merge/`](./skeleton-merge/).

## File / render naming convention

Benchmark scripts and their output clips share one encoded name:

```
v3_20251212_hunt_x5_c1_trial5_LIGHT
│  │        │         │      │
│  │        │         │      └─ condition:  LIGHT | DARK  (lighting the clip was recorded under)
│  │        │         └──────── trial:      benchmark trial index
│  │        └────────────────── experiment: hunt · cohort x5 · cage 1
│  └─────────────────────────── date:       recording/session date (YYYYMMDD)
└────────────────────────────── model:      candidate model version (v1, v2, v3, …)
```

Holding `date`/`experiment`/`trial` fixed while varying `model` gives a directly
comparable before/after; varying `condition` (LIGHT vs DARK) probes generalization across
the lighting the experiment actually spans.

## What this demonstrates

- **Generalization testing across conditions** — the same model is benchmarked on both
  LIGHT and DARK clips to confirm it holds up in the lighting the experiment spans, not
  just the majority condition it saw most of during labeling.
- **Cross-subject validation** — mouse and cricket models are each benchmarked on their
  own subject, verifying the approach transfers across species with very different body
  plans.
- **Reviewer-in-the-loop iteration** — rendered clips surface failure modes (identity
  swaps, dropped keypoints in low light, cricket/mouse confusion) that then drive which
  frames get relabeled for the next model version.

## Repository contents

Benchmarks are organized by subject. Each subject folder holds the `.sh` benchmark scripts
and their rendered `.mp4` clips side by side, in model-version order — so a folder reads as
that model's progression.

| Path | Contents |
|---|---|
| [`mouse/`](./mouse/) | Mouse (`multi_instance`, two-animal) benchmark scripts + rendered clips, by model version |
| [`cricket/`](./cricket/) | Cricket (`single_instance`) benchmark scripts + rendered clips, by model version |
| [`skeleton-merge/`](./skeleton-merge/) | Tutorial + notebook for combining separate mouse and cricket `.slp` predictions into a **single** render, so both animals' skeletons appear in one clip |

> **Being populated.** This directory is an initial framework. One representative mouse
> script is included; the remaining mouse and cricket scripts and their rendered clips are
> being added. The clips need the size decision below before they land.

## Video files in git

Rendered clips are binary and live permanently in git history, and GitHub warns above
50 MB / rejects above 100 MB per file. When the `.mp4`s land, the approach will be chosen
by size:

- **Small clips** — commit directly.
- **Larger clips** — track via Git LFS (a `.gitattributes` rule for the subject folders'
  `*.mp4`).
- **Inline preview** — short **GIF** versions may be committed so the benchmarks render
  directly in the README on GitHub without a download.

## Environment

- SLEAP 1.2.9 (bottom-up / multi-instance models), run inside a `sleap` conda env
- Candidate models: `v<N>_bottom_up_<YYMMDD_HHMMSS>.multi_instance`, referenced by their
  `training_config.json`
- Source clips and models on the `/snlkt/` NAS
