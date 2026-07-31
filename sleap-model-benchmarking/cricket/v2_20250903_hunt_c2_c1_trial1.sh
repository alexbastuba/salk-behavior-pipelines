conda run -n sleap sleap-track /nadata/snlkt/sounak/data/hunting/01_processed/project_hunting/01_experiment_hunting/condition_hunting_together/01_bonsai_behavior/cropped_avi/20251006_hunt-x-2-c-2_Video_test.avi \
-m /snlkt/sounak/data/hunting/sleap/cricket_tracking/models/v2_250903_173720.single_instance.n=700/training_config.json \
--frames 18905-21537 --tracking.tracker none \
-o temp.predictions.slp --verbosity json --no-empty-frames

conda run -n sleap sleap-render temp.predictions.slp \
-o v2_20251006_hunt-x-2-c-2_Video_test_LIGHT.mp4 \
-f 30 --frames 18905-21537 --show_edges 1 --palette "five+" --distinctly_color "instances" --marker_size 1

rm temp.predictions.slp