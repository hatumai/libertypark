#!/bin/bash
# play.sh name  -> headless scripted test of one part; stops early on a broken script
cd /home/user/park; O=/tmp/o_$1.txt; : > $O
timeout ${T:-60} ../tools/godot --headless --path . -- --play --quality=1 --only=$1 > $O 2>&1 & P=$!
while kill -0 $P 2>/dev/null; do sleep 1; if grep -q "Parse Error\|_ready (res" $O; then sleep 1; kill $P; break; fi; done
grep -vE "^$|Godot Eng" $O | head -${2:-40}
