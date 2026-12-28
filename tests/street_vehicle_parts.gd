extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var rider = preload("res://street/street_player_vehicles.gd").new()
	root.add_child(rider)
	for style in ["hello", "meituan"]:
		rider.set_bicycle_style(style)
		rider.set_mode(1)
		rider.step_vehicle(1, 4., .6, .1)
		for key in ["bicycle_parked", "bicycle_parked_no_basket"]:
			for piece in rider.variants[key]:
				assert(piece.is_visible_in_tree() == ((style == "hello") == (key == "bicycle_parked_no_basket")))
		assert(rider.bike_front_wheel.get_child(0).rotation.x != 0)
		assert(rider.get_grip_targets(1).size() == 2)
	rider.set_mode(2)
	rider.step_vehicle(2, 3., .4, .1)
	assert(rider.ebike_rear_wheel.get_child(0).rotation.x != 0)
	for key in ["sedan_body", "sedan_executive", "sedan_hybrid", "sedan_sport", "van_body"]:
		var car = rider.Models.place(rider, key, Transform3D.IDENTITY)
		assert(car.find_children("RollingWheel*", "Node3D", true, false).size() == 4)
	print("PASS shared bikes, steering, wheels and five cars")
	quit()
