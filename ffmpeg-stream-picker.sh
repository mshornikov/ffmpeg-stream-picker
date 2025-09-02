#!/usr/bin/env bash

videos_config_filename=".converter_files_config.txt"
streams_config_filename=".converter_streams_config.txt"

declare -a video_files_array=()
declare -a stream_ids_to_save_array=()
declare -a video_files_to_work_with_array=()

if [[ $1 == "-c" ]]; then
	while IFS= read -r line; do
	    video_files_to_work_with_array+=("$line")
	done < $videos_config_filename
	
	while IFS= read -r line; do
	    stream_ids_to_save_array+=("$line")
	done < $streams_config_filename

	# echo ${stream_ids_to_save_array[@]}
	# echo -e "This fiels will be converted: " ${video_files_to_work_with_array[@]} "\n"
fi

if [[ $1 != "-c" ]]; then
	while IFS= read -r -d $'\0' file; do
		video_files_array+=("$file")
	done < <(find . -type f \( -iname "*.mp4" -o -iname "*.mkv" \
		-o -iname "*.mov" -o -iname "*.webm" -o -iname "*.avi" \) -print0)

	for file in "${video_files_array[@]}"; do
		echo -e "\n\033[35m" "File:" $(basename "$file") "\033[0m"
		ffprobe -hide_banner "$file" 2>&1 | awk '
		BEGIN {
			stream = ""
		}
		/Stream #/ {
			if (stream != "") {
				print stream
			}
			stream = $0
			gsub(/Stream /, "", stream)
			next
		}
		/title/ {
			if (stream != "") {
				# Removes leading spaces, "title", and the colon to isolate the title value
				gsub(/^[[:space:]]*title[[:space:]]*:[[:space:]]*/, "", $0)
				stream = stream " (" $0 ")"
			}
		}
		END {
			if (stream != "") {
				print stream
			}
		}
		'

		echo -e "\nPress q to exit and s to skip movie (and Enter)"
		read -p "Input indexes of streams to save (e.g.: 0 1): " streams_to_save

		if [[ "$streams_to_save" == "q" ]]; then
			echo -e "\nExiting file search...\n"
			break
		fi

		if [[ "$streams_to_save" == "s" ]]; then
			echo -e "\nMovie skipped"
			continue
		fi

		stream_ids_to_save_array+=("$streams_to_save")
		video_files_to_work_with_array+=("$file")
	done

	(
		IFS=$'\n'
		printf "%s\n" ${video_files_to_work_with_array[@]} > $videos_config_filename
		printf "%s\n" ${stream_ids_to_save_array[@]} > $streams_config_filename
	)
fi

read -n 1 -s -p "Press q and Enter to abort convertation, or just Enter to proceed" abort

if [[ "$abort" == "q" ]]; then
	exit
fi

stream_ids_length=${#stream_ids_to_save_array[@]}

if [[ $stream_ids_length > 0 ]]; then
	echo -e "\nStarting to convert files...\n"
	echo -e "Press q for each file to stop convertation\n"

	mkdir -p converted

	# echo ${stream_ids_to_save_array[@]}
	echo -e "This fiels will be converted: " ${video_files_to_work_with_array[@]} "\n"
fi


for (( i=0; i<$stream_ids_length; i++ )); do
	file=${video_files_to_work_with_array[$i]}

	ffmpeg_args=""

	for stream_id in ${stream_ids_to_save_array[$i]}; do
		ffmpeg_args+=" -map 0:$stream_id"
	done

	echo -e "\n\033[35m" "File:" $(basename "$file") "\033[0m"

	mkdir -p converted/"$(dirname "$file")"

	ffmpeg -v fatal -stats -i "$file" $ffmpeg_args -c copy converted/"$(dirname "$file")"/"$(basename "$file")"

	# echo -e "$(du -h $(dirname "$file")/$(basename "$file") | cut -f1) -> $(du -h converted/$(dirname "$file")/$(basename "$file"))\n"
done

echo "All done!"
