# Multi-GPU SLEAP Inference Pipeline

Jupyter notebooks that distribute SLEAP pose-estimation inference across multiple GPUs. Each notebook owns one GPU and processes its assigned, non-overlapping share of the video list using parallel workers.

## Directory layout

| Directory | What it is | Scale |
|---|---|---|
| [`archive/`](./archive/) | The single-node production pipeline that ran across cohorts | 1 node, 4 GPUs |
| [`multi-node-inference/`](./multi-node-inference/) | Scale-out variant demonstrating the same partitioning strategy across a heterogeneous cluster | 3 nodes, 10 GPUs |

The rest of this document describes the single-node production pipeline in `archive/`. For the multi-node design and how the partition/GPU decoupling works, see [`multi-node-inference/README.md`](./multi-node-inference/README.md).

## Problem it solves

Each experiment cohort produces 84 videos requiring SLEAP inference. Running them sequentially on a single GPU would take hours; this pipeline saturates all 4 GPUs simultaneously, cutting wall-clock time by ~4×. The multi-node variant pushes that further, fanning the same workload out to 10 GPUs across 3 machines.

## Workflow

### Step 1 — Browse the manifest and record selections

The first two cells load a per-cohort CSV manifest of all available videos grouped by cage and date. The researcher picks which videos to process (by index), and the notebook writes those out to a `processing_list.csv`.

### Step 2 — Run all 4 GPU notebooks simultaneously

Open the 4 GPU notebooks for the target cohort and run them in parallel (e.g. in separate JupyterLab tabs or tmux panes). Each notebook independently:

1. Reads `processing_list.csv`
2. Applies a deterministic shuffle (`random.seed(42)`) so all notebooks see the same ordering
3. Takes its own 1/4 slice of the list via `np.array_split`
4. Spawns `NUM_WORKERS` parallel jobs via `multiprocessing.Pool`, each calling `process_video()`

### Step 3 — Output per video

- `<basename>_predictions.slp` — raw SLEAP tracking output
- `<basename>_analysis.h5` — HDF5 file with keypoint coordinates, ready for downstream behavioral analysis

## Notebook naming

```
Parallel_Processing_Inference.small_batch.<cohort>.gpu<N>_<workers>_worker.ipynb
```

| Field | Values | Meaning |
|---|---|---|
| `cohort` | `x5`, `x6` | Experiment cohort |
| `gpu<N>` | `gpu0`–`gpu3` | Which GPU this notebook pins to |
| `<workers>_worker` | `2_worker`, `4_worker` | Parallel jobs per GPU |

Worker count was bumped from 2 to 4 between cohorts after confirming the higher concurrency fit within VRAM budget.

## Key design decisions

| Decision | Rationale |
|---|---|
| One notebook per GPU | Each notebook pins its GPU via `--gpu N`; avoids contention between notebooks |
| `random.seed(42)` before split | All 4 notebooks shuffle identically, so `np.array_split` produces non-overlapping, deterministic partitions |
| `REPROCESS = False` | Skips videos with existing output files — safe to interrupt and resume without re-running completed work |
| `BATCH_SIZE = 16` (~10 GB/worker) | Tuned to fit within VRAM budget per GPU at the chosen worker count |
| `sleap-convert` immediately after tracking | Converts `.slp` → HDF5 while output paths are still in local scope; avoids a separate conversion pass |

## Environment

- SLEAP 1.2.9 / TensorFlow 2.6.3 / Python 3.7
- 4× NVIDIA GPUs on a shared Linux compute node (Debian 12)
- Input videos and output files on `/snlkt/` NAS, mounted on the compute node
