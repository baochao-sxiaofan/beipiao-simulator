extends RefCounted

# MAN_3 is one continuous skinned surface. Keep the original bind indices,
# including the shared vertices at the waist, wrists and ankles.
const Fabric = preload("player_fabric.gdshader")
const SLOTS = ["上衣","裤子","鞋子"]
const DEFAULTS = ["","旧长裤","旧皮鞋"]
const STYLES = ["original","tee","jacket","knit","coat","shirt","taper","wide","trainer","boot",
	"suit","puffer","long_down","shell","hoodie","wool","polo","denim","jogger","slacks","oxford"]
const Shell = preload("garment_shell.gd")
const PRINTS = ["","letters","peak","stripe","check"]
static var prints := {}
static func _print_map(pattern: String) -> ImageTexture:
	if prints.has(pattern): return prints[pattern]
	var graphic := ""
	if pattern=="letters":
		# Original varsity lettering, NORTH.
		graphic = '<path d="M9 76V21L46 76V21 M66 21H102V76H66Z M124 76V21H160V48H124L161 76 M177 21H217M197 21V76 M234 21V76M272 21V76M234 48H272" stroke="#25344c" stroke-width="10" fill="none"/><path d="M52 94Q140 79 228 94" stroke="#af493c" stroke-width="5" fill="none"/>'
	elif pattern=="peak":
		graphic = '<circle cx="176" cy="32" r="27" fill="#e47644"/><path fill="#f3e7ce" d="M6 91L91 31L106 42L145 5L209 63L221 49L276 91H249L221 62L212 79L145 25L140 47L124 44L83 82L90 50Z"/><path stroke="#91b8c9" fill="none" stroke-width="4" d="M68 90L144 55L205 91M94 91L144 71L177 91"/>'
	var image := Image.new()
	image.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="282" height="104">'+graphic+'</svg>',2.)
	image.fix_alpha_edges()
	image.generate_mipmaps()
	prints[pattern] = ImageTexture.create_from_image(image)
	return prints[pattern]
static var patterns := {}
static var fabrics := {}
static var fibers: ImageTexture

# Shared, mip-filtered fiber variation. Sampling in bind space keeps it
# attached to the fabric as the skeleton moves.
static func _fiber_map() -> ImageTexture:
	if fibers == null:
		var rng := RandomNumberGenerator.new()
		rng.seed = 8157
		var noise := PackedByteArray()
		noise.resize(256*256)
		for i in noise.size(): noise[i] = rng.randi() & 255
		var img := Image.create_from_data(256,256,false,Image.FORMAT_R8,noise)
		img.generate_mipmaps()
		fibers = ImageTexture.create_from_image(img)
	return fibers

var parts := {}
var base: ShaderMaterial
var original_cloth: ShaderMaterial

func attach(actor: Node3D) -> void:
	if actor==null or not parts.is_empty(): return
	var body := actor.find_child("H_DDS_HighRes",true,false) as MeshInstance3D
	if body == null: return
	base = body.get_surface_override_material(0)
	# Enable the existing woven finish only on the original shirt and pants.
	original_cloth = base.duplicate() as ShaderMaterial
	original_cloth.set_shader_parameter("garment_weave",true)
	if patterns.is_empty(): _split(body.mesh.surface_get_arrays(0))
	body.mesh = patterns.skin
	body.set_surface_override_material(0,base)
	for slot in SLOTS:
		var piece := MeshInstance3D.new()
		piece.name = slot
		piece.skin = body.skin
		piece.skeleton = body.skeleton
		piece.layers = body.layers
		piece.extra_cull_margin = body.extra_cull_margin
		piece.material_overlay = body.material_overlay
		body.get_parent().add_child(piece)
		piece.transform = body.transform
		parts[slot] = piece
		change(slot,{})

func _split(source: Array) -> void:
	var groups := {"skin":[],"上衣":[],"裤子":[],"鞋子":[]}
	var indices: PackedInt32Array = source[Mesh.ARRAY_INDEX]
	var points: PackedVector3Array = source[Mesh.ARRAY_VERTEX]
	# Ease the jaw into the neck and reduce ear flare without shifting
	# the sockets relative to the two separately skinned eyes.
	for i in points.size():
		var p := points[i]
		if p.y<1.55 or absf(p.x)>.102: continue
		var jaw := smoothstep(1.55,1.59,p.y)*(1-smoothstep(1.59,1.657,p.y))
		p.x *= 1.0-.066*jaw
		p.x -= signf(p.x)*.005*smoothstep(.072,.094,absf(p.x))*(1-smoothstep(1.68,1.71,p.y))
		p.z += .004*jaw*smoothstep(.10,.147,p.z)
		points[i] = p
	source[Mesh.ARRAY_VERTEX] = points
	var uv: PackedVector2Array = source[Mesh.ARRAY_TEX_UV]
	for i in range(0,indices.size(),3):
		var a := indices[i]
		var p := (points[a]+points[indices[i+1]]+points[indices[i+2]])/3.0
		var key := "skin"
		if p.y < .13 and uv[a].x>.77:
			key = "鞋子"
		elif p.y < 1.066:
			key = "裤子"
		# Keep the exposed forearm and hand on the same skin material.
		elif absf(p.x)<.406 and p.y<1.555 and (p.y<1.50 or absf(p.x)>.095 or uv[a].x>.89):
			key = "上衣"
		groups[key].append_array([a,indices[i+1],indices[i+2]])
	for key in groups:
		# Compact the vertex buffer as well, so each bone transform runs only
		# on the vertices retained by this piece.
		var remap := {}
		var order := PackedInt32Array()
		for old in groups[key]:
			if not remap.has(old): remap[old] = remap.size()
			order.append(remap[old])
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		for attr in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_TEX_UV2,Mesh.ARRAY_BONES,Mesh.ARRAY_WEIGHTS]:
			if source[attr]==null: continue
			var field = source[attr].slice(0,0)
			var stride := 4 if attr in [Mesh.ARRAY_BONES,Mesh.ARRAY_WEIGHTS] else 1
			for old in remap:
				for j in stride: field.append(source[attr][old*stride+j])
			arrays[attr] = field
		arrays[Mesh.ARRAY_INDEX] = order
		patterns[key] = _mesh(arrays)

