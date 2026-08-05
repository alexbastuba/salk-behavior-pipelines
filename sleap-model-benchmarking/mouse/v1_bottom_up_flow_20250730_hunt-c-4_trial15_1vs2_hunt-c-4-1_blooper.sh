conda run -n sleap sleap-track \
/nas/nas/labshare/data/hunting/01_processed/project_hunting/01_experiment_hunting/condition_hunting_together/01_bonsai_behavior/cropped_avi/20250730_hunt_c4_Video_test1.avi \
--frames 25559-25819 \
-m /nas/labshare/data/hunting/sleap/mouse_tracking/models/v1_bottom_up_250916_165229.multi_instance/training_config.json \
--tracking.tracker flow --tracking.target_instance_count 2 \
--tracking.pre_cull_to_target 1 --tracking.pre_cull_iou_threshold 0.8 \
--tracking.similarity instance --tracking.match greedy --tracking.track_window 5 \
--tracking.save_shifted_instances 0 --tracking.post_connect_single_breaks 1 \
-o temp.predictions.slp --verbosity json --no-empty-frames

conda run -n sleap sleap-render temp.predictions.slp \
-o v1_bottom_up_flow_20250730_hunt-c-4_trial15_1vs2_hunt-c-4-1_blooper.mp4 \
-f 30 --frames 25559-25819 --show_edges 1 --palette "five+" \
--distinctly_color "instances" --marker_size 1

rm temp.predictions.slp