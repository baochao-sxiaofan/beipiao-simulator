extends SceneTree
const Actor = preload("res://street/street_actor.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var actor := Actor.new()
	root.add_child(actor)
	var rig := actor.avatar
	var planted := []
	for leg in rig.legs:
		planted.append(rig._pose(leg.end).origin)
	var drift := 0.0
	var lowest := 0.0
	var highest := 0.0
	var min_angle := 180.0
	var max_angle := 0.0
	for i in 540:
		actor.animate(Vector2.ZERO,0.0,1.0/30)
		lowest = minf(lowest,actor.body.position.x)
		highest = maxf(highest,actor.body.position.x)
		for side in 2:
			var foot := rig._pose(rig.legs[side].end)
			drift = maxf(drift,foot.origin.distance_to(planted[side]))
			var arm := rig.arms[side]
			var elbow := rig._pose(arm.lower).origin
			var angle := rad_to_deg((elbow-rig._pose(arm.upper).origin).angle_to(rig._pose(arm.end).origin-elbow))
			min_angle = minf(angle,min_angle)
			max_angle = maxf(angle,max_angle)
	print("idle foot drift ",drift," m, hip range ",lowest," to ",highest,", elbow flexion ",min_angle," to ",max_angle)
	var valid := drift<.001 and lowest<-.025 and highest>.025 and min_angle>12 and max_angle<40
	actor.free()
	quit(0 if valid else 1)
