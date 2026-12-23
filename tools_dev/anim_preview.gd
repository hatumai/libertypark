extends SceneTree
func _initialize():
	var a=OS.get_cmdline_user_args(); var ch=a[0]; var list=a[1].split(","); var w=Node3D.new(); root.add_child(w)
	var e=WorldEnvironment.new(); var en=Environment.new(); en.background_mode=Environment.BG_COLOR; en.background_color=Color(.5,.6,.7); en.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; en.ambient_light_color=Color(.75,.8,.9); en.ambient_light_energy=.6; e.environment=en; w.add_child(e)
	var s=DirectionalLight3D.new(); s.rotation_degrees=Vector3(-45,30,0); s.light_energy=1.4; w.add_child(s)
	var ag=GLTFDocument.new(); var ast=GLTFState.new(); ag.append_from_file("res://assets/humans/anims.glb",ast); var an=ag.generate_scene(ast)
	var lib=(an.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer).get_animation_library("")
	var fl=MeshInstance3D.new(); fl.mesh=PlaneMesh.new(); fl.mesh.size=Vector2(30,40); w.add_child(fl)
	var i=0
	for n in list:
		var g=GLTFDocument.new(); var st=GLTFState.new(); g.append_from_file("res://assets/humans/"+ch+".glb",st); var c=g.generate_scene(st); w.add_child(c)
		c.position=Vector3((i%6-2.5)*1.7,0,-int(i/6)*2.6); c.rotation_degrees.y=float(a[3]); i+=1
		if i==1: print(c.get_tree_string_pretty()," ",lib.get_animation(n).track_get_path(0))
		var ap=AnimationPlayer.new(); c.add_child(ap); ap.root_node=ap.get_path_to(c); ap.add_animation_library("",lib); ap.play(n); ap.seek(float(a[4]),true); ap.pause()
		var l=Label3D.new(); l.text=n; l.position=c.position+Vector3(0,2.2,0); l.font_size=40; w.add_child(l)
	var cam=Camera3D.new(); w.add_child(cam); cam.fov=40; cam.look_at_from_position(Vector3(0,4.2,9.5),Vector3(0,.7,-2.2)); cam.current=true
	for k in 4: await process_frame
	root.get_texture().get_image().save_png(a[2]); quit()
