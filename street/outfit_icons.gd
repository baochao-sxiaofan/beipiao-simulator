extends Node

const Actor = preload("street_actor.gd")
const Icons = preload("player_icons.gd")
const CAPTURE_SIZE := 224
const ICON_SIZE := 160

signal rendered_all

var view := SubViewport.new()
var camera := Camera3D.new()
var model: Actor
var cache: Dictionary[String, ImageTexture] = {}
var icon_materials: Dictionary = {}
var queue: Array[Dictionary] = []
var rendering := false
var studio_ready := false


func _ready() -> void:
	view.size = Vector2i(CAPTURE_SIZE, CAPTURE_SIZE)
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(view)

	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 0.05
	camera.far = 20.0
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("#e8ecff")
	camera.environment.ambient_light_energy = 0.68
	view.add_child(camera)

	for setup in [
		[Vector3(-28, -32, 0), 1.12, Color("#fff5e2")],
		[Vector3(-24, 132, 0), 0.96, Color("#eef2ff")],
	]:
		var lamp := DirectionalLight3D.new()
		lamp.rotation_degrees = setup[0]
		lamp.light_energy = setup[1]
		lamp.light_color = setup[2]
		view.add_child(lamp)

	model = Actor.new()
	model.wears_backpack = false
	model.player_rig = true
	view.add_child(model)
	model.idle_phase = 0.0
	model.reset_pose()
	_isolate_clothing_nodes()
	studio_ready = true
	if not queue.is_empty():
		_drain.call_deferred()


func _isolate_clothing_nodes() -> void:
	if model == null or model.avatar == null:
		return
	var clothing_nodes := model.clothing.parts.values()
	for node in model.avatar.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if mesh_node != null and mesh_node not in clothing_nodes:
			mesh_node.visible = false
	for slot in model.clothing.parts:
		var part: MeshInstance3D = model.clothing.parts[slot]
		part.material_overlay = null
		part.visible = false


func icon_for(slot: String, spec: Dictionary) -> Texture2D:
	var style: String = str(spec.get("style", "original"))
	var color: String = str(spec.get("color", ""))
	var key := "%s|%s|%s|%s" % [slot, style, color,spec.get("pattern","")]
	if cache.has(key):
		return cache[key]
	var tex := _fallback_texture(slot, spec)
	cache[key] = tex
	queue.append({"slot": slot, "spec": spec.duplicate(), "tex": tex})
	if studio_ready and not rendering and is_inside_tree():
		_drain.call_deferred()
	return tex


func prewarm(entries: Array) -> void:
	for entry in entries:
		icon_for(String(entry[0]), entry[1])


func is_busy() -> bool:
	return rendering or not queue.is_empty()


func wait_idle() -> void:
	if not is_busy():
		return
	await rendered_all


func _fallback_texture(slot: String, spec: Dictionary) -> ImageTexture:
	var kind: String = "outfit" if slot == "上衣" else slot
	if spec.get("style", "") in ["jacket", "knit", "boot"]:
		kind = String(spec.style)
	var svg_tex := Icons.icon(kind, 0, String(spec.get("color", "#7e6554")))
	var img := svg_tex.get_image()
	if img != null and not img.is_empty():
		return ImageTexture.create_from_image(img)
	return ImageTexture.create_from_image(Image.create_empty(4, 4, false, Image.FORMAT_RGBA8))


func _drain() -> void:
	if rendering or not is_inside_tree():
		return
	rendering = true
	await get_tree().process_frame
	while not queue.is_empty() and is_inside_tree():
		var job: Dictionary = queue.pop_front()
		if model == null or model.avatar == null:
			break
		_prepare_shot(String(job.slot), job.spec)
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		if not is_inside_tree():
			break
		var img := view.get_texture().get_image()
		if img != null and not img.is_empty():
			var fitted := _fit_square(img, ICON_SIZE)
			if fitted != null:
				(job.tex as ImageTexture).set_image(fitted)
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	rendering = false
	rendered_all.emit()


func _prepare_shot(slot: String, spec: Dictionary) -> void:
	model.equip_piece(slot, spec)
	for key in model.clothing.parts:
		var part: MeshInstance3D = model.clothing.parts[key]
		part.visible = (key == slot)
		part.material_overlay = null
		if key == "上衣":
			for surf in part.mesh.get_surface_count():
				var base_mat := part.get_surface_override_material(surf) as ShaderMaterial
				if base_mat != null:
					if not icon_materials.has(base_mat):
						var copy := base_mat.duplicate() as ShaderMaterial
						copy.set_shader_parameter("hide_skin", 1.0)
						icon_materials[base_mat] = copy
					part.set_surface_override_material(surf, icon_materials[base_mat])
	var style: String = str(spec.get("style", "original"))
	match slot:
		"上衣":
			model.rotation = Vector3(0.0, -0.20, 0.0)
			if style in ["coat","long_down"]:
				camera.size = 1.06
				camera.position = Vector3(0.0, 1.09, 3.6)
				camera.look_at(Vector3(0.0, 1.09, 0.0), Vector3.UP)
			else:
				camera.size = 0.87
				camera.position = Vector3(0.0, 1.22, 3.6)
				camera.look_at(Vector3(0.0, 1.22, 0.0), Vector3.UP)
		"裤子":
			model.rotation = Vector3(0.0, -0.20, 0.0)
			camera.size = 1.06
			camera.position = Vector3(0.0, 0.60, 3.6)
			camera.look_at(Vector3(0.0, 0.60, 0.0), Vector3.UP)
		"鞋子":
			model.rotation = Vector3(0.0, -0.56, 0.0)
			camera.size = 0.44
			camera.position = Vector3(0.0, 0.36, 1.15)
			camera.look_at(Vector3(0.0, 0.075, 0.05), Vector3.UP)


func _fit_square(src: Image, out_size: int) -> Image:
	var used := src.get_used_rect()
	if used.size.x <= 2 or used.size.y <= 2:
		return null
	var cropped := src.get_region(used)
	var inner := float(out_size) * 0.88
	var scale := inner / float(maxi(cropped.get_width(), cropped.get_height()))
	var target_w := maxi(1, int(round(float(cropped.get_width()) * scale)))
	var target_h := maxi(1, int(round(float(cropped.get_height()) * scale)))
	cropped.resize(target_w, target_h, Image.INTERPOLATE_LANCZOS)
	var canvas := Image.create_empty(out_size, out_size, false, Image.FORMAT_RGBA8)
	var offset := Vector2i((out_size - target_w) / 2, (out_size - target_h) / 2)
	canvas.blit_rect(cropped, Rect2i(Vector2i.ZERO, Vector2i(target_w, target_h)), offset)
	return canvas
