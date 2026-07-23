# Mouse model progression

Benchmark scripts and their rendered clips for the **mouse** pose-estimation models, in
version order. The mouse is tracked as a `multi_instance` (bottom-up) model with two
target instances — two mice per cage, kept identified across frames by the `simple`
tracker (IoU / Hungarian matching).

Each model version has a `.sh` benchmark script and the `.mp4` it produced, side by side,
so you can watch how tracking quality changed from one version to the next on the same
fixed footage. See the [benchmarking README](../README.md) for the technique and the
[naming convention](../README.md#file--render-naming-convention).

## Contents

| File | What it is |
|---|---|
| `v3_20251212_hunt_x5_c1_trial5_LIGHT.sh` | Benchmark script for mouse model `v3` on a fixed LIGHT clip |

> **Being populated.** One representative script is here; the remaining scripts and their
> rendered `.mp4` clips (across model versions and LIGHT/DARK conditions) are being added.
> The clips need a size decision before they land — see
> [video files in git](../README.md#video-files-in-git).
