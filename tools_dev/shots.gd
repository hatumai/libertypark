extends Node
## Dev only: renders stills. args: --shots --cam=x,y,z,tx,ty,tz[,fov];... --out=prefix   y is above ground
func _ready():
	var cams=""; var out="/tmp/shot"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cam="): cams=a.substr(6)
		if a.begins_with("--out="): out=a.substr(6)
	var cam=Camera3D.new(); add_child(cam); cam.far=60000; cam.near=.08; cam.current=true
	var i=0
	for c in cams.split(";"):
		var v=Array(c.split(",")).map(func(x): return float(x))
		cam.fov=v[6] if v.size()>6 else 62.0
		cam.look_at_from_position(Vector3(v[0],Game.h(v[0],v[2])+v[1],v[2]),Vector3(v[3],Game.h(v[3],v[5])+v[4],v[5])); cam.current=true
		var t=Time.get_ticks_msec()
		for k in (9 if i==0 else 6): await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s%d.png"%[out,i]); print("shot ",i," ",Time.get_ticks_msec()-t); i+=1
	get_tree().quit()
