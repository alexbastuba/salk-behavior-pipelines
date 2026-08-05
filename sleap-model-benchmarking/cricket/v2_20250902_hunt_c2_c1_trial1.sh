conda run -n sleap sleap-track /nas/labshare/data/hunting/hunt_cohort-2/01_raw/01_hunting/day1_20250902/01_bonsai/\
20250902_hunt_c2_c1_Video_test.avi \
-m /nas/labshare/data/hunting/sleap/cricket_tracking/models/v2_250903_173720.single_instance.n=700/training_config.json \
--frames 1071-3860 --tracking.tracker none \
-o temp.predictions.slp --verbosity json --no-empty-frames

conda run -n sleap sleap-render temp.predictions.slp \
-o v2_20250902_hunt_c2_c1_trial1.mp4 \
-f 30 --frames 1071-3860 --show_edges 1 --palette "five+" --distinctly_color "instances" --marker_size 1

rm temp.predictions.slp