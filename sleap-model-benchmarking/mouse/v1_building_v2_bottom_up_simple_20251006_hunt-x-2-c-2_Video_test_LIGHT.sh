conda run -n sleap sleap-track \
/nas/nas/labshare/data/hunting/01_processed/project_hunting/01_experiment_hunting/condition_hunting_together/01_bonsai_behavior/cropped_avi/20251006_hunt-x-2-c-2_Video_test.avi \
--frames 18905-21537 \
-m /nas/labshare/data/hunting/sleap/mouse_tracking/models/v1_bottom_up_250916_165229.multi_instance/training_config.json \
--tracking.tracker simple --tracking.target_instance_count 2 \
--tracking.pre_cull_to_target 1 --tracking.pre_cull_iou_threshold 0.8 \
--tracking.similarity iou --tracking.match hungarian --tracking.track_window 5 \
--tracking.post_connect_single_breaks 1 \
-o v1_building_v2_bottom_up_simple_20251006_hunt-x-2-c-2_Video_test_LIGHT.slp --verbosity json --no-empty-frames