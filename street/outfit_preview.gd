extends TextureRect
const Actor = preload("street_actor.gd")
var model: Actor
var view := SubViewport.new()
var dragging := false

func _ready() -> void:
	expand_mode = EXPAND_IGNORE_SIZE
	stretch_mode = STRETCH_KEEP_ASPECT_CENTERED
	mouse_default_cursor_shape = CURSOR_HSIZE
	size_flags_vertical = SIZE_EXPAND_FILL
	view.size = Vector2i(540,930)
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	add_child(view)
	texture = view.get_texture()
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.03
	camera.position = Vector3(0,0.89,4)
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("#e0e5ff")
	camera.environment.ambient_light_energy = 0.56
	view.add_child(camera)
	for angle in [Vector3(-30,-35,0),Vector3(-28,130,0)]:
		var lamp := DirectionalLight3D.new()
		lamp.rotation_degrees = angle
		lamp.light_energy = 1.03 if angle.y<0 else 0.92
		lamp.light_color = Color("#fff3dc")
		view.add_child(lamp)
	model = Actor.new()
	view.add_child(model)
	model.rotation.y = -0.24
	visibility_changed.connect(_update_visibility)
	_update_visibility()

func _update_visibility() -> void:
	dragging = false
	set_process(is_visible_in_tree())
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if is_visible_in_tree() else SubViewport.UPDATE_DISABLED

func _process(delta: float) -> void:
	model.animate(Vector2.ZERO,0,delta)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		dragging = event.pressed
	elif event is InputEventMouseMotion and dragging:
		model.rotation.y += event.relative.x*0.014
