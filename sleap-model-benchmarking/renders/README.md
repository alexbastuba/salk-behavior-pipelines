# Benchmark renders

Rendered annotated `.mp4` clips produced by the scripts in [`../scripts/`](../scripts/) —
each shows a candidate SLEAP model's predictions drawn over a fixed video segment. These
are the artifacts a reviewer watches to judge model quality. Released with PI approval.

_Clips are being added._ Expected to include mouse and cricket model outputs across LIGHT
and DARK conditions.

## Note on video files in git

Rendered clips are binary and live permanently in git history, and GitHub warns above
50 MB / rejects above 100 MB per file. When the `.mp4`s land, the approach will be chosen
by size:

- **Small clips** — commit directly.
- **Larger clips** — track via Git LFS (a `.gitattributes` rule for `renders/*.mp4`).
- **Inline preview** — short **GIF** versions may be committed so the benchmarks render
  directly in the README on GitHub without a download.
