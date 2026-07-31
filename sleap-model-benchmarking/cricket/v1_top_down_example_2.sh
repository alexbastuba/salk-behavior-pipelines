conda run -n sleap sleap-track \
/snlkt/sounak/data/hunting/hunt_cohort-1/02_processed/03_hunting/hunting_alone/03_bonsai/20250620_hunt_c4-2_Video_test.mp4 \
-m /snlkt/sounak/data/hunting/sleap/cricket_tracking/models/v1_top_down_250822_151610.centroid.n=600/training_config.json \
-m /snlkt/sounak/data/hunting/sleap/cricket_tracking/models/v1_top_down_250822_154529.centered_instance.n=600/training_config.json \
--frames 21100-21300 \
--tracking.tracker none -o temp.predictions.slp --verbosity json --no-empty-frames

conda run -n sleap sleap-render temp.predictions.slp \
-o v1_top_down_example_2.mp4 \
-f 30 --frames 21100-21300 --show_edges 1 --palette "five+" --distinctly_color "instances"

rm temp.predictions.slp