extends SceneTree
## Sample the street driver's bone-local poses, including two-bone IK and finger flex.
const Actor = preload("res://street/street_actor.gd")
const Model = Actor.Avatar.Model
const MODELS := [Model.PLAYER_H35, Model.YANG_ZIWEN, Model.SHEN_QINGHE, Model.QIAO_YA, Model.SUN_WENWEN]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for model in MODELS:
		var actor := Actor.new()
		actor.avatar_model = model
		actor.wears_backpack = false
		root.add_child(actor)
		var sk := actor.avatar.skeleton
		var clips := {}
		for speed in [0.,1.6,5.4]:
			var idle: bool = speed==0.
			for i in 50: actor.animate(Vector2.DOWN,speed,1./60.)
			var frames := 120 if idle else 32
			var duration := 4.0 if idle else 1./actor._cadence()
			var tracks := {}
			for i in frames+1:
				var u := float(i)/frames
				# Close the idle cycle smoothly by reversing the breathing clock.
				actor.idle_time = 1.-cos(u*TAU) if idle else 0.
				actor.phase = 0. if idle else u
				actor._pose()
				for j in sk.get_bone_count():
					var key := sk.get_bone_name(j)
					if not tracks.has(key): tracks[key] = []
					var p := sk.get_bone_pose_position(j)
					var q := sk.get_bone_pose_rotation(j).normalized()
					tracks[key].append([p.x,p.y,p.z,q.x,q.y,q.z,q.w])
			clips[{0.:"Idle",1.6:"Walk",5.4:"Run"}[speed]] = {"duration":duration,"tracks":tracks}
		var file: String = Actor.Avatar.FILES[model].get_file().get_basename()
		var data := FileAccess.open("res://review/h35/"+file+"/motion.json",FileAccess.WRITE)
		data.store_string(JSON.stringify(clips))
		data.close()
		actor.free()
	quit()
