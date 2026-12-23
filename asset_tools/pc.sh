#!/bin/bash
cd /home/user/park; for f in $(find scripts tools_dev -name '*.gd'); do echo "$f"; done | xargs -P4 -I{} sh -c 'timeout 60 /home/user/tools/godot --headless --path . --check-only --script {} 2>&1 | grep -A1 "SCRIPT ERROR" | grep -v "Identifier not found: Game\|^--" | sed "s|^|{}: |"' | head -${1:-40}
