# ffmpeg-stream-picker

A small interactive Bash script to inspect video files, select individual streams (video/audio/subtitles), and copy those selected streams into a parallel `converted/` directory using ffmpeg (stream copy, no re-encoding).

## Requirements
- ffmpeg and ffprobe installed and available in PATH.
- Bash (script uses arrays, process substitution, and read -d).

## What it does
- Recursively finds common video files (.mp4, .mkv, .mov, .webm, .avi) in the current directory.
- For each file, runs ffprobe to list streams and optional titles so you can pick stream indexes to keep.
- Saves your selections to two config files:
  - **.converter_files_config.txt** — list of files to convert
  - **.converter_streams_config.txt** — corresponding stream index lists (one line per file)
- Can run in non-interactive mode using the `-c` flag: reads the two config files and performs conversion immediately.
- Copies only the selected streams into `converted/<original-path>/<filename>` using `ffmpeg -c copy` (no re-encoding).
- Provides simple keyboard controls while scanning:
  - Enter stream indexes (e.g. `0 1`) to save them for that file
  - `s` to skip the current file
  - `q` to quit scanning early
  - When ready to convert, press Enter to proceed or `q` + Enter to abort
