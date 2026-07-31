# new model protocol:
# change: filename
# 	sleap-track: model folder
#	sleap-render: output path (same as filename)

conda run -n sleap sleap-track /snlkt/sounak/data/hunting/01_processed/project_hunting/01_experiment_hunting/condition_hunting_together/01_bonsai_behavior/cropped_avi/20251008_hunt-x-2-c-1_Video_test.avi \
-m /snlkt/sounak/data/hunting/sleap/cricket_tracking/models/v10_dark_260211_152118.single_instance/training_config.json \
--frames 1800-2390 --tracking.tracker none \
-o temp.predictions.$$.slp --verbosity json --no-empty-frames

conda run -n sleap sleap-render temp.predictions.$$.slp \
-o v10_dark_20251008_hunt-x-2-c-1_trial1_DARK.mp4 \
-f 30 --frames 1800-2390 --show_edges 1 --palette "five+" \
--distinctly_color "instances" --marker_size 1

rm temp.predictions.$$.slp