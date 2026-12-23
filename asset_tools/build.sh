#!/bin/bash
# exports both downloads and copies them to the shared folder
cd /home/user/park; O=/home/user/out
for q in Linux:linux/LibertyPark.x86_64 Windows:windows/LibertyPark.exe; do timeout 100 ../tools/godot --headless --path . --export-release ${q%%:*} $O/${q#*:} 2>&1 | grep -iE "error|warn"; done
for k in linux windows; do (cp README.txt $O/$k/; cd $O/$k; rm -f ../LibertyPark-$k.zip; python3 -c "
import zipfile,os
z=zipfile.ZipFile('../LibertyPark-$k.zip','w',zipfile.ZIP_DEFLATED,compresslevel=5)
for f in os.listdir('.'):z.write(f,'LibertyPark/'+f)") & done; wait
cp $O/*.zip /mnt/project-files/liberty-park/builds/
