#!/bin/bash

# Get URL from clipboard
#url=$(xclip -selection clipboard -o)
url=$(wl-paste)

echo "Downloading Youtube Video: " $url

# Open Alacritty and execute commands
alacritty -e bash -c "cd /home/dh/Downloads/Videos && yt-dlp $url; exec bash"