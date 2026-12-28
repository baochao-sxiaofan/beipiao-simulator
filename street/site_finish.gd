extends RefCounted

const ROOT := "res://street/textures/site/"

static func maps(mat: ShaderMaterial, scan: String, prefix := "") -> void:
	var suffixes := {"color_map":"Diffuse","normals":"nor_gl","arm":"arm"}
	for key in suffixes:
		var suffix: String = suffixes[key]
		mat.set_shader_parameter(prefix+key,load(ROOT+scan+"_"+suffix+".jpg"))

static func surface(scan: String, color: Color, size: float, avg: float, metal := 0., chroma := .23) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("site_finish.gdshader")
	maps(mat,scan)
	mat.set_shader_parameter("span",size)
	mat.set_shader_parameter("average",avg)
	mat.set_shader_parameter("metal",metal)
	mat.set_shader_parameter("chroma",chroma)
	mat.set_shader_parameter("wear",1. if scan=="green_metal_rust" else 0.)
	mat.set_shader_parameter("tint",color)
	return mat

static func steel(color: Color, size := 1., metal := .35) -> ShaderMaterial:
	return surface("green_metal_rust",color,size,.062,metal,.09)

static func yard(key: String, color: Color) -> ShaderMaterial:
	match key:
		"slab": return surface("wood_textured_concrete",color,1.8,.129)
		"lime","grey","mud","dust": return surface("dirty_concrete",color,1.35,.25)
		"clay","fired","brick": return surface("concrete_debris",color,.79,.257)
		"sand","soil": return surface("gravelly_sand",color,2.48,.179)
		"iron","zinc","rust": return steel(color,.85,.67)
		"blue","pot","ochre","orange","red": return steel(color,1.27,.21)
	return null

static func ground(origin: Vector3) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("site_ground.gdshader")
	mat.set_shader_parameter("origin",Vector2(origin.x,origin.z))
	maps(mat,"dirt_floor","soil_")
	maps(mat,"muddy_tracks","rut_")
	maps(mat,"concrete_debris","fill_")
	maps(mat,"dirty_concrete","road_")
	return mat
