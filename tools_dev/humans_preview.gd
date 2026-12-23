extends SceneTree
func _initialize():
	var w=Node3D.new(); root.add_child(w)
	var e=WorldEnvironment.new(); var en=Environment.new(); en.background_mode=Environment.BG_COLOR; en.background_color=Color(.5,.6,.7); en.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; en.ambient_light_color=Color(.75,.8,.9); en.ambient_light_energy=.6; en.tonemap_mode=Environment.TONE_MAPPER_AGX; e.environment=en; w.add_child(e)
	var s=DirectionalLight3D.new(); s.rotation_degrees=Vector3(-45,30,0); s.light_energy=1.6; w.add_child(s)
	var names=OS.get_cmdline_user_args(); var i=0
	for n in names[0].split(","):
		var g=GLTFDocument.new(); var st=GLTFState.new()
		if g.append_from_file("res://assets/humans/"+n+".glb",st)!=OK: print("fail ",n); continue
		var c=g.generate_scene(st); w.add_child(c); c.position=Vector3((i-(names[0].split(",").size()-1)*.5)*.95,0,0); c.rotation_degrees.y=float(names[2]) if names.size()>2 else 15; i+=1
	var cam=Camera3D.new(); w.add_child(cam); cam.fov=30; cam.position=Vector3(0,float(names[3]) if names.size()>3 else 1.0,float(names[4]) if names.size()>4 else 6.6); cam.current=true
	for k in 4: await process_frame
	root.get_texture().get_image().save_png(names[1]); quit()
