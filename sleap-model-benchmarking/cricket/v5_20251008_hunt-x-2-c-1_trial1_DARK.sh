# change: filename
# 	sleap-track: video path, frames, model
#	sleap-render: output path (file title), frames

conda run -n sleap sleap-track /nas/labshare/data/hunting/01_processed/project_hunting/01_experiment_hunting/condition_hunting_together/01_bonsai_behavior/cropped_avi/20251008_hunt-x-2-c-1_Video_test.avi \
-m /nas/labshare/data/hunting/sleap/cricket_tracking/models/v5_light251210_004155.single_instance/training_config.json \
--frames 1800-2390 --tracking.tracker none \
-o temp.predictions.slp --verbosity json --no-empty-frames

conda run -n sleap sleap-render temp.predictions.slp \
-o v5_20251008_hunt-x-2-c-1_trial1_DARK.mp4 \
-f 30 --frames 1800-2390 --show_edges 1 --palette "five+" --distinctly_color "instances" --marker_size 1

rm temp.predictions.slp