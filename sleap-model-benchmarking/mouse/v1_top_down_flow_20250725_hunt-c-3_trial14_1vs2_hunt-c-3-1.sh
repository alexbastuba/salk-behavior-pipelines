conda run -n sleap sleap-track \
/nas/labshare/data/hunting/01_processed/project_hunting/01_experiment_hunting/condition_hunting_together/01_bonsai_behavior/cropped_avi/20250725_hunt_c3_Video_test1.avi \
--frames 64759-65172 \
-m /nas/labshare/data/hunting/sleap/mouse_tracking/models/v1_top_down_250916_162948.centroid.n=767/training_config.json \
-m /nas/labshare/data/hunting/sleap/mouse_tracking/models/v1_top_down_250916_183920.centered_instance.n=767/training_config.json \
--tracking.tracker flow --tracking.target_instance_count 2 \
--tracking.pre_cull_to_target 1 --tracking.pre_cull_iou_threshold 0.8 \
--tracking.similarity instance --tracking.match greedy --tracking.track_window 5 \
--tracking.save_shifted_instances 0 --tracking.post_connect_single_breaks 1 \
-o temp.predictions.slp --verbosity json --no-empty-frames

conda run -n sleap sleap-render temp.predictions.slp \
-o v1_top_down_flow_20250725_hunt-c-3_trial14_1vs2_hunt-c-3-1.mp4 \
-f 30 --frames 64759-65172 --show_edges 1 --palette "five+" --distinctly_color "instances" --marker_size 1

rm temp.predictions.slp