#!/bin/bash
TMO=${TMO:-110} /home/user/tools/gd.sh ${R:-800x450} --fixed-fps 12 -- --stills --quality=${Q:-1} --out=${OUT:-/tmp/t_} --only=$1 | grep -v "leaked\|cleanup\|still in use\|clear (core" | head -30
