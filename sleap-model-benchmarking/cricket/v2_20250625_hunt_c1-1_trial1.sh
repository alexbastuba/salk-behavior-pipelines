conda run -n sleap sleap-track /nas/labshare/data/hunting/01_processed/project_hunting/01_experiment_hunting/\
condition_hunting_alone/03_bonsai/mp4_videos/20250625_hunt_c1-1_Video_test.mp4 \
-m /nas/labshare/data/hunting/sleap/cricket_tracking/models/v2_250903_173720.single_instance.n=700/training_config.json \
--frames 1253-3671 --tracking.tracker none \
-o temp.predictions.slp --verbosity json --no-empty-frames

conda run -n sleap sleap-render temp.predictions.slp \
-o v2_20250625_hunt_c1-1_trial1.mp4 \
-f 30 --frames 1253-3671 --show_edges 1 --palette "five+" --distinctly_color "instances" --marker_size 1

rm temp.predictions.slp