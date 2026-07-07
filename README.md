# Salk Institute Behavior Pipelines

Research data infrastructure built for the Salk Institute's mouse behavioral neuroscience program. These two pipelines cover the full data path from raw homecage-monitor (HCM) recordings to GPU-processed pose-estimation output ready for behavioral analysis.

| Pipeline | What it does | Environment |
|---|---|---|
| [`hcm-video-organization/`](./hcm-video-organization/) | Moves raw MP4s off the recording workstation and sorts them onto network storage by cage and date | Windows workstation → NAS |
| [`sleap-inference/`](./sleap-inference/) | Distributes SLEAP pose-estimation inference across GPUs with parallel workers per GPU — single-node (4-GPU) production pipeline plus a 10-GPU, 3-node scale-out variant | 4-GPU Linux compute node → 3-node cluster |

Both pipelines ran in production across multiple experiment cohorts — 84 videos per cohort, across 4 recording cages.

## Background

Experiments use Bonsai to record continuous video from multiple homecage cameras, each mapping to a specific cage housing 2 mice. After recording, videos need to move from the acquisition workstation to a Linux NAS for compute. They are then processed with SLEAP — a machine-learning toolkit for multi-animal pose tracking — which extracts per-frame body keypoints for downstream behavioral analysis.

These two pipelines are the infrastructure that makes that workflow repeatable across cohorts.
