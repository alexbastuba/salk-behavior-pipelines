# Cricket model progression

Benchmark scripts and their rendered clips for the **cricket** pose-estimation models, in
version order. The cricket is tracked as a `single_instance` model with tracking disabled
(`--tracking.tracker none`) — one cricket, no identity to maintain across frames.

Each model version has a `.sh` benchmark script and the `.mp4` it produced, side by side,
so you can watch how tracking quality changed from one version to the next on the same
fixed footage. See the [benchmarking README](../README.md) for the technique and the
[naming convention](../README.md#file--render-naming-convention).

To see the cricket and mouse skeletons rendered together in one clip, see
[`../skeleton-merge/`](../skeleton-merge/).

## Contents

> **Being populated.** The benchmark scripts and their rendered `.mp4` clips (across model
> versions and LIGHT/DARK conditions) are being added. The clips need a size decision
> before they land — see [video files in git](../README.md#video-files-in-git).
