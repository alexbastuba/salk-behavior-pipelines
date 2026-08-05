conda run -n sleap sleap-track \
/nas/labshare/data/hunting/hunt_cohort-1/02_processed/03_hunting/hunting_alone/03_bonsai/20250620_hunt_c4-2_Video_test.mp4 \
-m /nas/labshare/data/hunting/sleap/cricket_tracking/models/cricket_model_use_this250709_182429.centroid.n=495/training_config.json \
-m /nas/labshare/data/hunting/sleap/cricket_tracking/models/cricket_model_use_this250709_184922.centered_instance.n=495/training_config.json \
--frames 21100-21300 \
--tracking.tracker none -o temp.predictions.slp --verbosity json --no-empty-frames -n 1

conda run -n sleap sleap-render temp.predictions.slp \
-o baseline_example_2.mp4 \
-f 30 --frames 21100-21300 --show_edges 1 --palette "five+" --distinctly_color "instances"

rm temp.predictions.slp