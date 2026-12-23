#!/bin/bash
# parse-check every script
cd /home/user/park; timeout 60 /home/user/tools/godot --headless --path . --import 2>&1 | grep -E "ERROR|at:" | head -${1:-20}
