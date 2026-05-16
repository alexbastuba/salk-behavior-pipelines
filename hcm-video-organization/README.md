# HCM Video Organization Tool

**`MoveSortVideos.py`** automates the transfer of raw homecage-monitor recordings from a Windows acquisition workstation to a network server, organizing files into a per-cage, per-date directory hierarchy.

## Problem it solves

Bonsai records video continuously and dumps all files flat into an output directory, named only by camera ID. Downstream analysis requires files sorted by cage and date on the NAS. This script bridges that gap: it reads each file's creation timestamp, maps the camera ID to the correct cage name, and copies the file to the right place on the server — creating directories as needed.

## What it does

1. Reads all files from a local source directory
2. Extracts the recording date from each file's creation timestamp
3. Maps camera ID (e.g. `cam.09`) to cage name (e.g. `NAC_019_020_021`) using a configurable dictionary
4. Copies each file to: `<server_destination>\<cage>\<YYYYMMDD>\Raw_MP4\<filename>`

## Configuration

Three variables at the top of the script — no other changes needed per cohort:

```python
local_source        = "D:\\OutputStreams\\TeamValence\\Food_Dep_Cohort_6"
server_destination  = "V:\\HCM_Videos\\Food_Dep_Cohort_6"

cam_to_cage = {
    "cam.09": "NAC_019_020_021",
    "cam.10": "NAC_016_017_018",
    "cam.11": "CEM_016_017_018",
}
```

`V:\` is the NAS share mounted on the workstation. `cam_to_cage` is updated each cohort to reflect the current camera-to-cage assignment; setting a value to `""` marks that cage as empty and skips it.

## Output directory structure

```
V:\HCM_Videos\Food_Dep_Cohort_6\
├── NAC_019_020_021\
│   └── 20240315\
│       └── Raw_MP4\
│           ├── cam.09.2024-03-15T160000.mp4
│           └── ...
├── NAC_016_017_018\
│   └── ...
└── CEM_016_017_018\
    └── ...
```

## Notes

- Skips `.txt` directory readme files automatically
- Skips cages mapped to `""` in `cam_to_cage`
- Uses `shutil.copy` — source files are preserved on the workstation
- `os.makedirs(..., exist_ok=True)` makes the script safe to run repeatedly on the same directory
