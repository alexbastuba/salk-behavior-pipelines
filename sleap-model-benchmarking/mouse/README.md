# Mouse model progression

Benchmark scripts for the **mouse** pose-estimation models, in version order. Each script
runs one candidate model over a fixed clip and renders its predictions back onto the video,
so two model versions can be compared on identical footage. See the
[benchmarking README](../README.md) for the technique and the
[naming convention](../README.md#file--render-naming-convention).

Mice are tracked two per cage, so every script sets `--tracking.target_instance_count 2`
and has to keep both animals identified across frames. Identity — not keypoint placement
alone — is what these benchmarks are looking at.

## The progression

| Version | Model referenced | What the scripts exercise |
|---|---|---|
| `v1` | `v1_bottom_up_250916_165229.multi_instance`, and `v1_top_down_250916_162948.centroid` + `v1_top_down_250916_183920.centered_instance` (`n=767`) | Both architectures, and both trackers, on the same clips |
| `v1_building_v2` | `v1_bottom_up_250916_165229.multi_instance` | v1 run across a LIGHT and a DARK segment to produce predictions for labeling toward v2 |
| `v3` | `v3_bottom_up_251217_164122.multi_instance` | One model benchmarked on both a LIGHT and a DARK clip |
| `v3.1` | `v3.1_dark_only_bottom_up_260218_194359.multi_instance` and `v3.1_hybrid_bottom_up_260218_193335.multi_instance` | Two training-set variants of the same version, side by side |
| `v3.2` | `v3.2_dark_only_bottom_up_260220_174247.multi_instance` | The dark-only line, across four DARK clips |

### Architecture and tracker comparison at v1

v1 is the only version benchmarked across both model architectures and both trackers:

- **Bottom-up** (`multi_instance`, a single model) against **top-down** (`centroid` +
  `centered_instance`, a two-model pipeline), on the same clip and frame range.
- `--tracking.tracker flow` against `--tracking.tracker simple`, each with
  `--tracking.pre_cull_to_target 1`, `--tracking.pre_cull_iou_threshold 0.8`,
  `--tracking.track_window 5` and `--tracking.post_connect_single_breaks 1`.

Every version from `v3` onward uses bottom-up with the `simple` tracker, so the v1 scripts
are where that choice is visible as a comparison rather than an assumption.

### Training-set variants at v3.1

`v3.1` is benchmarked as two models trained on different data — one on dark footage only,
one on a combined **hybrid** set — run over the same clips so the two can be compared
directly. At `v3.2` only the dark-only line continues.

### LIGHT and DARK

The experiment spans both lit and dark trials, and the `_LIGHT` / `_DARK` suffix records
which a clip came from. The `v3` scripts cover both conditions, the `v1_building_v2` pair
covers one segment of each, and `v3.1` and `v3.2` are benchmarked on DARK clips.

## Naming

Two conventions appear, reflecting when the scripts were written.

**v1-era**, which additionally encodes the architecture and tracker under test:

```
v1_bottom_up_flow_20250724_hunt-c-1_trial13_1vs2_hunt-c-1-1_part_1
│  │         │    │        │        │       │    │           └─ segment of a split clip
│  │         │    │        │        │       │    └───────────── source-clip identifier
│  │         │    │        │        │       └────────────────── instance pairing
│  │         │    │        │        └────────────────────────── trial index
│  │         │    │        └─────────────────────────────────── experiment · cage
│  │         │    └──────────────────────────────────────────── date (YYYYMMDD)
│  │         └───────────────────────────────────────────────── tracker:      flow | simple
│  └─────────────────────────────────────────────────────────── architecture: bottom_up | top_down
└────────────────────────────────────────────────────────────── model version
```

A `_blooper` suffix marks an outtake clip, kept for interest rather than for comparison.

**v3 onward** follows the repo-wide scheme, carrying the training-set variant in the model
field:

```
v3.2_dark_only_20251221_hunt-x-6-c-2_trial4_DARK
```

## Contents

| Files | What they are |
|---|---|
| `v1_bottom_up_{flow,simple}_*.sh` | v1 bottom-up, both trackers, across five trials |
| `v1_top_down_{flow,simple}_*.sh` | v1 top-down, both trackers, on one shared clip |
| `v1_building_v2_*.sh` | v1 inference over a LIGHT and a DARK segment, producing `.slp` for labeling |
| `v3_*.sh` | v3 on one DARK and one LIGHT clip |
| `v3.1_{dark_only,hybrid}_*.sh` | v3.1's two training-set variants |
| `v3.2_dark_only_*.sh` | v3.2 across four DARK clips |

The `.sh` scripts are the public artifact; the rendered clips they produce are held
internally.

## Environment

- SLEAP 1.2.9, run inside a `sleap` conda env
- Models named `v<N>_bottom_up_<YYMMDD_HHMMSS>.multi_instance`, referenced by their
  `training_config.json`
- Source clips and models on the `/nas/` NAS
