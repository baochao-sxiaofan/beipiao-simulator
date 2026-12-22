@tool
extends RefCounted

# Procedural seamless PBR detail textures (packed R=albedo variation, G=cracks/grain, B=roughness modulation, A=grime)
# plus dedicated mottled plane-tree bark and RGBA alpha-tested foliage cluster branch cards.

static var _cache: Dictionary = {}


static func detail_for_finish(finish: int) -> ImageTexture:
	var key := "finish_%d" % finish
	if _cache.has(key):
		return _cache[key] as ImageTexture
	var tex: ImageTexture
	match finish:
		0:
			tex = _make_plaster_texture()
		1, 15:
			tex = _make_masonry_texture()
		2:
			tex = _make_paver_stone_texture()
		3:
			tex = _make_asphalt_texture()
		5, 8, 9:
			tex = _make_painted_wood_metal_texture(finish == 9)
		6:
			tex = _make_fabric_texture()
		10:
			tex = _make_granite_texture()
		_:
			tex = _make_plaster_texture()
	_cache[key] = tex
	return tex


static func bark_texture() -> ImageTexture:
	if _cache.has("bark"):
		return _cache["bark"] as ImageTexture
	var size := 256
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var n_plate := _noise(1041, FastNoiseLite.TYPE_CELLULAR, 0.035, 3)
	var n_fissure := _noise(1042, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.09, 4)
	var n_fine := _noise(1043, FastNoiseLite.TYPE_PERLIN, 0.28, 3)
	for y in range(size):
		for x in range(size):
			# Seamless torus domain via trig coords or tiled FastNoiseLite (seamless = true)
			var plate := n_plate.get_noise_2d(float(x) * 0.65, float(y) * 0.25) * 0.5 + 0.5
			var fissure := absf(n_fissure.get_noise_2d(float(x) * 1.6, float(y) * 0.35))
			var micro := n_fine.get_noise_2d(float(x), float(y)) * 0.5 + 0.5
			# Platanus (plane tree) peeling patches + vertical bark grooves
			var patch_val := smoothstep(0.32, 0.72, plate)
			var groove := smoothstep(0.04, 0.22, fissure)
			var val := clampf(lerpf(0.36, 0.88, patch_val) * groove + (micro - 0.5) * 0.14, 0.15, 0.96)
			var crack := 1.0 - groove
			var rough := clampf(lerpf(0.95, 0.74, patch_val), 0.5, 1.0)
			img.set_pixel(x, y, Color(val, crack, rough, clampf(micro, 0.0, 1.0)))
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache["bark"] = tex
	return tex


static func leaf_cluster_texture() -> ImageTexture:
	if _cache.has("leaf_cluster"):
		return _cache["leaf_cluster"] as ImageTexture
	var size := 512
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.24, 0.28, 0.18, 0.0))

	var rng := RandomNumberGenerator.new()
	rng.seed = 84215
	# Draw woody central twig + forked sub-twigs first
	_draw_segment(img, Vector2(256, 498), Vector2(252, 230), 6.5, Color(0.25, 0.22, 0.16, 1.0))
	_draw_segment(img, Vector2(252, 370), Vector2(128, 255), 4.0, Color(0.27, 0.23, 0.17, 1.0))
	_draw_segment(img, Vector2(253, 330), Vector2(382, 222), 4.0, Color(0.27, 0.23, 0.17, 1.0))
	_draw_segment(img, Vector2(252, 250), Vector2(175, 132), 3.0, Color(0.28, 0.24, 0.17, 1.0))
	_draw_segment(img, Vector2(252, 240), Vector2(335, 128), 3.0, Color(0.28, 0.24, 0.17, 1.0))

	# Stamp 86 overlapping natural lobed/ovate leaves with darker interior depth & warm sunlit tips
	var spots: Array[Vector2] = [
		Vector2(252, 255), Vector2(180, 290), Vector2(328, 275), Vector2(128, 255), Vector2(382, 222),
		Vector2(175, 145), Vector2(332, 140), Vector2(252, 125), Vector2(205, 375), Vector2(305, 365),
	]
	for li in range(96):
		var anchor: Vector2 = spots[li % spots.size()]
		var off := Vector2(rng.randf_range(-78.0, 78.0), rng.randf_range(-76.0, 68.0))
		var center := anchor + off
		if center.distance_to(Vector2(256, 252)) > 218.0:
			continue
		var angle := (center - Vector2(256, 360)).angle() + rng.randf_range(-0.68, 0.68)
		var l_len := rng.randf_range(34.0, 56.0)
		var l_wid := l_len * rng.randf_range(0.54, 0.72)
		var layer_t := float(li) / 96.0
		var shade := lerpf(0.42, 1.02, layer_t) * rng.randf_range(0.86, 1.10)
		var base_col := Color(
			clampf(0.46 * shade, 0.0, 1.0),
			clampf(0.54 * shade, 0.0, 1.0),
			clampf(0.36 * shade, 0.0, 1.0),
			1.0
		)
		var tip_col := Color(
			clampf(0.64 * shade, 0.0, 1.0),
			clampf(0.68 * shade, 0.0, 1.0),
			clampf(0.42 * shade, 0.0, 1.0),
			1.0
		)
		_stamp_leaf(img, center, angle, l_len, l_wid, base_col, tip_col)

	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache["leaf_cluster"] = tex
	return tex


