#!/bin/bash
# exports the three downloads and copies them to the shared folder
cd /home/user/park; O=/home/user/out; mkdir -p $O/linux $O/windows $O/mac
for q in Linux:linux/LibertyPark.x86_64 Windows:windows/LibertyPark.exe macOS:mac/app.zip; do timeout 200 ../tools/godot --headless --path . --export-release ${q%%:*} $O/${q#*:} 2>&1 | grep -iE "error|warn"; done
printf '#!/bin/sh\n# Starts the game with simpler graphics (OpenGL) for older Macs.\ncd "$(dirname "$0")" && exec "./Liberty Park 2000.app/Contents/MacOS/Liberty Park 2000" --rendering-method gl_compatibility "$@"\n' > $O/mac/older-laptop.command; chmod +x $O/mac/older-laptop.command
for k in linux windows; do (cp README.txt $O/$k/; cd $O/$k; python3 -c "
import zipfile,os
z=zipfile.ZipFile('../LibertyPark-$k.zip','w',zipfile.ZIP_DEFLATED,compresslevel=5)
for f in os.listdir('.'):z.write(f,'LibertyPark/'+f)") & done
(cp README.txt $O/mac/; cp $O/mac/app.zip $O/LibertyPark-macos.zip; cd $O/mac; python3 -c "
import zipfile
z=zipfile.ZipFile('../LibertyPark-macos.zip','a',zipfile.ZIP_DEFLATED,compresslevel=5)
for f in ['older-laptop.command','README.txt']:z.write(f,f)") & wait
cp $O/*.zip /mnt/project-files/liberty-park/builds/
