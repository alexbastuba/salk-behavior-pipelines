# Cricket model progression

Benchmark scripts for the **cricket** pose-estimation models, in version order. Each script
runs one candidate model over a fixed clip and renders its predictions back onto the video,
so two model versions can be compared on identical footage. See the
[benchmarking README](../README.md) for the technique and the
[naming convention](../README.md#file--render-naming-convention).

There is one cricket per arena, so almost every model here is a `single_instance` model run
with `--tracking.tracker none`. With no second animal there is no identity to maintain
across frames, and what these benchmarks look at is whether the keypoints land on the animal
at all — the hard part when the cricket is small, fast, or against a low-contrast
background.

To see the cricket and mouse skeletons rendered together in one clip, see
[`../skeleton-merge/`](../skeleton-merge/).

## The progression

| Version | Model referenced | Benchmark clips |
|---|---|---|
| `baseline` | `cricket_model_use_this250709_182429.centroid` + `...184922.centered_instance` (`n=495`) | The pre-existing model, on one example clip |
| `v0` | `v0_250819_153801.single_instance` (`n=495`) | Two example clips |
| `v1` | `v1_250821_224828.single_instance` (`n=600`), and `v1_top_down_250822_151610.centroid` + `...154529.centered_instance` (`n=600`) | Both architectures, on the same two clips |
| `v2` | `v2_250903_173720.single_instance` (`n=700`) | Four dated clips across two cohorts |
| `v3` | `v3_250904_165406.single_instance` (`n=800`) | One dated clip |
| `v5` | `v5_light251210_004155.single_instance` | One LIGHT and two DARK clips |
| `v6` | `v6_dark260107_180740.single_instance` and `v6_hybrid260107_180342.single_instance` | Two training-set variants, each on the same three clips |
| `v7`–`v10` | `v7_dark260108_135316`, `v8_dark_260120_103507`, `v9_dark_260203_215700`, `v10_dark_260211_152118` | The dark line, each on the same two DARK clips |
| `v10.1` | `v10.1_260211_155627.single_instance` | Three DARK clips |

### Training-set growth

The early model names carry their labeled-frame count, so the first stretch of the
progression is legible straight from the filenames: `n=495` at baseline and `v0`, `n=600` at
`v1`, `n=700` at `v2`, `n=800` at `v3`. Later models drop the suffix.

### Architecture

`baseline` and `v1_top_down` are top-down models — a `centroid` model that locates the
animal, followed by a `centered_instance` model that places keypoints on the crop, passed to
`sleap-track` as two `-m` flags. Every other version is a single `single_instance` model.
`v1` is the version where the two approaches are benchmarked against each other on the same
clips.

### LIGHT and DARK, and the dark line

From `v5` onward the clips carry a `_LIGHT` or `_DARK` suffix recording the lighting
condition of the trial they came from. `v6` is benchmarked as two training-set variants —
one trained on dark footage only, one on a combined **hybrid** set — run over the same three
clips. From `v7` onward the scripts follow the dark line.

## Naming

Two conventions appear, reflecting when the scripts were written.

**Early**, against shared example clips rather than dated trials:

```
v1_top_down_example_4
│  │        └─ example clip index
│  └────────── architecture: single | top_down
└───────────── model version
```

**Later**, following the repo-wide scheme, with the training set carried in the model field:

```
v10.1_dark_20251218_hunt-x-6-c-1_trial2_DARK
│     │    │        │            │      └─ condition:  LIGHT | DARK
│     │    │        │            └──────── trial index
│     │    │        └───────────────────── experiment · cohort · cage
│     │    └────────────────────────────── date (YYYYMMDD)
│     └─────────────────────────────────── training set: dark | hybrid
└───────────────────────────────────────── model version
```

## Contents

| Files | What they are |
|---|---|
| `baseline_example_2.sh` | The pre-existing top-down model, as the comparison point |
| `v0_single_example_*.sh` | First `single_instance` model, on two clips |
| `v1_single_example_*.sh`, `v1_top_down_example_*.sh` | v1 as both architectures, same clips |
| `v2_*.sh`, `v3_*.sh` | Dated benchmark clips across two cohorts |
| `v5_*.sh` | First version benchmarked across LIGHT and DARK |
| `v6_{dark,hybrid}_*.sh` | v6's two training-set variants |
| `v7_dark_*.sh` … `v10_dark_*.sh` | The dark line, on a fixed clip pair |
| `v10.1_dark_*.sh` | v10.1 on three DARK clips |

The `.sh` scripts are the public artifact; the rendered clips they produce are held
internally.

## Environment

- SLEAP 1.2.9, run inside a `sleap` conda env
- Models named `v<N>_<YYMMDD_HHMMSS>.single_instance`, referenced by their
  `training_config.json`
- Source clips and models on the `/nas/` NAS
