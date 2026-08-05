conda run -n sleap sleap-track \
../group_hunting_example.mp4 \
-m /nas/labshare/data/hunting/sleap/cricket_tracking/models/v2_250903_173720.single_instance.n=700/training_config.json \
--tracking.tracker none \
-o temp.predictions.cricket --verbosity json --no-empty-frames