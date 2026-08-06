# three-chamber-video-cropping

Crops three-chamber assay video to the apparatus region before pose estimation,
so the model's visual field contains the apparatus and nothing else. A tkinter
GUI sets the crop box per cohort against a real frame; `ffmpeg` applies it to
every video in that cohort.

This is a separate recording stream from the homecage-monitor work in the other
directories — different assay, different acquisition, no shared code.

| | |
|---|---|
| Environment | Linux compute node, `ffmpeg` on PATH |
| Dependencies | `opencv-python-headless`, `Pillow`, `tkinter` (needs a display) |
| Input | `.mp4` files named `C<cohort>_...` in one directory |
| Output | Same files, cropped, plus a `crop_params.json` sidecar |

## Why crop

The camera view extended past the apparatus, and surfaces outside it reflected
the animal. Cropping to the apparatus removes those surfaces from the frame the
pose model sees. The guarantee here is one of construction, not a measured
improvement: pixels outside the crop box are not in the image, so nothing in
them can be tracked. No before/after tracking comparison was run.

## The design decision

Crop **size** is chosen once, on the first cohort, and locked for every cohort
after it. Crop **position** is set per cohort.

That split follows how the rig is used. The apparatus is re-staged under the
camera between cohorts, so it lands in a slightly different place each time and
the position has to move. Within a cohort the rig is untouched across every day
and trial, so one position per cohort is sufficient — there is nothing to gain
from setting it per video, and a per-video pass over hundreds of files would cost
hours of operator time.

Locking the size is the part that matters downstream: it makes every video in
every cohort come out at identical dimensions, so the whole dataset is uniform
input regardless of which cohort a clip came from.

## How it works

1. **Index.** Files are grouped by cohort from a `^C(\d+)_` filename match.
   Non-matching files are reported and skipped rather than silently dropped.
2. **Set crop.** For each cohort, a frame from its first video opens in a tkinter
   canvas. The first cohort is drag-to-draw; later cohorts get a fixed-size
   rectangle that only moves, with a ghost preview under the cursor. Coordinates
   are converted from display space back to original video pixels.
3. **Persist.** Parameters are written to `crop_params.json` after each cohort.
   Re-running skips cohorts already configured, so the pass is resumable.
4. **Crop.** Each video is encoded to a temporary file in the same directory,
   then the source is replaced. Same-filesystem `Path.replace` is atomic, so an
   interrupted encode leaves the original intact rather than a truncated file.
   Before applying a cohort's parameters to a file, the cohort number is
   re-parsed from that filename and checked against the cohort being processed.
5. **Validate.** Reads back one random video per cohort and compares actual frame
   dimensions to the locked crop size.

## Two constraints worth naming

**Even dimensions.** `libx264` with `yuv420p` chroma subsampling cannot encode
odd width or height. An odd crop box comes back one pixel narrower than
requested, which is easy to miss and makes the validation step fail on every
file for a crop that is otherwise correct. The crop box is rounded down to even
at the point parameters are recorded, so the saved target matches what ffmpeg can
produce.

**Re-encode.** Cropping requires re-encoding; `-crf 18` is visually
near-lossless but not lossless. This runs on the working copy of the data;
originals are archived separately.

## Usage

```bash
pip install opencv-python-headless Pillow
```

Set `VIDEO_DIR` in section 2, then run the notebook top to bottom. The path in
the committed notebook is a placeholder standing in for an internal mount and
will not resolve as-is.

To start over with fresh crop parameters, run the reset cell at the bottom; it
deletes `crop_params.json`.
