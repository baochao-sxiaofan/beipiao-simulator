extends SceneTree
## Run headless to check rigs. Pass -- <directory> with a display to render the lineup.
const Actor = preload("res://street/street_actor.gd")
const Model = Actor.Avatar.Model
const MODELS := [Model.PLAYER_H35, Model.YANG_ZIWEN, Model.SHEN_QINGHE, Model.QIAO_YA, Model.SUN_WENWEN]
var people: Array[Actor] = []
var out := ""

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if OS.get_cmdline_user_args():
		out = OS.get_cmdline_user_args()[0]
		DirAccess.make_dir_recursive_absolute(out)
		root.size = Vector2i(1680,840)
		var camera := Camera3D.new()
		root.add_child(camera)
		camera.position = Vector3(0,.89,6)
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = 2.72
		camera.environment = Environment.new()
		camera.environment.background_mode = Environment.BG_COLOR
		camera.environment.background_color = Color("#dedbd3")
		camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		camera.environment.ambient_light_color = Color.WHITE
		camera.environment.ambient_light_energy = .33
		var key := DirectionalLight3D.new()
		root.add_child(key)
		key.rotation_degrees = Vector3(-27,-28,0)
		key.light_energy = .54
		key.shadow_enabled = true
		var floor_mesh := MeshInstance3D.new()
		floor_mesh.mesh = BoxMesh.new()
		floor_mesh.scale = Vector3(8,.02,3)
		floor_mesh.position.y = -.01
		root.add_child(floor_mesh)
	for i in MODELS.size():
		var a := Actor.new()
		a.avatar_model = MODELS[i]
		a.wears_backpack = false
		a.position.x = (i-2)*.837
		root.add_child(a)
		a.get_node("CharacterFill").hide()
		var rig := a.avatar
		if rig==null or rig.skeleton.get_bone_count()!=78 or rig.arms.size()!=2 or rig.legs.size()!=2:
			push_error("Missing rig "+str(MODELS[i]))
			quit(1)
			return
		people.append(a)
		print("Rig ",MODELS[i]," head ",rig.rest[rig.head_id].origin," right foot ",rig.rest[rig.legs[0].end].origin)
	for speed in [0.,1.6,5.4]:
		var first := []
		for i in 90:
			for j in people.size():
				var a := people[j]
				a.animate(Vector2.DOWN,speed,1./60.)
				var rig := a.avatar
				var ankle := rig._pose(rig.legs[0].end).origin
				if i==40: first.append(ankle)
				if not ankle.is_finite() or (speed>0 and i==53 and ankle.distance_to(first[j])<.015):
					push_error("Invalid stride "+str(j))
					quit(1)
					return
			if out and i==58:
				await RenderingServer.frame_post_draw
				var image := root.get_texture().get_image()
				if image.save_png(out.path_join({0.:"idle",1.6:"walk",5.4:"run"}[speed]+".png"))!=OK:
					quit(1)
					return
	print("PASS five H3.5 rigs")
	quit()
