conda run -n sleap sleap-track /snlkt/sounak/data/hunting/hunt_cohort-2/01_raw/01_hunting/day2_20250903/01_bonsai/\
20250903_hunt_c2_c1_Video_test.avi \
-m /snlkt/sounak/data/hunting/sleap/cricket_tracking/models/v3_250904_165406.single_instance.n=800/training_config.json \
--frames 1757-4567 --tracking.tracker none \
-o temp.predictions.slp --verbosity json --no-empty-frames

conda run -n sleap sleap-render temp.predictions.slp \
-o v3_20250903_hunt_c2_c1_trial1.mp4 \
-f 30 --frames 1757-4567 --show_edges 1 --palette "five+" --distinctly_color "instances" --marker_size 1

rm temp.predictions.slp