conda run -n sleap sleap-track /snlkt/sounak/data/hunting/hunt_cohort-1/02_processed/03_hunting/hunting_alone/03_bonsai/\
20250616_hunt_c1-2_Video_test.mp4 \
-m /snlkt/sounak/data/hunting/sleap/cricket_tracking/models/v1_top_down_250822_151610.centroid.n=600/training_config.json \
-m /snlkt/sounak/data/hunting/sleap/cricket_tracking/models/v1_top_down_250822_154529.centered_instance.n=600/training_config.json \
--frames 10734-13122 --tracking.tracker none \
-o temp.predictions.slp --verbosity json --no-empty-frames

conda run -n sleap sleap-render temp.predictions.slp \
-o v1_top_down_example_4.mp4 \
-f 30 --frames 10734-13122 --show_edges 1 --palette "five+" --distinctly_color "instances"

rm temp.predictions.slp