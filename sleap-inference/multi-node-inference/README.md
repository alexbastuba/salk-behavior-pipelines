# Multi-Node SLEAP Inference — 10-GPU Scale-Out

A scale-out variant of the SLEAP inference pipeline that distributes pose-estimation
work across **10 GPUs spanning 3 heterogeneous compute nodes**. Ten notebooks — one per
GPU — each process a non-overlapping 1/10th slice of the curated video list.

> **Note on this directory — reconstruction, not original artifacts.**
> An earlier version of this workload actually ran across these 3 nodes / 10 GPUs, but
> those original scripts weren't retained. The notebooks here **reconstruct that
> multi-node approach** from the single-node production pipeline that *was* kept, in
> [`../archive/`](../archive/), generalizing its partitioning strategy to a heterogeneous
> 3-node cluster. Treat them as a faithful reconstruction of the design, not as the
> exact code that ran at the time.
>
> This is visible in the artifacts themselves: these notebooks carry **no execution
> output** — no stored results, no run logs, no cell counts — because they document the
> design rather than a run. The single-node notebooks in [`../archive/`](../archive/)
> were executed in production and did carry output, since stripped from this repository.

## The core idea

The single-node pipeline pinned one notebook to each GPU and used a single index to mean
two things at once: *which physical GPU to run on* and *which slice of the work to take*.
That only works when every GPU lives on the same machine.

Across multiple nodes those two concepts have to be separated:

| Concept | Variable | Range | Used for |
|---|---|---|---|
| **Local GPU** | `GPU` | `0–3` (or `0–1`) | the `--gpu N` flag passed to `sleap-track` |
| **Global partition** | `PARTITION` | `0–9` | which 1/10th slice of the video list this notebook owns |

A node offset maps the two together:

```python
NODE_OFFSETS = {"node01": 0, "node02": 2, "node03": 6}
PARTITION = NODE_OFFSETS[NODE] + GPU   # global slice index (0–9)
```

Every notebook still applies the same deterministic shuffle (`random.seed(42)`) before
`np.array_split`, so all 10 workers — on 3 different machines — see an identical ordering
and carve out disjoint, gap-free slices with no cross-node coordination required.

## Cluster layout

| Node | GPUs | Local GPU → Global partition |
|---|---|---|
| `node01` | 2 | `0→0`, `1→1` |
| `node02` | 4 | `0→2`, `1→3`, `2→4`, `3→5` |
| `node03` | 4 | `0→6`, `1→7`, `2→8`, `3→9` |

For an 84-video cohort, `np.array_split` yields 4 slices of 9 and 6 slices of 8 — total
84, verified non-overlapping and complete.

## Notebook naming

```
Parallel_Processing_Inference.10gpu.x6.<node>_gpu<N>_<workers>_worker.ipynb
```

| Field | Values | Meaning |
|---|---|---|
| `10gpu` | fixed | Marks the 10-GPU scale-out variant |
| `x6` | `x6` | Experiment cohort used for the demo |
| `<node>` | `node01`, `node02`, `node03` | Physical machine the notebook runs on (placeholder hostnames — see the note on paths in the [top-level README](../../README.md)) |
| `gpu<N>` | `gpu0`–`gpu3` | Local GPU index on that node |
| `<workers>_worker` | `4_worker` | Parallel jobs per GPU |

## How to run

1. On each node, open the notebooks whose filename matches that hostname. The hostnames in
   these filenames (`node01`–`node03`) are placeholders, so map them to your own machines
   first — `node01` is the 2-GPU node, `node02` and `node03` the 4-GPU nodes.
2. Confirm the `NODE` and `GPU` values in the config cell match the file — they are
   pre-set per notebook, so normally there is nothing to edit.
3. Run the manifest → selection → `processing_list.csv` cells **once** (the list lives on
   shared NAS and is identical for every notebook).
4. Run every notebook. Each reads the shared list, shuffles identically, and processes
   only its assigned partition.

Effective concurrency: **10 GPUs × 4 workers = up to 40 videos in flight simultaneously.**

## What carries over from the single-node pipeline

- Deterministic `random.seed(42)` shuffle before splitting
- `REPROCESS = False` skip-if-exists guard, so runs are safe to interrupt and resume
- `sleap-convert` to HDF5 immediately after tracking
- `BATCH_SIZE = 16` (~10 GB/worker) VRAM budget