static func _stamp_leaf(img: Image, center: Vector2, angle: float, length: float, width: float,
		base_col: Color, tip_col: Color) -> void:
	var dir := Vector2(cos(angle), sin(angle))
	var perp := Vector2(-dir.y, dir.x)
	var r := ceili(maxf(length, width) * 0.72)
	var min_x := maxi(1, int(center.x) - r)
	var max_x := mini(img.get_width() - 2, int(center.x) + r)
	var min_y := maxi(1, int(center.y) - r)
	var max_y := mini(img.get_height() - 2, int(center.y) + r)
	for py in range(min_y, max_y + 1):
		for px in range(min_x, max_x + 1):
			var d := Vector2(float(px), float(py)) - center
			var u := d.dot(dir) / (length * 0.5)   # -1 .. +1
			var v := d.dot(perp) / (width * 0.5)   # -1 .. +1
			if u < -1.0 or u > 1.0:
				continue
			# Pointed ovate plane/ash leaf silhouette with gentle serrated edge wave
			var env := sin((u * 0.5 + 0.5) * PI)
			env *= lerpf(1.08, 0.72, smoothstep(0.15, 0.98, u))
			var serration := 1.0 + sin((u + 1.0) * 14.0) * 0.08
			var w_limit := env * serration
			if absf(v) <= w_limit and w_limit > 0.03:
				var vein := exp(-absf(v) * 9.0) * 0.14
				var t := clampf(u * 0.5 + 0.5, 0.0, 1.0)
				var col := base_col.lerp(tip_col, t)
				col.r = clampf(col.r + vein, 0.0, 1.0)
				col.g = clampf(col.g + vein * 1.1, 0.0, 1.0)
				col.b = clampf(col.b + vein * 0.7, 0.0, 1.0)
				col.a = 1.0
				img.set_pixel(px, py, col)


static func _draw_segment(img: Image, a: Vector2, b: Vector2, radius: float, col: Color) -> void:
	var min_x := maxi(0, int(minf(a.x, b.x) - radius - 1.0))
	var max_x := mini(img.get_width() - 1, int(maxf(a.x, b.x) + radius + 1.0))
	var min_y := maxi(0, int(minf(a.y, b.y) - radius - 1.0))
	var max_y := mini(img.get_height() - 1, int(maxf(a.y, b.y) + radius + 1.0))
	var ab := b - a
	var len_sq := maxf(ab.length_squared(), 0.001)
	for py in range(min_y, max_y + 1):
		for px in range(min_x, max_x + 1):
			var p := Vector2(float(px), float(py))
			var t := clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
			if p.distance_to(a + ab * t) <= radius:
				img.set_pixel(px, py, col)


static func _noise(seed_val: int, noise_type: FastNoiseLite.NoiseType, freq: float, octaves: int) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = seed_val
	n.noise_type = noise_type
	n.frequency = freq
	n.fractal_octaves = octaves
	return n


static func _periodic_noise(n: FastNoiseLite, x: int, y: int, size: int, scale: float) -> float:
	# Blend 4-corner wrap for seamless 2D tiling across boundaries.
	var fx := float(x) / float(size)
	var fy := float(y) / float(size)
	var s := scale
	var n00 := n.get_noise_2d(fx * s, fy * s)
	var n10 := n.get_noise_2d((fx - 1.0) * s, fy * s)
	var n01 := n.get_noise_2d(fx * s, (fy - 1.0) * s)
	var n11 := n.get_noise_2d((fx - 1.0) * s, (fy - 1.0) * s)
	var ix := lerpf(n00, n10, fx)
	var iy := lerpf(n01, n11, fx)
	return lerpf(ix, iy, fy) * 0.5 + 0.5


