extends Node2D

const Building = preload("res://scripts/building.gd")
const PlayerArt = preload("res://scripts/player.gd")
const Hud = preload("res://scripts/hud.gd")
const IsoProjection = preload("res://scripts/projection.gd")
const Town = preload("res://scripts/town_layout.gd")


const WALKABLE := Town.BOUNDS
const SPAWN := Vector2(13.25, 20.90)
const WALK_SPEED := 3.8
const BODY_RADIUS := 0.22
const AVATAR_HEIGHT := 69.0

@onready var player := $Player as PlayerArt
@onready var hud := $HUD as Hud

var buildings: Array[Building] = []
var world_position := SPAWN


func _ready() -> void:
	var map_footprints: Array[Rect2] = []
	for child in $Buildings.get_children():
		var building := child as Building
		if building != null:
			buildings.append(building)
			if building.footprint.get_area() > 1.0:
				map_footprints.append(building.footprint)
	hud.town_map.set_buildings(map_footprints)
	player.facing = 1.0
	player.pose(world_position, Vector2.ZERO, 0.0, 0.0)
	_update_depth()
	hud.town_map.set_player_position(world_position)


func _physics_process(delta: float) -> void:
	var input := _movement_input()
	var before := world_position
	if input != Vector2.ZERO:
		_walk(IsoProjection.world_direction(input) * WALK_SPEED * delta)
	if before != world_position or player.moving:
		player.pose(world_position, input, before.distance_to(world_position) / delta, delta)
		_update_depth()
		hud.town_map.set_player_position(world_position)


func _movement_input() -> Vector2:
	var left := Input.is_physical_key_pressed(KEY_A) or Input.is_action_pressed("ui_left")
	var right := Input.is_physical_key_pressed(KEY_D) or Input.is_action_pressed("ui_right")
	var up := Input.is_physical_key_pressed(KEY_W) or Input.is_action_pressed("ui_up")
	var down := Input.is_physical_key_pressed(KEY_S) or Input.is_action_pressed("ui_down")
	return Vector2(int(right) - int(left), int(down) - int(up)).normalized()


func _walk(motion: Vector2) -> void:
	var steps := maxi(1, ceili(motion.length() / 0.12))
	var step := motion / float(steps)
	for i in range(steps):
		var next_x := world_position + Vector2(step.x, 0.0)
		if _can_stand(next_x):
			world_position = next_x
		var next_z := world_position + Vector2(0.0, step.y)
		if _can_stand(next_z):
			world_position = next_z


func _can_stand(at: Vector2) -> bool:
	if not WALKABLE.grow(-BODY_RADIUS).has_point(at):
		return false
	for building in buildings:
		var footprint := building.footprint
		var closest := at.clamp(footprint.position, footprint.end)
		if at.distance_squared_to(closest) < BODY_RADIUS * BODY_RADIUS:
			return false
	return true


func _update_depth() -> void:
	var lower := 0
	var upper := RenderingServer.CANVAS_ITEM_Z_MAX
	var foot := player.position
	for building in buildings:
		var box := building.footprint
		var left := IsoProjection.on_screen(Vector2(box.position.x, box.end.y)).x - 28.0
		var right := IsoProjection.on_screen(Vector2(box.end.x, box.position.y)).x + 28.0
		var top := IsoProjection.on_screen(box.position, building.wall_height).y - 24.0
		var bottom := IsoProjection.on_screen(box.end).y + 10.0
		if foot.x < left or foot.x > right or foot.y < top or foot.y - AVATAR_HEIGHT > bottom:
			continue
		var in_front := world_position.x >= box.end.x or world_position.y >= box.end.y
		if in_front:
			lower = maxi(lower, building.z_index + 1)
		else:
			upper = mini(upper, building.z_index - 1)
	player.z_index = mini(lower, upper)
