conda run -n sleap sleap-track \
../group_hunting_example.mp4 \
-m /nas/labshare/data/hunting/sleap/mouse_tracking/models/v1_bottom_up_250916_165229.multi_instance/training_config.json \
--tracking.tracker simple --tracking.target_instance_count 2 \
--tracking.pre_cull_to_target 1 --tracking.pre_cull_iou_threshold 0.8 \
--tracking.similarity iou --tracking.match hungarian --tracking.track_window 5 \
--tracking.post_connect_single_breaks 1 \
-o temp.predictions.mouse --verbosity json --no-empty-frames