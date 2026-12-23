#!/bin/bash
# copy project + generators to the shared folder
rsync -a --inplace --exclude .godot /home/user/park/ /mnt/project-files/liberty-park/source/
cd /home/user/tools; rsync -a --inplace *.py *.sh /mnt/project-files/liberty-park/asset_tools/; cp tree/gen.mjs /mnt/project-files/liberty-park/asset_tools/