static func _make_plaster_texture() -> ImageTexture:
	var size := 256
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var n_macro := _noise(2101, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.045, 4)
	var n_fine := _noise(2102, FastNoiseLite.TYPE_PERLIN, 0.19, 3)
	var n_crack := _noise(2103, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.11, 3)
	for y in range(size):
		for x in range(size):
			var macro := _periodic_noise(n_macro, x, y, size, 128.0)
			var fine := _periodic_noise(n_fine, x, y, size, 128.0)
			var crack_v := absf(_periodic_noise(n_crack, x, y, size, 128.0) - 0.5) * 2.0
			var crack := 1.0 - smoothstep(0.015, 0.065, crack_v)
			# Vertical rainwater stain streak
			var streak := _periodic_noise(n_macro, x, y / 4, size, 96.0)
			var val := clampf(0.48 + (macro - 0.5) * 0.24 + (fine - 0.5) * 0.18 - crack * 0.18, 0.12, 0.94)
			var rough := clampf(0.72 + (fine - 0.5) * 0.25 + crack * 0.2, 0.2, 1.0)
			img.set_pixel(x, y, Color(val, clampf(fine * 0.75 + crack * 0.25, 0.0, 1.0), rough, streak))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func _make_masonry_texture() -> ImageTexture:
	var size := 256
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var n_grain := _noise(2201, FastNoiseLite.TYPE_PERLIN, 0.24, 3)
	var n_stain := _noise(2202, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.06, 3)
	for y in range(size):
		for x in range(size):
			var fine := _periodic_noise(n_grain, x, y, size, 128.0)
			var blotch := _periodic_noise(n_stain, x, y, size, 128.0)
			var val := clampf(0.50 + (fine - 0.5) * 0.22 + (blotch - 0.5) * 0.20, 0.15, 0.92)
			var rough := clampf(0.45 + (1.0 - blotch) * 0.35 + (fine - 0.5) * 0.15, 0.15, 0.98)
			img.set_pixel(x, y, Color(val, fine, rough, blotch))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func _make_paver_stone_texture() -> ImageTexture:
	var size := 256
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var n_speck := _noise(2301, FastNoiseLite.TYPE_PERLIN, 0.38, 3)
	var n_wear := _noise(2302, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.055, 4)
	for y in range(size):
		for x in range(size):
			var speck := _periodic_noise(n_speck, x, y, size, 128.0)
			var wear := _periodic_noise(n_wear, x, y, size, 128.0)
			var val := clampf(0.49 + (speck - 0.5) * 0.26 + (wear - 0.5) * 0.18, 0.14, 0.92)
			var rough := clampf(0.68 + (speck - 0.5) * 0.22 - (wear - 0.5) * 0.16, 0.25, 0.98)
			img.set_pixel(x, y, Color(val, speck, rough, wear))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func _make_asphalt_texture() -> ImageTexture:
	var size := 256
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2400
	var n_tar := _noise(2401, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.05, 4)
	var n_crack := _noise(2402, FastNoiseLite.TYPE_CELLULAR, 0.08, 2)
	for y in range(size):
		for x in range(size):
			var grit := rng.randf()
			var tar := _periodic_noise(n_tar, x, y, size, 128.0)
			var seam := absf(_periodic_noise(n_crack, x, y, size, 128.0) - 0.5)
			var micro_crack := 1.0 - smoothstep(0.01, 0.05, seam)
			var val := clampf(0.44 + (grit - 0.5) * 0.30 + (tar - 0.5) * 0.20 - micro_crack * 0.22, 0.10, 0.90)
			var bump := clampf(0.5 + (grit - 0.5) * 0.45 - micro_crack * 0.35, 0.0, 1.0)
			var rough := clampf(0.84 - (1.0 - tar) * 0.28 + (grit - 0.5) * 0.15, 0.35, 1.0)
			img.set_pixel(x, y, Color(val, bump, rough, tar))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func _make_painted_wood_metal_texture(brushed: bool) -> ImageTexture:
	var size := 256
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var n_grain := _noise(2501, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.12, 3)
	var n_speck := _noise(2502, FastNoiseLite.TYPE_PERLIN, 0.30, 2)
	for y in range(size):
		for x in range(size):
			var gx := float(x) * (0.18 if brushed else 0.30)
			var gy := float(y) * (1.80 if brushed else 0.95)
			var fiber := n_grain.get_noise_2d(gx, gy) * 0.5 + 0.5
			var chip := _periodic_noise(n_speck, x, y, size, 128.0)
			var val := clampf(0.50 + (fiber - 0.5) * 0.20 + (chip - 0.5) * 0.10, 0.20, 0.88)
			var rough := clampf(0.52 + (fiber - 0.5) * 0.25, 0.18, 0.95)
			img.set_pixel(x, y, Color(val, fiber, rough, chip))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func _make_fabric_texture() -> ImageTexture:
	var size := 256
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var n_fold := _noise(2601, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.08, 3)
	for y in range(size):
		for x in range(size):
			var wx := sin(float(x) * TAU / 4.0) * 0.5 + 0.5
			var wy := sin(float(y) * TAU / 4.0) * 0.5 + 0.5
			var weave := wx * 0.55 + wy * 0.45
			var fold := _periodic_noise(n_fold, x, y, size, 128.0)
			var val := clampf(0.50 + (weave - 0.5) * 0.14 + (fold - 0.5) * 0.16, 0.20, 0.85)
			img.set_pixel(x, y, Color(val, weave, 0.88, fold))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func _make_granite_texture() -> ImageTexture:
	var size := 256
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2700
	var n_vein := _noise(2701, FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.06, 3)
	for y in range(size):
		for x in range(size):
			var fleck := rng.randf()
			var vein := _periodic_noise(n_vein, x, y, size, 128.0)
			var val := clampf(0.49 + (fleck - 0.5) * 0.26 + (vein - 0.5) * 0.22, 0.15, 0.92)
			var rough := clampf(0.48 + (fleck - 0.5) * 0.20, 0.20, 0.90)
			img.set_pixel(x, y, Color(val, fleck, rough, vein))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func sign_texture(sign_id: String) -> Texture2D:
	var key := "sign_%s" % sign_id
	if not _cache.has(key):
		_cache[key] = _load_png_texture("res://street/textures/signs/%s_albedo.png" % sign_id)
	return _cache[key] as Texture2D


