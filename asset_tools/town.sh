#!/bin/bash
# stills of the neighborhood, errors first
(TMO=${TMO:-175} /home/user/tools/gd.sh ${R:-800x450} --fixed-fps 12 -- --stills --quality=${Q:-0} --out=/tmp/t_ --only=$1) > /tmp/town.log 2>&1; grep -v "leaked\|WARN" /tmp/town.log | head -${2:-24}
