# change: filename
# 	sleap-track: video path, frames, model
#	sleap-render: output path (file title), frames
conda run -n sleap sleap-track \
/nas/labshare/data/hunting/01_processed/project_hunting/01_experiment_hunting/condition_hunting_together/01_bonsai_behavior/cropped_avi/20251218_hunt-x-6-c-1_Video_test.avi \
--frames 81619-85000 \
-m /nas/labshare/data/hunting/sleap/mouse_tracking/models/v3.2_dark_only_bottom_up_260220_174247.multi_instance/training_config.json \
--tracking.tracker simple --tracking.target_instance_count 2 \
--tracking.pre_cull_to_target 1 --tracking.pre_cull_iou_threshold 0.8 \
--tracking.similarity iou --tracking.match hungarian --tracking.track_window 5 \
--tracking.post_connect_single_breaks 1 \
-o temp.predictions.$$.slp --verbosity json --no-empty-frames

conda run -n sleap sleap-render temp.predictions.$$.slp \
-o v3.2_dark_only_20251218_hunt-x-6-c-1_trial2_DARK.mp4 \
-f 30 --frames 81619-85000 --show_edges 1 --palette "five+" --distinctly_color "instances" --marker_size 1

rm temp.predictions.$$.slp