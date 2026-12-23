#!/bin/bash
# gd.sh WxH script args...
export XDG_RUNTIME_DIR=/tmp/xdg VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json
R=$1; shift
cd /home/user/park; timeout ${TMO:-170} xvfb-run -a -s "-screen 0 1920x1080x24" /home/user/tools/godot --path . --audio-driver Dummy --resolution $R "$@" 2>&1 | grep -vE "^$|Godot Engine v|Vulkan 1|OpenGL API"