static func sign_emission_texture(sign_id: String) -> Texture2D:
	var key := "sign_emit_%s" % sign_id
	if not _cache.has(key):
		_cache[key] = _load_png_texture("res://street/textures/signs/%s_emit.png" % sign_id)
	return _cache[key] as Texture2D


static func _load_png_texture(res_path: String) -> Texture2D:
	var global_path := ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(global_path):
		var img := Image.load_from_file(global_path)
		if img != null and not img.is_empty():
			img.generate_mipmaps()
			return ImageTexture.create_from_image(img)
	if ResourceLoader.exists(res_path):
		var res := ResourceLoader.load(res_path)
		if res is Texture2D:
			return res
	return null


static func wheeled_bin_emblem_texture() -> ImageTexture:
	if _cache.has("wheeled_bin_emblem"):
		return _cache["wheeled_bin_emblem"] as ImageTexture
	var size := 128
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(1.0, 1.0, 1.0, 0.0))
	var white := Color(0.96, 0.97, 0.95, 0.96)
	var c := Vector2(64.0, 64.0)
	# Crisp circular white ring frame matching municipal 240L bin logo
	for y in range(size):
		for x in range(size):
			var d := Vector2(float(x), float(y)).distance_to(c)
			if absf(d - 56.0) <= 2.4:
				img.set_pixel(x, y, white)
			elif Vector2(float(x), float(y)).distance_to(Vector2(78.0, 36.0)) <= 6.2:
				img.set_pixel(x, y, white)
	# Stylized person tossing litter into latticed basket
	_draw_segment(img, Vector2(78.0, 48.0), Vector2(78.0, 74.0), 4.6, white)
	_draw_segment(img, Vector2(75.0, 72.0), Vector2(67.0, 96.0), 3.4, white)
	_draw_segment(img, Vector2(81.0, 72.0), Vector2(90.0, 96.0), 3.4, white)
	_draw_segment(img, Vector2(76.0, 52.0), Vector2(54.0, 49.0), 2.8, white)
	_draw_segment(img, Vector2(82.0, 52.0), Vector2(88.0, 72.0), 2.6, white)
	# Lattice trash basket on left + falling scrap
	_draw_segment(img, Vector2(31.0, 64.0), Vector2(53.0, 64.0), 1.8, white)
	_draw_segment(img, Vector2(34.0, 95.0), Vector2(50.0, 95.0), 1.8, white)
	_draw_segment(img, Vector2(31.0, 64.0), Vector2(34.0, 95.0), 1.6, white)
	_draw_segment(img, Vector2(53.0, 64.0), Vector2(50.0, 95.0), 1.6, white)
	for rx: float in [37.0, 42.0, 47.0]:
		_draw_segment(img, Vector2(rx, 66.0), Vector2(lerpf(35.0, 49.0, (rx - 31.0) / 22.0), 94.0), 0.9, white)
	for ry: float in [72.0, 80.0, 88.0]:
		_draw_segment(img, Vector2(33.0, ry), Vector2(51.0, ry), 0.9, white)
	_draw_segment(img, Vector2(44.0, 52.0), Vector2(49.0, 55.0), 2.2, white)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache["wheeled_bin_emblem"] = tex
	return tex
