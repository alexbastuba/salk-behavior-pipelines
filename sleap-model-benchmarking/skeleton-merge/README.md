# Combined Mouse + Cricket Skeleton Render

A utility for rendering **two different SLEAP models' predictions into a single annotated
video**. Mouse pose and cricket pose are tracked by separate models producing separate
`.slp` files; `sleap-render` only draws one project at a time. [`merge.ipynb`](./merge.ipynb)
combines the two so one render pass shows both animals' skeletons overlaid on the same
footage.

Built for the predator–prey (mouse–cricket "hunting") project, to produce the single
example clip that shows predator and prey tracked together.

## The problem

The two animals can't be tracked in one pass — they need different models with different
tracking settings:

| | Mouse | Cricket |
|---|---|---|
| Model type | `multi_instance` (bottom-up) | `single_instance` |
| Tracker | `simple`, 2 target instances, IoU/Hungarian | `none` |
| Why | Two mice must be told apart and kept identified across frames | One cricket, no identity to maintain |

So you end up with two `.slp` files over the same video. Handing both to `sleap-render`
isn't an option — it renders one project. And you can't naively copy cricket instances
into the mouse project either: every instance references a skeleton, and the cricket
skeleton isn't registered in the mouse project, so the copied instances have nothing valid
to draw against.

## The technique

`merge.ipynb` sidesteps this by **rebuilding the cricket skeleton as a new skeleton that
lives inside the mouse project**:

1. **Clone the topology, not the identity.** Read the cricket skeleton's node count and
   edge pattern, then construct a fresh `Skeleton(name="cricket_as_mouse")` with the same
   number of nodes (named `cr_0 … cr_N`) and the same edges. Node *names* are irrelevant
   to rendering — only the node count and the edge list determine what gets drawn.
2. **Register it in the mouse project.** Append the new skeleton to `mice_labels.skeletons`
   so instances built against it are valid within that project.
3. **Match frames across files.** Map cricket videos to mouse videos by filename basename,
   then index mouse labeled frames by `(video, frame_idx)`. Cricket frames merge into the
   matching mouse frame, or create a new labeled frame if the mouse project has none at
   that index.
4. **Rebuild each cricket instance.** Pull each instance's points into an `(n_nodes, 2)`
   array and reconstruct it with `Instance.from_numpy(points=…, skeleton=cricket_as_mouse)`
   — same coordinates, now bound to the registered skeleton.
5. **Save** the combined project to a new `.slp`.

> **The merged file is for rendering only.** It is deliberately a nonsense skeleton — the
> cricket's anatomical node names are replaced with placeholders, and instances are
> rebuilt with `track=None`. Do not use the merged `.slp` for analysis; keep the original
> per-animal files for that. See [Caveats](#caveats).

## Requirements

- A labeled/predicted **mouse** `.slp` and a **cricket** `.slp`
- Both covering the **same video and the same frames** — the merge matches on video
  basename and frame index, so mismatched frame ranges silently produce frames with only
  one animal drawn
- A working SLEAP environment in a Jupyter kernel

> If SLEAP won't import in your Jupyter kernel, save the notebook cell as a `.py` file,
> edit the three filepath variables in a text editor, and run it from the CLI as
> `python merge.py`.

## Walkthrough

### 1 — Track the mouse

```bash
conda run -n sleap sleap-track \
../group_hunting_example.mp4 \
-m /snlkt/sounak/data/hunting/sleap/mouse_tracking/models/v1_bottom_up_250916_165229.multi_instance/training_config.json \
--tracking.tracker simple --tracking.target_instance_count 2 \
--tracking.pre_cull_to_target 1 --tracking.pre_cull_iou_threshold 0.8 \
--tracking.similarity iou --tracking.match hungarian --tracking.track_window 5 \
--tracking.post_connect_single_breaks 1 \
-o temp.predictions.mouse --verbosity json --no-empty-frames
```

### 2 — Track the cricket

```bash
conda run -n sleap sleap-track \
../group_hunting_example.mp4 \
-m /snlkt/sounak/data/hunting/sleap/cricket_tracking/models/v2_250903_173720.single_instance.n=700/training_config.json \
--tracking.tracker none \
-o temp.predictions.cricket --verbosity json --no-empty-frames
```

> **Note the `-o` names have no extension.** `sleap-track` appends `.slp` itself, so these
> two commands produce `temp.predictions.mouse.slp` and `temp.predictions.cricket.slp` —
> which is what the notebook expects in step 3. Don't add the extension yourself.

> The source video here is deliberately short. On a full behavior recording, add
> `--frames <start>-<end>` to both commands to process only the segment you intend to
> render — and remember to pass the same range to `sleap-render` in step 4.

### 3 — Merge

Open [`merge.ipynb`](./merge.ipynb), update the three filepaths at the top, and run the cell:

```python
MOUSE_FILE   = "temp.predictions.mouse.slp"
CRICKET_FILE = "temp.predictions.cricket.slp"
OUT_FILE     = "temp.predictions.merged.slp"
```

A successful run prints `wrote temp.predictions.merged.slp`.

### 4 — Render

```bash
conda run -n sleap sleap-render temp.predictions.merged.slp \
-o group_hunting_example_merged_marker_size_4.mp4 \
-f 30 --show_edges 1 --palette "five+" --distinctly_color "instances" --marker_size 4
```

`--distinctly_color "instances"` is what makes this readable — each instance (both mice
and the cricket) gets its own color, so predator and prey are visually separable in the
output.

> **Tips.** Drop `-f` below the source framerate for a slow-motion clip. If you used
> `--frames` during tracking, pass the same range here. `--marker_size` is worth tuning to
> the animal size — the cricket is small, and the mouse benchmark scripts in
> [`../mouse/`](../mouse/) use `1` where this uses `4`.

## Caveats

| Caveat | Detail |
|---|---|
| **Render-only output** | Cricket node names become `cr_0 … cr_N` placeholders. The merged file carries no meaningful cricket anatomy — never feed it to downstream analysis. |
| **Tracks are dropped** | Cricket instances are rebuilt with `track=None`. Harmless here (the cricket is tracked with `--tracking.tracker none`, so there are no tracks to preserve), but it means the merge is not identity-preserving in general. |
| **Frame alignment is on you** | Videos are matched by basename, and if no match is found the cricket falls back to the mouse project's *first* video. Frames are matched by index. Merging files from different videos or different frame ranges will produce a quietly wrong clip rather than an error. |
| **Node count is truncated** | Points beyond the cricket skeleton's node count are dropped, and missing points become `NaN` (rendered as absent). |

## Where this fits

This sits alongside the per-subject benchmark scripts in [`../mouse/`](../mouse/) and
[`../cricket/`](../cricket/). Those answer *"how well does model vN track its own subject?"* — this one answers *"what does
the interaction look like with both models' output on screen at once?"*, which is the clip
you actually want in a lab meeting or a figure.

See the [benchmarking README](../README.md) for the surrounding model-development loop.

## Contents

| Path | Contents |
|---|---|
| [`merge.ipynb`](./merge.ipynb) | The merge script — loads both `.slp` files, rebuilds the cricket skeleton inside the mouse project, writes the combined `.slp` |

## Environment

- SLEAP 1.2.9, run inside a `sleap` conda env (skeleton construction uses the SLEAP 1.2
  `Skeleton` / `Instance.from_numpy` API)
- Mouse model: `v1_bottom_up_250916_165229.multi_instance`
- Cricket model: `v2_250903_173720.single_instance.n=700`
- Source clips and models on the `/snlkt/` NAS