func _mesh(arrays: Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

func change(slot: String, spec: Dictionary) -> void:
	if not parts.has(slot): return
	var part: MeshInstance3D = parts[slot]
	var style: String = spec.get("style","original")
	if style=="original":
		if slot=="裤子" and not patterns.has("straight"):
			patterns.straight = _cut(slot,"straight")
		part.mesh = patterns.straight if slot=="裤子" else patterns[slot]
		part.set_surface_override_material(0,base if slot=="鞋子" else original_cloth)
		return
	if not patterns.has(style):
		patterns[style] = _cut(slot,style)
	part.mesh = patterns[style]
	var pattern: String = spec.get("pattern","")
	var key := [style,spec.color,pattern]
	if not fabrics.has(key):
		var material := ShaderMaterial.new()
		material.shader = Fabric
		material.set_shader_parameter("fibers",_fiber_map())
		material.set_shader_parameter("avatar_albedo",base.get_shader_parameter("avatar_albedo"))
		material.set_shader_parameter("avatar_shirt",Color(spec.color))
		material.set_shader_parameter("cut",STYLES.find("jacket" if style=="work_vest" else style))
		material.set_shader_parameter("pattern",PRINTS.find(pattern))
		if pattern in ["letters","peak"]:
			material.set_shader_parameter("graphic",_print_map(pattern))
		fabrics[key] = material
	var fabric: ShaderMaterial = fabrics[key]
	part.set_surface_override_material(0,fabric)
	if part.mesh.get_surface_count()>1: part.set_surface_override_material(1,fabric)

func _cut(slot: String, style: String) -> ArrayMesh:
	var arrays: Array = patterns[slot].surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var rest := PackedVector2Array()
	var data := PackedColorArray()
	for i in points.size():
		var p := points[i]
		var x := absf(p.x)
		rest.append(Vector2(p.x,p.y))
		data.append(Color(p.z+.5,0,0))
		match slot:
			"上衣":
				# Keep the underlayer below the new skinned shell.
				var arm := smoothstep(.17,.245,x)
				var radial := Vector3(0,p.y-1.476,p.z+.005)
				p -= radial*arm*.24*(1-smoothstep(.31,.36,x))
				p -= Vector3(p.x,0,p.z-.03).normalized()*.013*(1-arm)*smoothstep(1.09,1.16,p.y)*(1-smoothstep(1.41,1.53,p.y))
			"裤子":
				var leg := Vector3(p.x-signf(p.x)*.085,0,p.z-.02)
				var width: float = {"wide":.14,"straight":-.205,"taper":-.34,"denim":-.26,"jogger":-.13,"slacks":-.115}[style]
				p += leg*width*(1-smoothstep(.18,.87,p.y))
				if style=="jogger":
					p -= leg*.33*(1.-smoothstep(.147,.196,p.y))
					p += leg*.084*smoothstep(.15,.18,p.y)*(1.-smoothstep(.18,.28,p.y))
					p.y += .024*(1.-smoothstep(.14,.25,p.y))
				if style=="slacks":
					p.y += .021*(1.-smoothstep(.16,.32,p.y))
					p.z += .009*exp(-pow(leg.x/.016,2))*smoothstep(.04,.10,p.z)
				if style=="straight":
					p.y += .024*(1-smoothstep(.16,.36,p.y))
					p.z -= .009*smoothstep(.56,.83,p.y)*(1-smoothstep(.92,1.02,p.y))*smoothstep(.045,.14,p.z)
			"鞋子":
				if style=="oxford":
					p.y *= 1.1
					p.x -= (p.x-signf(p.x)*.079)*.17*smoothstep(.12,.26,p.z)
					p.z += .028*smoothstep(.13,.26,p.z)
				else: p.x += (p.x-signf(p.x)*.079)*.09
				p.z += smoothstep(.12,.26,p.z)*(.018 if style=="boot" else -.012)
				p.y *= 1.0+(.42 if style=="boot" else .15)*(1-smoothstep(.05,.19,p.z))
		points[i] = p
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV2] = rest
	arrays[Mesh.ARRAY_COLOR] = data
	var mesh := _mesh(arrays)
	if slot=="上衣": Shell.new().build(mesh,style)
	return mesh
