conda run -n sleap sleap-track /snlkt/sounak/data/hunting/01_processed/project_hunting/01_experiment_hunting/\
condition_hunting_alone/03_bonsai/mp4_videos/20250620_hunt_c4-1_Video_test.mp4 \
-m /snlkt/sounak/data/hunting/sleap/cricket_tracking/models/v2_250903_173720.single_instance.n=700/training_config.json \
--frames 1436-6058 --tracking.tracker none \
-o temp.predictions.slp --verbosity json --no-empty-frames

conda run -n sleap sleap-render temp.predictions.slp \
-o v2_20250620_hunt_c4-1_trial1.mp4 \
-f 30 --frames 1436-6058 --show_edges 1 --palette "five+" --distinctly_color "instances" --marker_size 1

rm temp.predictions.slp