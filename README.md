# Salk Institute Behavior Pipelines

Research data infrastructure and model-development work built for the Salk Institute's mouse behavioral neuroscience program. These directories cover the full path from raw homecage-monitor (HCM) recordings, through the iteratively-trained SLEAP models that process them, to GPU-processed pose-estimation output ready for behavioral analysis.

| Directory | What it does | Environment |
|---|---|---|
| [`hcm-video-organization/`](./hcm-video-organization/) | Moves raw MP4s off the recording workstation and sorts them onto network storage by cage and date | Windows workstation → NAS |
| [`sleap-model-benchmarking/`](./sleap-model-benchmarking/) | Qualitatively evaluates iteratively-trained SLEAP models by rendering their predictions onto fixed video clips for PI review — the model-development loop behind the inference pipeline | 4-GPU Linux compute node |
| [`sleap-inference/`](./sleap-inference/) | Distributes SLEAP pose-estimation inference across GPUs with parallel workers per GPU — single-node (4-GPU) production pipeline plus a 10-GPU, 3-node scale-out variant | 4-GPU Linux compute node → 3-node cluster |

The two data pipelines ran in production across multiple experiment cohorts — 84 videos per cohort, across 4 recording cages. The models they run were developed and validated with the benchmarking workflow.

## Background

Experiments use Bonsai to record continuous video from multiple homecage cameras, each mapping to a specific cage housing 2 mice. After recording, videos need to move from the acquisition workstation to a Linux NAS for compute. They are then processed with SLEAP — a machine-learning toolkit for multi-animal pose tracking — which extracts per-frame body keypoints for downstream behavioral analysis.

These directories are the infrastructure that makes that workflow repeatable across cohorts — from moving raw video, to developing and validating the pose models, to running them at scale.
