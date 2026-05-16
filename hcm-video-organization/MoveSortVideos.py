# This code will take homecage recording and separate into each cage and date. 
# Params include path of recording directory, destination directory, and a list of camera numbers

import os
import shutil
import datetime


#USER INPUT CHUNK:
local_source = "D:\\OutputStreams\\TeamValence\\Food_Dep_Cohort_6"
server_destination = "V:\\HCM_Videos\\Food_Dep_Cohort_6"

cam_to_cage = {"cam.09" : "NAC_019_020_021", 
"cam.10" : "NAC_016_017_018", 
"cam.11" : "CEM_016_017_018"}
#USER INPUT CHINK END

# Navigate each file in source directory
for file in os.listdir(local_source):
	if file.endswith(".txt"):
		print("Found directory readme! Skipped.")
		continue # Skips dir readme file
        
	file_path = local_source + '\\' + file
	time = os.path.getctime(file_path) # list creation time
	date = datetime.datetime.fromtimestamp(time).strftime("%Y%m%d") #Pull date from datetime
	cam = file[:6] # Grab camera name
	
	if cam_to_cage[cam] == "":
		print("Marked empty cage! Skipped.")
		continue # Skip empty cage

	# Create destination path
	new_file_path = server_destination + '\\' + cam_to_cage[cam] + '\\' + date + '\\' + "Raw_MP4" + '\\' + file
	#print(new_file_path)

	# Create directory path and copy video file
	os.makedirs(os.path.dirname(new_file_path), exist_ok=True)
	dest = shutil.copy(file_path, new_file_path)
	print("Video ", file, "moved to: ", dest) 