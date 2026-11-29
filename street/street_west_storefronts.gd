@tool
extends "res://street/street_scooter.gd"
## Realistic interior + signage kit for the West District vocational-school L-building
## (school lobby, gym and bookstore). street_west_district.gd extends this file.

const Layout = preload("res://street/street_layout.gd")
const Glazing = preload("res://street/shop_glazing.gdshader")

const F1_TOP := 4.08
const STOREY := 3.12
const F2_TOP := F1_TOP + STOREY
const F3_TOP := F2_TOP + STOREY
const F4_TOP := F3_TOP + STOREY
const PARAPET_TOP := F4_TOP + 0.78

const BOOK_TONES := [
	["Ivory", "#ece5d3"], ["Cream", "#dccfb0"], ["Navy", "#2e3b58"], ["Oxblood", "#7a302b"],
	["Mustard", "#c39a45"], ["Sage", "#86977a"], ["Ink", "#2b2b2e"], ["Slate", "#68717a"],
	["Teal", "#2f6668"], ["Rust", "#ad5a36"], ["Sky", "#93b1c2"], ["Blush", "#c9a096"],
	["Olive", "#5d6140"], ["Plum", "#5b3d52"], ["Kraft", "#b39a76"], ["Coral", "#cf735d"],
	["White", "#f1eee6"], ["Forest", "#33503f"],
]

var random := RandomNumberGenerator.new()
var paint: Dictionary = {}
var wd: Dictionary = {}
var bold_font: Font
var book_rng := RandomNumberGenerator.new()
var _book_tones: Array[String] = []


# ==============================================================================
# BOOK / SHELF KIT — thin individual spines, face-out covers, same-title piles
# ==============================================================================
func book_tones() -> Array[String]:
	if _book_tones.is_empty():
		book_rng.seed = 90127
		for t in BOOK_TONES:
			_book_tones.append(ink("WdBook" + String(t[0]), Color(String(t[1])), 0, 0.15))
	return _book_tones


func _shelf_basis(along: Vector3) -> Basis:
	# x = run direction, y = up, z = outward facing (along × up)
	return Basis(along, Vector3.UP, along.cross(Vector3.UP))


## Standing spines from `o` (front edge of the shelf top) running `along`; spines face along×UP.
func book_row(o: Vector3, along: Vector3, length: float, max_h: float, max_d: float, density: float = 1.0) -> void:
	var tones := book_tones()
	var label := ink("WdBookSpineLabel", Color("#e9dfc4"), 0, 0.12)
	var foil := ink("WdBookSpineFoil", Color("#c8a660"), 9, 0.12)
	var facing := along.cross(Vector3.UP)
	var basis := _shelf_basis(along)
	var limit := length * clampf(density, 0.2, 1.0)
	var t := 0.010
	var run := 0
	var tone: String = tones[0]
	var series_h := max_h
	while t < limit - 0.02:
		if t > 0.15 and book_rng.randf() < 0.025:
			t += book_rng.randf_range(0.05, 0.12)
			continue
		if run <= 0:
			tone = tones[book_rng.randi() % tones.size()]
			run = book_rng.randi_range(1, 4)
			series_h = max_h * book_rng.randf_range(0.60, 0.96)
		var thick := book_rng.randf_range(0.016, 0.046)
		if t + thick > limit:
			break
		var h := clampf(series_h + book_rng.randf_range(-0.012, 0.012), 0.10, max_h)
		var d := max_d * book_rng.randf_range(0.72, 0.98)
		var c := o + along * (t + thick * 0.5) + Vector3.UP * (h * 0.5) - facing * (d * 0.5 + 0.012)
		block(c, Vector3(thick, h, d), tone, basis)
		if thick > 0.024:
			var face := c + facing * (d * 0.5 + 0.002)
			var roll := book_rng.randf()
			if roll < 0.34:
				block(face + Vector3.UP * (h * 0.24), Vector3(thick * 0.72, h * 0.12, 0.004), label, basis)
			elif roll < 0.54:
				block(face + Vector3.UP * (h * 0.32), Vector3(thick * 0.62, 0.011, 0.004), foil, basis)
				block(face - Vector3.UP * (h * 0.36), Vector3(thick * 0.62, 0.010, 0.004), foil, basis)
		t += thick + 0.0015
		run -= 1
	# One book leaning on its neighbours when the row is not full
	if length - t > 0.12:
		var lean := book_rng.randf_range(0.22, 0.42)
		var lh := max_h * book_rng.randf_range(0.70, 0.92)
		var lth := 0.030
		# rotate the spine so its top leans back toward the earlier books
		var up_dir := Vector3.UP * cos(lean) - along * sin(lean)
		var thick_dir := along * cos(lean) + Vector3.UP * sin(lean)
		var lb := Basis(thick_dir, up_dir, facing)
		var ld := max_d * 0.85
		var lc := o + along * (t + lh * sin(lean) * 0.5 + lth * 0.5) + Vector3.UP * (lh * cos(lean) * 0.5 + 0.004) - facing * (ld * 0.5 + 0.012)
		block(lc, Vector3(lth, lh, ld), tones[book_rng.randi() % tones.size()], lb)


## A single book displayed cover-out, standing on `base`, leaning back slightly.
func face_out_book(base: Vector3, along: Vector3, w: float, h: float, tone: String, lean: float = 0.12) -> void:
	var title := ink("WdBookCoverTitle", Color("#efe7d2"), 0, 0.10)
	var tones := book_tones()
	var facing := along.cross(Vector3.UP)
	var up_dir := Vector3.UP * cos(lean) - facing * sin(lean)
	var out_dir := facing * cos(lean) + Vector3.UP * sin(lean)
	var b := Basis(along, up_dir, out_dir)
	var c := base + up_dir * (h * 0.5) - facing * 0.05
	block(c, Vector3(w, h, 0.024), tone, b)
	var cover := c + out_dir * 0.0125
	block(cover + up_dir * (h * 0.24), Vector3(w * 0.76, h * 0.15, 0.003), title, b)
	block(cover - up_dir * (h * 0.06), Vector3(w * 0.46, h * 0.30, 0.003), tones[book_rng.randi() % tones.size()], b)
	block(cover - up_dir * (h * 0.38), Vector3(w * 0.40, 0.016, 0.003), title, b)


## A pile of the same title lying flat (typical new-arrival table stack). Returns top height.
func book_stack(at: Vector3, count: int, yaw: float = 0.0) -> float:
	var tones := book_tones()
	var title := ink("WdBookCoverTitle", Color("#efe7d2"), 0, 0.10)
	var tone: String = tones[book_rng.randi() % tones.size()]
	var bw := book_rng.randf_range(0.14, 0.19)
	var bd := book_rng.randf_range(0.20, 0.25)
	var th := book_rng.randf_range(0.018, 0.034)
	var y := at.y
	for i in range(count):
		var b := Basis(Vector3.UP, yaw + book_rng.randf_range(-0.05, 0.05))
		block(Vector3(at.x, y + th * 0.5, at.z), Vector3(bw, th, bd), tone, b)
		y += th
	var tb := Basis(Vector3.UP, yaw)
	block(Vector3(at.x, y + 0.001, at.z) + tb * Vector3(0, 0, -bd * 0.18), Vector3(bw * 0.72, 0.003, bd * 0.16), title, tb)
	block(Vector3(at.x, y + 0.001, at.z) + tb * Vector3(0, 0, bd * 0.12), Vector3(bw * 0.5, 0.003, bd * 0.32),
		tones[book_rng.randi() % tones.size()], tb)
	return y


## Full bookcase: `o` = front-left-bottom corner; runs `along`; faces along×UP.
func bookcase(o: Vector3, along: Vector3, length: float, height: float, depth: float, tiers: int,
		wood: String, trim: String, faceouts: bool = true) -> void:
	var tones := book_tones()
	var talker := ink("WdShelfTalker", Color("#f3eedf"), 0, 0.08)
	var talker_red := ink("WdShelfTalkerRed", Color("#b8382e"), 0, 0.10)
	var facing := along.cross(Vector3.UP)
	var b := _shelf_basis(along)
	var mid := o + along * (length * 0.5)
	var plinth := 0.10
	var up := Vector3.UP
	block(mid + up * (height * 0.5) - facing * (depth - 0.012), Vector3(length, height, 0.024), wood, b)
	block(mid + up * (plinth * 0.5) - facing * (depth * 0.5 + 0.02), Vector3(length, plinth, depth - 0.04), trim, b)
	block(mid + up * (height - 0.03) - facing * (depth * 0.5 - 0.02), Vector3(length + 0.04, 0.06, depth + 0.04), wood, b)
	var bays := maxi(1, int(round(length / 0.9)))
	var bay_w := length / float(bays)
	for k in range(bays + 1):
		block(o + along * (float(k) * bay_w) + up * (height * 0.5) - facing * (depth * 0.5),
			Vector3(0.030, height, depth), wood, b)
	var gap := (height - plinth - 0.06) / float(tiers)
	for tier in range(tiers):
		var y := plinth + float(tier) * gap
		block(mid + up * (y + 0.011) - facing * (depth * 0.5), Vector3(length, 0.022, depth), wood, b)
		block(mid + up * (y + 0.012) + facing * 0.004, Vector3(length, 0.032, 0.012), trim, b)
		for k in range(bays):
			var row_len := bay_w - 0.034
			var row_o := o + along * (float(k) * bay_w + 0.017) + up * (y + 0.022)
			var max_h := minf(gap - 0.045, 0.30)
			if faceouts and tier >= 1 and tier <= 4 and book_rng.randf() < 0.16:
				var fw := minf(0.19, row_len * 0.30)
				var fh := minf(max_h - 0.02, 0.25)
				face_out_book(row_o + along * (fw * 0.5 + 0.02), along, fw, fh, tones[book_rng.randi() % tones.size()])
				face_out_book(row_o + along * (fw * 1.5 + 0.05), along, fw, fh, tones[book_rng.randi() % tones.size()])
				book_row(row_o + along * (fw * 2.0 + 0.09), along, row_len - fw * 2.0 - 0.09, max_h, depth - 0.05)
			else:
				book_row(row_o, along, row_len, max_h, depth - 0.05, book_rng.randf_range(0.80, 1.0))
			if book_rng.randf() < 0.07:
				var tk := row_o + along * (row_len * 0.68) + facing * 0.016 - up * 0.04
				block(tk, Vector3(0.085, 0.060, 0.003), talker, b)
				block(tk + up * 0.022 + facing * 0.002, Vector3(0.085, 0.016, 0.002), talker_red, b)


func _text3d(value: String, at: Vector3, size: float, depth: float, key: String, orientation: Vector3 = Vector3.ZERO) -> void:
	var mesh := TextMesh.new()
	mesh.text = value
	mesh.font = bold_font
	mesh.font_size = 72
	mesh.pixel_size = size / 72.0
	mesh.depth = depth
	primitive(mesh, at, key, orientation)


func _cyl(at: Vector3, r_top: float, r_bot: float, h: float, key: String, segs: int = 14,
		orientation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = r_top
	c.bottom_radius = r_bot
	c.height = h
	c.radial_segments = segs
	c.rings = 1
	return primitive(c, at, key, orientation)


func _potted_plant(at: Vector3, h: float, with_red_flowers: bool = false) -> void:
	build_potted_plant(at, h, wd.pot_terracotta, wd.trunk, wd.foliage_bright, wd.flower_red, with_red_flowers)


# ==============================================================================
# 1F STOREFRONT 5: 启明书店 — Sisyphe-style facade + realistic shelved interior
# ==============================================================================
func _bay_qiming_bookstore(x0: float, x1: float, front: float) -> void:
	var mid := (x0 + x1) * 0.5
	var w := x1 - x0
	var rear_z := front - 6.20
	var tones := book_tones()
	var gold_ink := ink("WdBookGold", Color("#dfb870"), 9, 0.14)
	var gold_glow := ink("WdBookGoldGlow", Color("#f7dc8d"), 8, 0.06)
	var hours := Vector2(9.0, 22.0)
	register_storefront_sign(materials[gold_glow], hours, 1.10)
	var walnut := ink("WdSisypheWalnut", Color("#5b3b26"), 5, 0.22)
	var walnut_dark := ink("WdSisypheWalnutDark", Color("#3e281a"), 5, 0.22)
	var british_green := ink("WdSisypheGreen", Color("#223a2f"), 5, 0.18)
	var warm_cream := ink("WdSisypheWall", Color("#d8ccb2"), 0, 0.16)
	var burgundy := ink("WdSisypheRed", Color("#8c322b"), 5, 0.20)
	var poster_cyan := ink("WdBookPosterCyan", Color("#57a6c2"), 0, 0.12)
	var easel_orange := ink("WdEaselTerracotta", Color("#c25236"), 5, 0.16)
	var oak_floor := ink("WdBookOakFloor", Color("#7d5c3e"), 5, 0.22)
	var plank_seam := ink("WdBookPlankSeam", Color("#4a3323"), 0, 0.20)
	var marble := ink("WdBookCounterMarble", Color("#e4ded2"), 10, 0.10)
	var black := ink("WdBookMatteBlack", Color("#232425"), 5, 0.16)
	var chrome := ink("WdBookChrome", Color("#cfd0cc"), 9, 0.10)
	var screen := ink("WdBookPosScreen", Color("#9fc4d8"), 0, 0.06)
	materials[screen].set_shader_parameter("glow", 0.6)

	# --- FACADE: dark-green spandrel, arched golden portal sign ---
	block(Vector3(mid, 3.46, front + 0.04), Vector3(w, 0.88, 0.12), british_green)
	var d_x0 := mid - 1.12
	var d_x1 := mid + 1.12
	for px: float in [d_x0 - 0.18, d_x1 + 0.18]:
		span(px - 0.18, px + 0.18, 0.15, 3.12, front - 0.22, front + 0.24, british_green)
		block(Vector3(px, 1.65, front + 0.255), Vector3(0.22, 2.35, 0.02), wd.book_green)
		block(Vector3(px, 0.30, front + 0.25), Vector3(0.38, 0.30, 0.03), walnut_dark)
	for side_s: float in [-1.0, 1.0]:
		var bx := mid + side_s * 1.08
		var mini_x := 0.0
		while mini_x < 0.62:
			var th := book_rng.randf_range(0.03, 0.06)
			var mh := book_rng.randf_range(0.22, 0.34)
			block(Vector3(bx + side_s * (mini_x + th * 0.5), 3.38 + mh * 0.5, front + 0.18), Vector3(th, mh, 0.14),
				tones[book_rng.randi() % tones.size()])
			mini_x += th + 0.004
	var arch_segs := 11
	for ai in range(arch_segs):
		var t := lerpf(-1.0, 1.0, float(ai) / float(arch_segs - 1))
		var ax := mid + t * 1.42
		var ay := 3.18 - t * t * 0.26
		var tilt := -atan(2.0 * t * 0.26 / 1.42)
		block(Vector3(ax, ay, front + 0.28), Vector3(0.32, 0.26, 0.14), british_green, Basis(Vector3.BACK, tilt))
		block(Vector3(ax, ay + 0.14, front + 0.29), Vector3(0.32, 0.035, 0.16), gold_ink, Basis(Vector3.BACK, tilt))
	var arch_chars := ["启", "明", "书", "店"]
	for ci in range(arch_chars.size()):
		var t := lerpf(-0.72, 0.72, float(ci) / float(arch_chars.size() - 1))
		_text3d(arch_chars[ci], Vector3(mid + t * 1.18, 3.60 - t * t * 0.14, front + 0.28), 0.44, 0.045,
			gold_glow, Vector3(0, 0, -t * 0.16))
	var subtitle := storefront_sign_material("WdBookSubtitleFace", british_green, hours)
	block(Vector3(mid, 2.86, front + 0.22), Vector3(2.18, 0.34, 0.10), subtitle)
	lightbox_lettering(subtitle, text_front("启明书店  ·  阅读空间", Vector3(mid, 2.94, front + 0.285), 0.14, Color("#f2e3b8"), 0.0, bold_font))
	lightbox_lettering(subtitle, text_front("QIMING BOOKS & COFFEE", Vector3(mid, 2.76, front + 0.285), 0.095, Color("#d4c39c"), 0.0, bold_font))

	# --- INTERIOR SHELL: oak plank floor, dark ceiling, walnut beams, track spots ---
	span(x0, x1, 0.15, 0.19, rear_z, front + 0.08, oak_floor)
	var lane := 0.16
	var lanes := int(w / lane)
	for li in range(1, lanes):
		var lx := x0 + float(li) * lane
		block(Vector3(lx, 0.1915, (rear_z + front) * 0.5), Vector3(0.006, 0.004, front - rear_z), plank_seam)
		for j in range(2):
			var jz := lerpf(rear_z + 0.4, front - 0.4, book_rng.randf())
			block(Vector3(lx + lane * 0.5, 0.1915, jz), Vector3(lane, 0.004, 0.006), plank_seam)
	span(x0, x1, 3.00, F1_TOP, rear_z, front + 0.02, british_green)
	for bz: float in [front - 1.4, front - 3.0, front - 4.6]:
		block(Vector3(mid, 2.94, bz), Vector3(w - 0.20, 0.12, 0.16), walnut)
	span(x0, x0 + 0.12, 0.19, 3.00, rear_z, front - 0.04, warm_cream)
	span(x1 - 0.12, x1, 0.19, 3.00, rear_z, front - 0.04, warm_cream)
	span(x0, x1, 0.19, 3.00, rear_z, rear_z + 0.14, warm_cream)
	# Black track rails with warm spot heads aimed at the wall cases
	for tx: float in [x0 + 1.05, x1 - 1.05]:
		block(Vector3(tx, 2.975, (rear_z + front) * 0.5 - 0.5), Vector3(0.04, 0.03, 4.6), black)
		for si in range(5):
			var sz := lerpf(front - 1.2, rear_z + 1.0, float(si) / 4.0)
			var aim := -0.6 if tx < mid else 0.6
			_cyl(Vector3(tx, 2.88, sz), 0.045, 0.055, 0.14, black, 10, Vector3(0, 0, aim))
			_cyl(Vector3(tx + (-0.045 if tx < mid else 0.045), 2.83, sz), 0.04, 0.04, 0.01, wd.warm_glow, 10, Vector3(0, 0, aim))
	var lamp_sphere := SphereMesh.new()
	lamp_sphere.radius = 0.105
	lamp_sphere.height = 0.16
	lamp_sphere.radial_segments = 12
	lamp_sphere.rings = 6
	for ch_z: float in [front - 2.15, front - 4.35]:
		bar(Vector3(mid, 3.00, ch_z), Vector3(mid, 2.52, ch_z), 0.022, gold_ink)
		block(Vector3(mid, 2.52, ch_z), Vector3(0.92, 0.035, 0.035), gold_ink)
		block(Vector3(mid, 2.52, ch_z), Vector3(0.035, 0.035, 0.92), gold_ink)
		for loff: Vector3 in [Vector3(-0.44, -0.06, 0), Vector3(0.44, -0.06, 0), Vector3(0, -0.06, -0.44), Vector3(0, -0.06, 0.44)]:
			primitive(lamp_sphere, Vector3(mid, 2.52, ch_z) + loff, wd.warm_glow)
	for lx: float in [mid - 0.55, mid + 0.55]:
		block(Vector3(lx, 2.74, front - 0.06), Vector3(0.20, 0.025, 0.20), wd.warm_glow)
	add_omni_light(Vector3(mid, 2.38, front - 2.15), Color("#ffd16a"), 1.35, 6.2)
	add_omni_light(Vector3(mid + 1.15, 2.38, front - 4.35), Color("#ffca5e"), 1.20, 5.8)

	# --- 1. BACK WALL: floor-to-frieze walnut bookcases filled with real spines ---
	var case_h := 2.36
	bookcase(Vector3(x0 + 0.20, 0.19, rear_z + 0.56), Vector3.RIGHT, w - 0.40, case_h, 0.40, 6, walnut, walnut_dark)
	span(x0 + 0.20, x1 - 0.20, 2.55, 2.86, rear_z + 0.40, rear_z + 0.58, british_green)
	block(Vector3(mid, 2.555, rear_z + 0.585), Vector3(w - 0.40, 0.02, 0.02), gold_ink)
	var cat_titles := ["文 学", "社 科", "历 史", "艺 术"]
	for ci in range(4):
		var cx_cat := lerpf(x0 + 1.05, x1 - 1.05, float(ci) / 3.0)
		block(Vector3(cx_cat, 2.70, rear_z + 0.59), Vector3(0.92, 0.20, 0.02), gold_ink)
		text_front(cat_titles[ci], Vector3(cx_cat, 2.70, rear_z + 0.606), 0.12, Color("#243228"), 0.0, bold_font)
	bar(Vector3(x0 + 0.35, 2.40, rear_z + 0.64), Vector3(x1 - 0.35, 2.40, rear_z + 0.64), 0.022, gold_ink)
	for lx_off: float in [-0.20, 0.20]:
		bar(Vector3(x0 + 1.35 + lx_off, 0.20, rear_z + 1.02), Vector3(x0 + 1.35 + lx_off, 2.42, rear_z + 0.64), 0.024, gold_ink)
	for rung in range(7):
		var t := (float(rung) + 0.6) / 7.2
		var rp := Vector3(x0 + 1.35, lerpf(0.20, 2.42, t), lerpf(rear_z + 1.02, rear_z + 0.64, t))
		bar(rp - Vector3(0.20, 0, 0), rp + Vector3(0.20, 0, 0), 0.018, gold_ink)

	# --- 2. SIDE WALLS: full-height wall cases ---
	var side_len := (front - 0.96) - (rear_z + 0.56)
	bookcase(Vector3(x0 + 0.50, 0.19, front - 0.96), Vector3(0, 0, -1), side_len, case_h, 0.36, 6, walnut, walnut_dark)
	bookcase(Vector3(x1 - 0.50, 0.19, rear_z + 0.56), Vector3(0, 0, 1), side_len, case_h, 0.36, 6, walnut, walnut_dark)
	for sx: float in [x0 + 0.32, x1 - 0.32]:
		span(sx - 0.18, sx + 0.18, 2.55, 2.84, rear_z + 0.56, front - 0.96, british_green)

	# --- 3. DOUBLE-SIDED ISLANDS (left full length, right shortened for the cashier) ---
	var island_specs := [
		[mid - 1.92, rear_z + 1.65, "文学 · 小说"],
		[mid + 1.92, rear_z + 2.75, "人文 · 社科"],
	]
	var iz1 := front - 1.75
	for spec in island_specs:
		var ix: float = spec[0]
		var iz0: float = spec[1]
		var ilen := iz1 - iz0
		bookcase(Vector3(ix + 0.27, 0.19, iz1), Vector3(0, 0, -1), ilen, 1.40, 0.25, 4, walnut, walnut_dark)
		bookcase(Vector3(ix - 0.27, 0.19, iz0), Vector3(0, 0, 1), ilen, 1.40, 0.25, 4, walnut, walnut_dark)
		# British-green end panel with a face-out "recommended" ledge
		block(Vector3(ix, 0.89, iz1 + 0.02), Vector3(0.58, 1.40, 0.04), british_green)
		block(Vector3(ix, 1.54, iz1 + 0.045), Vector3(0.40, 0.10, 0.012), gold_ink)
		text_front("店员推荐", Vector3(ix, 1.54, iz1 + 0.053), 0.06, Color("#243228"), 0.0, bold_font)
		for ly: float in [0.42, 0.92]:
			block(Vector3(ix, ly, iz1 + 0.08), Vector3(0.50, 0.02, 0.10), walnut)
			face_out_book(Vector3(ix - 0.12, ly + 0.01, iz1 + 0.15), Vector3.RIGHT, 0.17, 0.24, tones[book_rng.randi() % tones.size()], 0.16)
			face_out_book(Vector3(ix + 0.12, ly + 0.01, iz1 + 0.15), Vector3.RIGHT, 0.17, 0.24, tones[book_rng.randi() % tones.size()], 0.16)
		# Face-up piles + one standing display on the island top
		var n_top := int(ilen / 0.42)
		for k in range(n_top):
			var tz := lerpf(iz0 + 0.24, iz1 - 0.24, float(k) / float(maxi(1, n_top - 1)))
			book_stack(Vector3(ix, 1.59, tz), book_rng.randi_range(2, 5), PI * 0.5)
		# Hanging category sign over the island end
		for hx: float in [-0.36, 0.36]:
			bar(Vector3(ix + hx, 3.00, iz1 - 0.1), Vector3(ix + hx, 2.62, iz1 - 0.1), 0.010, black)
		block(Vector3(ix, 2.52, iz1 - 0.1), Vector3(0.98, 0.22, 0.04), british_green)
		block(Vector3(ix, 2.52, iz1 - 0.077), Vector3(0.92, 0.17, 0.005), walnut_dark)
		text_front(String(spec[2]), Vector3(ix, 2.52, iz1 - 0.07), 0.10, Color("#f0d894"), 0.0, bold_font)
		solid(ix - 0.30, ix + 0.30, iz0, iz1 + 0.20)

	# --- 4. CENTRAL NEW-ARRIVAL TABLE: same-title piles + face-out stands ---
	var tbl_z := front - 2.35
	block(Vector3(mid, 0.78, tbl_z), Vector3(1.60, 0.05, 1.06), walnut)
	block(Vector3(mid, 0.70, tbl_z), Vector3(1.48, 0.12, 0.94), walnut_dark)
	for lx: float in [-0.72, 0.72]:
		for lz: float in [-0.45, 0.45]:
			block(Vector3(mid + lx, 0.45, tbl_z + lz), Vector3(0.06, 0.56, 0.06), walnut_dark)
	block(Vector3(mid, 0.93, tbl_z), Vector3(0.92, 0.26, 0.40), walnut)
	for px_i in range(4):
		for side_z: float in [-1.0, 1.0]:
			var px := lerpf(mid - 0.62, mid + 0.62, float(px_i) / 3.0)
			book_stack(Vector3(px, 0.805, tbl_z + side_z * 0.38), book_rng.randi_range(3, 8), book_rng.randf_range(-0.12, 0.12))
	for fi in range(3):
		var fx := lerpf(mid - 0.30, mid + 0.30, float(fi) / 2.0)
		face_out_book(Vector3(fx, 1.06, tbl_z + 0.16), Vector3.RIGHT, 0.16, 0.23, tones[book_rng.randi() % tones.size()], 0.22)
		face_out_book(Vector3(fx, 1.06, tbl_z - 0.16), Vector3.LEFT, 0.16, 0.23, tones[book_rng.randi() % tones.size()], 0.22)
	block(Vector3(mid + 0.62, 0.86, tbl_z + 0.52), Vector3(0.20, 0.12, 0.012), wd.white, Basis(Vector3.RIGHT, -0.4))
	text_front("新书推荐", Vector3(mid + 0.62, 0.865, tbl_z + 0.53), 0.040, Color("#8c322b"), 0.0, bold_font).rotation.x = -0.4
	for hx: float in [-0.48, 0.48]:
		bar(Vector3(mid + hx, 3.00, tbl_z), Vector3(mid + hx, 2.48, tbl_z), 0.010, black)
	block(Vector3(mid, 2.38, tbl_z), Vector3(1.20, 0.24, 0.04), british_green)
	text_front("新书推荐  NEW ARRIVALS", Vector3(mid, 2.38, tbl_z + 0.025), 0.085, Color("#f0d894"), 0.0, bold_font)

	# --- 5. REAR-RIGHT CASHIER + COFFEE BAR (POS, espresso machine, menu board) ---
	var cq_x0 := mid + 0.95
	var cq_x1 := x1 - 0.56
	var cq_z0 := rear_z + 1.18
	var cq_z1 := rear_z + 1.72
	var cq_mid := (cq_x0 + cq_x1) * 0.5
	span(cq_x0, cq_x1, 0.19, 1.00, cq_z0, cq_z1, walnut_dark)
	span(cq_x0 + 0.02, cq_x1 - 0.02, 0.26, 0.94, cq_z1, cq_z1 + 0.02, british_green)
	for gx_i in range(5):
		var gx := lerpf(cq_x0 + 0.12, cq_x1 - 0.12, float(gx_i) / 4.0)
		block(Vector3(gx, 0.60, cq_z1 + 0.025), Vector3(0.012, 0.66, 0.01), gold_ink)
	span(cq_x0 - 0.03, cq_x1 + 0.03, 1.00, 1.04, cq_z0 - 0.02, cq_z1 + 0.05, marble)
	text_front("收银  ·  咖啡   CASHIER & COFFEE", Vector3(cq_mid, 0.88, cq_z1 + 0.035), 0.055, Color("#e9cf8a"), 0.0, bold_font)
	# POS terminal + card reader + receipt printer
	var pos_x := cq_x0 + 0.38
	block(Vector3(pos_x, 1.07, cq_z0 + 0.30), Vector3(0.18, 0.05, 0.16), black)
	bar(Vector3(pos_x, 1.08, cq_z0 + 0.28), Vector3(pos_x, 1.24, cq_z0 + 0.26), 0.035, black)
	block(Vector3(pos_x, 1.30, cq_z0 + 0.27), Vector3(0.34, 0.22, 0.025), black, Basis(Vector3.RIGHT, -0.25))
	block(Vector3(pos_x, 1.30, cq_z0 + 0.255), Vector3(0.30, 0.18, 0.004), screen, Basis(Vector3.RIGHT, -0.25))
	block(Vector3(pos_x + 0.30, 1.08, cq_z0 + 0.40), Vector3(0.08, 0.04, 0.14), black, Basis(Vector3.RIGHT, 0.3))
	block(Vector3(pos_x - 0.30, 1.10, cq_z0 + 0.30), Vector3(0.14, 0.11, 0.18), wd.white)
	block(Vector3(pos_x - 0.30, 1.16, cq_z0 + 0.40), Vector3(0.07, 0.003, 0.06), wd.white)
	# Espresso machine (two group heads), grinder, cup stack
	var em_x := cq_x1 - 0.45
	block(Vector3(em_x, 1.26, cq_z0 + 0.18), Vector3(0.62, 0.44, 0.34), chrome)
	block(Vector3(em_x, 1.50, cq_z0 + 0.18), Vector3(0.64, 0.04, 0.36), black)
	for gh: float in [-0.15, 0.15]:
		block(Vector3(em_x + gh, 1.12, cq_z0 + 0.38), Vector3(0.08, 0.06, 0.10), black)
		bar(Vector3(em_x + gh, 1.12, cq_z0 + 0.40), Vector3(em_x + gh, 1.10, cq_z0 + 0.56), 0.022, black)
		_cyl(Vector3(em_x + gh, 1.075, cq_z0 + 0.38), 0.035, 0.03, 0.06, wd.white, 10)
	for cup_i in range(4):
		_cyl(Vector3(em_x - 0.05 + float(cup_i) * 0.08, 1.56, cq_z0 + 0.14), 0.033, 0.028, 0.06, wd.white, 10)
	_cyl(Vector3(em_x - 0.48, 1.20, cq_z0 + 0.20), 0.07, 0.08, 0.30, black, 12)
	_cyl(Vector3(em_x - 0.48, 1.42, cq_z0 + 0.20), 0.09, 0.05, 0.16, ink("WdBookBeanHopper", Color("#6b4a32"), 4, 0.1), 12)
	# Hanging chalk menu board
	for hx: float in [-0.60, 0.60]:
		bar(Vector3(cq_mid + hx, 3.00, cq_z0 + 0.2), Vector3(cq_mid + hx, 2.62, cq_z0 + 0.2), 0.010, black)
	block(Vector3(cq_mid, 2.40, cq_z0 + 0.2), Vector3(1.36, 0.46, 0.035), walnut_dark)
	block(Vector3(cq_mid, 2.40, cq_z0 + 0.22), Vector3(1.28, 0.38, 0.006), ink("WdChalkboard", Color("#2c3530"), 0, 0.22))
	text_front("启明咖啡  COFFEE\n美式 22    拿铁 28\n手冲 35    抹茶 30", Vector3(cq_mid, 2.40, cq_z0 + 0.226), 0.07, Color("#ebe3cc"), 0.0, bold_font)
	solid(cq_x0 - 0.05, cq_x1 + 0.05, rear_z + 0.56, cq_z1 + 0.06)

	# Wooden step stool + plant
	var st := Vector3(x0 + 0.85, 0.19, front - 2.10)
	block(st + Vector3(0, 0.22, 0), Vector3(0.36, 0.03, 0.30), walnut)
	block(st + Vector3(0, 0.44, -0.07), Vector3(0.36, 0.03, 0.16), walnut)
	for sx: float in [-0.16, 0.16]:
		block(st + Vector3(sx, 0.22, -0.02), Vector3(0.025, 0.44, 0.30), walnut_dark)
	_potted_plant(Vector3(x0 + 0.95, 0.19, rear_z + 1.05), 1.30)

	# --- 6. CURVED BOW FRENCH-GRID SHOWCASE WINDOWS (left & right) ---
	for side_s: float in [-1.0, 1.0]:
		var bow_cx := (x0 + 1.24) if side_s < 0.0 else (x1 - 1.24)
		var bow_cz := front - 0.08
		var rx := 1.14
		var rz := 0.64
		var bow_segs := 8
		var b_base := _cyl(Vector3(bow_cx, 0.37, bow_cz), 1.0, 1.0, 0.44, british_green, 20)
		b_base.scale = Vector3(rx, 1.0, rz)
		var b_top := _cyl(Vector3(bow_cx, 3.24, bow_cz), 1.0, 1.0, 0.56, british_green, 20)
		b_top.scale = Vector3(rx + 0.04, 1.0, rz + 0.04)
		var b_rim := _cyl(Vector3(bow_cx, 3.55, bow_cz), 1.0, 1.0, 0.07, gold_ink, 20)
		b_rim.scale = Vector3(rx + 0.08, 1.0, rz + 0.08)
		var b_kick := _cyl(Vector3(bow_cx, 0.56, bow_cz), 1.0, 1.0, 0.05, gold_ink, 20)
		b_kick.scale = Vector3(rx + 0.015, 1.0, rz + 0.015)
		for si in range(bow_segs):
			var a0 := lerpf(-PI * 0.46, PI * 0.46, float(si) / float(bow_segs))
			var a1 := lerpf(-PI * 0.46, PI * 0.46, float(si + 1) / float(bow_segs))
			var p0 := Vector3(bow_cx + sin(a0) * rx, 0.0, bow_cz + cos(a0) * rz)
			var p1 := Vector3(bow_cx + sin(a1) * rx, 0.0, bow_cz + cos(a1) * rz)
			var pm := (p0 + p1) * 0.5
			var seg_w := p0.distance_to(p1) + 0.02
			var tang := (p1 - p0).normalized()
			var sb := Basis(Vector3.UP, atan2(-tang.z, tang.x))
			block(Vector3(pm.x, 1.78, pm.z), Vector3(seg_w, 2.34, 0.016), "GlazedStorefront", sb)
			for hy: float in [0.60, 1.18, 1.78, 2.38, 2.95]:
				block(Vector3(pm.x, hy, pm.z + 0.01), Vector3(seg_w + 0.01, 0.036, 0.045), walnut, sb)
			if si % 2 == 0:
				block(Vector3(p0.x, 1.78, p0.z + 0.01), Vector3(0.042, 2.38, 0.052), walnut, sb)
		var motto := ["R", "E", "A", "D", " ", "·", " ", "T", "H", "I", "N", "K"] if side_s < 0.0 else ["Q", "I", "M", "I", "N", "G", " ", "B", "O", "O", "K", "S"]
		for mi in range(motto.size()):
			var am := lerpf(-0.98, 0.98, float(mi) / float(motto.size() - 1))
			var norm_yaw := atan2(sin(am) * rz, cos(am) * rx)
			text_front(motto[mi], Vector3(bow_cx + sin(am) * (rx + 0.055), 3.24, bow_cz + cos(am) * (rz + 0.055)),
				0.145, Color("#f2d894"), norm_yaw, bold_font)
		for off_x: float in [-0.42, 0.0, 0.42]:
			var ly := 2.48 if off_x == 0.0 else 2.24
			bar(Vector3(bow_cx + off_x, 2.95, bow_cz + 0.24), Vector3(bow_cx + off_x, ly, bow_cz + 0.24), 0.014, gold_ink)
			primitive(lamp_sphere, Vector3(bow_cx + off_x, ly - 0.06, bow_cz + 0.24), wd.warm_glow)
		# Lower display ledge: face-out covers + small piles
		block(Vector3(bow_cx, 0.62, bow_cz + 0.16), Vector3(1.65, 0.05, 0.62), paint.wood_light)
		for fi in range(4):
			var fx := lerpf(bow_cx - 0.60, bow_cx + 0.60, float(fi) / 3.0)
			face_out_book(Vector3(fx, 0.645, bow_cz + 0.36 - absf(fx - bow_cx) * 0.25), Vector3.RIGHT, 0.17, 0.25,
				tones[book_rng.randi() % tones.size()], 0.18)
			book_stack(Vector3(fx + 0.10, 0.645, bow_cz + 0.02), book_rng.randi_range(2, 4), 0.2)
		if side_s < 0.0:
			# Vintage typewriter on an upper walnut shelf + a short row of spines
			block(Vector3(bow_cx, 1.82, bow_cz + 0.04), Vector3(1.40, 0.05, 0.42), walnut)
			block(Vector3(bow_cx + 0.10, 1.95, bow_cz + 0.06), Vector3(0.46, 0.16, 0.32), black)
			block(Vector3(bow_cx + 0.10, 2.07, bow_cz - 0.04), Vector3(0.50, 0.06, 0.06), black)
			block(Vector3(bow_cx + 0.10, 2.14, bow_cz - 0.02), Vector3(0.30, 0.16, 0.012), wd.white, Basis(Vector3.RIGHT, -0.22))
			for ky in range(3):
				for kx in range(7):
					_cyl(Vector3(bow_cx - 0.05 + float(kx) * 0.05, 1.98 + float(ky) * 0.012, bow_cz + 0.12 + float(ky) * 0.035),
						0.014, 0.014, 0.012, chrome, 8)
			book_row(Vector3(bow_cx - 0.66, 1.845, bow_cz + 0.24), Vector3.RIGHT, 0.36, 0.24, 0.20)
		else:
			# Bistro table with brass lamp + framed print
			block(Vector3(bow_cx + 0.22, 1.24, bow_cz + 0.12), Vector3(0.62, 0.04, 0.56), walnut)
			bar(Vector3(bow_cx + 0.22, 0.64, bow_cz + 0.12), Vector3(bow_cx + 0.22, 1.22, bow_cz + 0.12), 0.04, walnut)
			bar(Vector3(bow_cx + 0.22, 1.26, bow_cz + 0.12), Vector3(bow_cx + 0.22, 1.66, bow_cz + 0.12), 0.025, british_green)
			_cyl(Vector3(bow_cx + 0.22, 1.72, bow_cz + 0.12), 0.12, 0.20, 0.24, wd.warm_glow, 14)
			book_stack(Vector3(bow_cx + 0.05, 1.26, bow_cz + 0.20), 3, 0.3)
			_cyl(Vector3(bow_cx + 0.40, 1.30, bow_cz + 0.24), 0.04, 0.035, 0.08, wd.white, 10)
			block(Vector3(bow_cx - 0.36, 1.88, bow_cz - 0.12), Vector3(0.46, 0.58, 0.03), gold_ink)
			block(Vector3(bow_cx - 0.36, 1.88, bow_cz - 0.10), Vector3(0.38, 0.50, 0.02), warm_cream)
			block(Vector3(bow_cx - 0.36, 1.92, bow_cz - 0.088), Vector3(0.26, 0.30, 0.004), wd.ebike_fascia)
		solid(bow_cx - rx, bow_cx + rx, front - 0.15, bow_cz + rz)

	# --- 7. Entrance: crimson welcome mat + red-framed poster easel ---
	block(Vector3(mid, 0.198, front - 0.15), Vector3(1.56, 0.015, 0.78), burgundy)
	var mat_lbl := text_front("WELCOME", Vector3(mid, 0.212, front - 0.15), 0.12, Color("#f2d894"), 0.0, bold_font)
	mat_lbl.rotation.x = -PI * 0.5
	var ep := Vector3(d_x0 - 0.36, 0.15, front + 0.68)
	var eb := Basis(Vector3.UP, 0.14)
	for sx: float in [-0.30, 0.30]:
		bar(ep + eb * Vector3(sx, 0.0, 0.0), ep + eb * Vector3(sx, 1.56, -0.06), 0.036, easel_orange)
	block(ep + eb * Vector3(0, 0.94, -0.02), Vector3(0.76, 1.12, 0.05), easel_orange, eb * Basis(Vector3.RIGHT, -0.08))
	block(ep + eb * Vector3(0, 0.92, 0.012), Vector3(0.64, 0.94, 0.015), poster_cyan, eb * Basis(Vector3.RIGHT, -0.08))
	var pt_lbl := text_front("新书推荐\n孤独与勇气\n启明书店", ep + eb * Vector3(0, 1.00, 0.028), 0.095, Color("#1f3442"), 0.14, bold_font)
	pt_lbl.basis = eb * Basis(Vector3.RIGHT, -0.08)
	solid(ep.x - 0.38, ep.x + 0.38, ep.z - 0.22, ep.z + 0.22)

	# Perimeter collision (central entrance & aisles stay walkable)
	solid(x0, x0 + 0.52, rear_z, front)
	solid(x1 - 0.52, x1, rear_z, front)
	solid(x0, x1, rear_z, rear_z + 0.65)
	solid(mid - 0.82, mid + 0.82, tbl_z - 0.56, tbl_z + 0.56)


# ==============================================================================
# 1F STOREFRONT 4: 力健健身房 — Realistic Commercial Gym Storefront & Interior
# ==============================================================================
func _bay_lijian_gym(x0: float, x1: float, front: float) -> void:
	var mid := (x0 + x1) * 0.5
	var w := x1 - x0
	var rear_z := front - 6.20
	var gunmetal := ink("WdGymGunmetal", Color("#4e5256"), 9, 0.15)
	var wall_slate := ink("WdGymWallSlate", Color("#3b4046"), 0, 0.18)
	var wall_light := ink("WdGymWallConcrete", Color("#c9c5bc"), 0, 0.18)
	var rubber_seam := ink("WdGymFloorSeam", Color("#2a2d30"), 0, 0.20)
	var turf_green := ink("WdGymTurfGreen", Color("#3c5e42"), 3, 0.26)
	var mirror_glass := ink("WdGymMirror", Color("#b8c2c4"), 4, 0.08)
	var frost_stripe := ink("WdGymFrostStripe", Color("#d8dbd8"), 0, 0.12)
	var poster_bg := ink("WdGymPosterDark", Color("#25292e"), 5, 0.16)
	var plate_red := ink("WdGymPlateRed", Color("#b83930"), 5, 0.18)
	var plate_blue := ink("WdGymPlateBlue", Color("#2f5f8f"), 5, 0.18)
	var locker_grey := ink("WdGymLockerGrey", Color("#6a7076"), 9, 0.16)
	var tv_screen := ink("WdGymTVScreen", Color("#4a6d85"), 0, 0.08)
	materials[tv_screen].set_shader_parameter("glow", 0.45)

	# --- 1. Matte Charcoal-Black Fascia + 3D Dumbbell Icon + Channel-Letter Sign + Downlights ---
	block(Vector3(mid, 3.46, front + 0.08), Vector3(w, 0.84, 0.16), wd.gym_dark)
	block(Vector3(mid, 3.89, front + 0.10), Vector3(w + 0.04, 0.045, 0.22), gunmetal)
	block(Vector3(mid, 3.03, front + 0.10), Vector3(w + 0.04, 0.035, 0.20), gunmetal)
	# 3 small sign downwash gooseneck spotlights along the top fascia edge
	for slx: float in [x0 + 1.35, mid, x1 - 1.35]:
		bar(Vector3(slx, 3.90, front + 0.12), Vector3(slx, 3.94, front + 0.38), 0.022, paint.dark)
		block(Vector3(slx, 3.91, front + 0.39), Vector3(0.11, 0.045, 0.08), paint.dark)
		block(Vector3(slx, 3.885, front + 0.39), Vector3(0.08, 0.015, 0.05), paint.silver)
	# 3D White Dumbbell Icon + Channel Letters
	var icon_x := mid - 2.02
	var icon_y := 3.52
	var icon_z := front + 0.175
	block(Vector3(icon_x, icon_y, icon_z), Vector3(0.42, 0.055, 0.03), wd.white)
	for dx: float in [-0.18, 0.18]:
		block(Vector3(icon_x + dx, icon_y, icon_z), Vector3(0.058, 0.34, 0.035), wd.white)
	for dx: float in [-0.26, 0.26]:
		block(Vector3(icon_x + dx, icon_y, icon_z), Vector3(0.050, 0.22, 0.035), wd.gym_accent)
	var letters := storefront_sign_material("WdGymSignLetters", wd.white, Vector2(8.0, 22.0), 1.16)
	_text3d("力 健 健 身 房", Vector3(mid + 0.36, 3.54, front + 0.175), 0.38, 0.035, letters)
	text_front("LIJIAN FITNESS CLUB  ·  有氧 / 力量 / 私教", Vector3(mid + 0.36, 3.20, front + 0.178), 0.105, Color("#c8c4b8"), 0.0, bold_font)

	# --- 2. Deep Lit Gym Interior (Rubber Tile Floor w/ Seams, Industrial Ceiling + HVAC Ducts, Mirror Wall) ---
	span(x0, x1, 0.15, 0.19, rear_z, front + 0.06, wd.gym_floor)
	# Subtle 1m rubber floor mat grid seams
	for gx in range(1, 7):
		var sx := lerpf(x0, x1, float(gx) / 7.0)
		block(Vector3(sx, 0.192, (rear_z + front) * 0.5), Vector3(0.012, 0.004, front - rear_z), rubber_seam)
	for gz in range(1, 6):
		var sz := lerpf(rear_z, front, float(gz) / 6.0)
		block(Vector3(mid, 0.192, sz), Vector3(w - 0.10, 0.004, 0.012), rubber_seam)
	# Dark-green sprint/functional turf mat strip under the left gantry zone
	block(Vector3(x0 + 1.72, 0.195, front - 2.60), Vector3(2.35, 0.008, 2.40), turf_green)
	for tm in range(4):
		block(Vector3(x0 + 1.72, 0.200, front - 1.65 - float(tm) * 0.62), Vector3(2.10, 0.004, 0.03), wd.white)

	# Industrial matte-black ceiling, galvanized HVAC round duct, linear LED bars
	span(x0, x1, 3.00, F1_TOP, rear_z, front - 0.02, wd.gym_dark)
	_cyl(Vector3(x0 + 0.62, 2.78, (rear_z + front) * 0.5), 0.14, 0.14, front - rear_z - 0.40, paint.silver, 14, Vector3(PI * 0.5, 0, 0))
	for hz: float in [front - 1.4, front - 3.2, front - 5.0]:
		block(Vector3(x0 + 0.62, 2.90, hz), Vector3(0.03, 0.22, 0.03), paint.iron)
	for lz: float in [front - 1.05, front - 2.45, front - 3.85, front - 5.20]:
		block(Vector3(mid, 2.95, lz), Vector3(w - 0.85, 0.05, 0.19), paint.dark)
		block(Vector3(mid, 2.92, lz), Vector3(w - 0.92, 0.025, 0.14), wd.cool_glow)
	add_omni_light(Vector3(mid, 2.65, front - 1.85), Color("#ffdf94"), 1.30, 6.0)
	add_omni_light(Vector3(mid, 2.65, front - 4.25), Color("#ffd882"), 1.10, 5.6)

	# Side & Rear Walls (two-tone industrial grey dado + clean light upper concrete + wall graphics)
	for wx: float in [x0 + 0.06, x1 - 0.06]:
		span(wx - 0.06, wx + 0.06, 0.19, 1.12, rear_z, front - 0.06, wall_slate)
		span(wx - 0.06, wx + 0.06, 1.12, 3.00, rear_z, front - 0.06, wall_light)
		block(Vector3(wx + (0.065 if wx < mid else -0.065), 1.13, (rear_z + front) * 0.5), Vector3(0.02, 0.04, front - rear_z - 0.12), wd.gym_accent)
	span(x0, x1, 0.19, 3.00, rear_z, rear_z + 0.14, wall_slate)

	# Full-Width Segmented Framed Wall Mirror along Rear Wall + Top Warm-White Mirror Wash Strip
	span(x0 + 0.28, x1 - 0.28, 0.48, 2.68, rear_z + 0.14, rear_z + 0.18, mirror_glass)
	block(Vector3(mid, 2.71, rear_z + 0.19), Vector3(w - 0.52, 0.05, 0.05), wd.gym_dark)
	block(Vector3(mid, 0.46, rear_z + 0.19), Vector3(w - 0.52, 0.05, 0.05), wd.gym_dark)
	block(Vector3(mid, 2.66, rear_z + 0.20), Vector3(w - 0.60, 0.025, 0.03), wd.cool_glow)
	for mi in range(7):
		var mx := lerpf(x0 + 0.30, x1 - 0.30, float(mi) / 6.0)
		block(Vector3(mx, 1.58, rear_z + 0.19), Vector3(0.026, 2.22, 0.035), wd.gym_dark)

	# Left Wall: Framed Fitness Poster + Member Locker Bank + Water Dispenser
	block(Vector3(x0 + 0.14, 1.98, front - 1.55), Vector3(0.03, 0.96, 1.28), poster_bg)
	block(Vector3(x0 + 0.16, 1.98, front - 1.55), Vector3(0.012, 0.88, 1.20), wd.gym_dark)
	text_front("NO PAIN\nNO GAIN\n力健私教", Vector3(x0 + 0.175, 2.00, front - 1.55), 0.13, Color("#e8d4a2"), PI * 0.5, bold_font)
	# 3-column × 2-tier steel member lockers against left-rear wall
	var lk_z0 := rear_z + 1.05
	var lk_z1 := rear_z + 2.25
	span(x0 + 0.12, x0 + 0.54, 0.19, 1.88, lk_z0, lk_z1, locker_grey)
	for li in range(3):
		var lz := lerpf(lk_z0 + 0.20, lk_z1 - 0.20, float(li) / 2.0)
		for tier in range(2):
			var ly := 0.62 + float(tier) * 0.82
			block(Vector3(x0 + 0.545, ly, lz), Vector3(0.015, 0.74, 0.34), wd.gym_dark if (li + tier) % 2 == 0 else wd.gym_accent)
			block(Vector3(x0 + 0.558, ly + 0.04, lz + 0.11), Vector3(0.015, 0.08, 0.02), paint.silver)
	# Water dispenser next to lockers
	var wd_p := Vector3(x0 + 0.34, 0.19, rear_z + 2.58)
	block(wd_p + Vector3(0, 0.46, 0), Vector3(0.34, 0.92, 0.34), wd.white)
	block(wd_p + Vector3(0.14, 0.64, 0), Vector3(0.08, 0.22, 0.22), paint.dark)
	_cyl(wd_p + Vector3(0, 1.12, 0), 0.13, 0.13, 0.38, wd.lightbox, 12)

	# Right Wall: Wall-Mounted Flat-Screen TV + Split AC Unit + Kettlebell/Mat Rack
	block(Vector3(x1 - 0.15, 2.18, front - 2.35), Vector3(0.06, 0.72, 1.24), paint.dark)
	block(Vector3(x1 - 0.185, 2.18, front - 2.35), Vector3(0.015, 0.64, 1.14), tv_screen)
	block(Vector3(x1 - 0.22, 2.66, front - 4.15), Vector3(0.24, 0.30, 1.02), wd.white)
	block(Vector3(x1 - 0.345, 2.57, front - 4.15), Vector3(0.02, 0.06, 0.88), paint.dark)
	# Compact kettlebell & rolled yoga mat rack along right wall
	var kr := Vector3(x1 - 0.38, 0.19, front - 2.85)
	block(kr + Vector3(0, 0.45, 0), Vector3(0.36, 0.04, 1.12), gunmetal)
	for sz: float in [-0.52, 0.52]:
		bar(kr + Vector3(0, 0, sz), kr + Vector3(0, 0.72, sz), 0.04, gunmetal)
	for ki in range(4):
		var kz := lerpf(-0.36, 0.36, float(ki) / 3.0)
		_cyl(kr + Vector3(0, 0.56, kz), 0.075, 0.065, 0.16, paint.dark if ki % 2 == 0 else wd.gym_accent, 10)
	for ym in range(3):
		_cyl(kr + Vector3(0, 0.24, -0.30 + float(ym) * 0.28), 0.07, 0.07, 0.62, plate_blue if ym != 1 else plate_red, 10)

	# --- 3. Commercial Gym Equipment ---
	# Front-Right: 3 High-Detail Matrix Commercial Treadmills facing the window
	for ti in range(3):
		var tx := x0 + 3.62 + float(ti) * 1.24
		_gym_matrix_treadmill(Vector3(tx, 0.19, front - 1.52))
	# Mid-Right: 2 Commercial Elliptical Cross-Trainers
	_gym_elliptical(Vector3(x0 + 4.12, 0.19, front - 3.98))
	_gym_elliptical(Vector3(x0 + 5.66, 0.19, front - 3.98))
	# Left-Center: Commercial Dual-Tower Cable Crossover Gantry + Incline Bench + Plate Tree
	_gym_cable_gantry(Vector3(x0 + 1.82, 0.19, front - 2.55))
	# Olympic Weight Plate Tree beside the gantry
	var pt := Vector3(x0 + 0.92, 0.19, front - 4.35)
	block(pt + Vector3(0, 0.03, 0), Vector3(0.56, 0.06, 0.56), paint.dark)
	bar(pt + Vector3(0, 0.05, 0), pt + Vector3(0, 1.02, 0), 0.06, gunmetal)
	for py_i in range(3):
		var py := 0.28 + float(py_i) * 0.28
		var r_p := 0.20 - float(py_i) * 0.03
		var p_mat: String = plate_red if py_i == 0 else (plate_blue if py_i == 1 else String(wd.fit_yellow))
		for side_s: float in [-1.0, 1.0]:
			bar(pt + Vector3(0, py, 0), pt + Vector3(side_s * 0.24, py, 0), 0.025, paint.silver)
			_cyl(pt + Vector3(side_s * 0.14, py, 0), r_p, r_p, 0.07, p_mat, 14, Vector3(0, 0, PI * 0.5))
	# Rear Mirror Wall: TWO Long 2-Tier Commercial Dumbbell Racks (16 pairs / 32 dumbbells!)
	_gym_dumbbell_rack(Vector3(x0 + 1.92, 0.19, rear_z + 0.58), 2.55)
	_gym_dumbbell_rack(Vector3(x1 - 1.88, 0.19, rear_z + 0.58), 2.55)

	# --- 4. 4-Bay Matte-Black Floor-to-Ceiling Glazing + Realistic Glass Entrance Door + Frosted Safety Stripe ---
	var bay_w := w / 4.0
	for i in range(5):
		var mx := lerpf(x0 + 0.04, x1 - 0.04, float(i) / 4.0)
		block(Vector3(mx, 1.60, front - 0.04), Vector3(0.062, 2.86, 0.10), wd.gym_dark)
	block(Vector3(mid, 3.00, front - 0.04), Vector3(w, 0.065, 0.10), wd.gym_dark)
	block(Vector3(mid, 2.52, front - 0.04), Vector3(w, 0.050, 0.095), wd.gym_dark)
	block(Vector3(mid, 0.22, front - 0.04), Vector3(w, 0.055, 0.10), wd.gym_dark)
	span(x0 + 0.06, x1 - 0.06, 0.24, 2.98, front - 0.055, front - 0.042, "GlazedStorefront")
	# Subtle frosted privacy/safety band across the middle of the glass + orange accent pinstripe
	block(Vector3(mid, 1.08, front - 0.032), Vector3(w - 0.16, 0.085, 0.004), frost_stripe)
	block(Vector3(mid, 1.03, front - 0.032), Vector3(w - 0.16, 0.018, 0.004), wd.gym_accent)
	# Left bay framed as real double/single glass entrance door with stainless push/pull handles & hours decal!
	var door_x := x0 + bay_w * 0.5
	block(Vector3(door_x, 2.48, front - 0.035), Vector3(bay_w - 0.10, 0.05, 0.09), gunmetal)
	block(Vector3(door_x, 0.26, front - 0.035), Vector3(bay_w - 0.10, 0.08, 0.09), gunmetal)
	for hx: float in [-0.08, 0.08]:
		bar(Vector3(door_x + hx, 0.92, front + 0.035), Vector3(door_x + hx, 1.54, front + 0.035), 0.022, paint.silver)
		block(Vector3(door_x + hx, 0.96, front + 0.005), Vector3(0.02, 0.02, 0.06), paint.silver)
		block(Vector3(door_x + hx, 1.50, front + 0.005), Vector3(0.02, 0.02, 0.06), paint.silver)
	block(Vector3(door_x, 1.26, front + 0.004), Vector3(1.12, 0.14, 0.006), wd.gym_dark)
	text_front("营业时间 08:00-22:00", Vector3(door_x, 1.26, front + 0.012), 0.068, Color("#f0ece2"), 0.0, bold_font)
	solid(x0, x1, rear_z, front)


func _gym_matrix_treadmill(at: Vector3) -> void:
	# Detailed Matrix-style commercial treadmill facing +Z (toward street glass)
	var gunmetal := ink("WdGymGunmetal", Color("#4e5256"), 9, 0.15)
	var belt_mat := ink("WdTreadBelt", Color("#252729"), 0, 0.22)
	var rail_gold := ink("WdTreadGoldTrim", Color("#c2a266"), 9, 0.14)
	var screen_ui := ink("WdTreadScreenUI", Color("#3a5a72"), 0, 0.08)
	var stop_red := ink("WdTreadStopRed", Color("#c83830"), 5, 0.14)
	materials[screen_ui].set_shader_parameter("glow", 0.56)

	var deck_tilt := Basis(Vector3.RIGHT, -0.055)
	block(at + Vector3(0, 0.12, -0.14), Vector3(0.78, 0.10, 1.66), gunmetal, deck_tilt)
	block(at + Vector3(0, 0.175, -0.16), Vector3(0.56, 0.022, 1.56), belt_mat, deck_tilt)
	# Subtle white center alignment line on running belt
	block(at + Vector3(0, 0.188, -0.16), Vector3(0.025, 0.004, 1.48), wd.white, deck_tilt)
	for sx: float in [-0.34, 0.34]:
		block(at + Vector3(sx, 0.178, -0.16), Vector3(0.105, 0.028, 1.58), paint.silver, deck_tilt)
		block(at + Vector3(sx * 1.14, 0.145, -0.16), Vector3(0.018, 0.022, 1.56), rail_gold, deck_tilt)
		block(at + Vector3(sx * 0.90, 0.04, -0.82), Vector3(0.06, 0.08, 0.08), paint.dark)
		block(at + Vector3(sx * 0.95, 0.06, 0.62), Vector3(0.07, 0.12, 0.12), paint.dark)
	block(at + Vector3(0, 0.09, -0.98), Vector3(0.76, 0.085, 0.09), paint.dark)

	# Sculpted contoured front motor shroud hood + silver accent bar
	block(at + Vector3(0, 0.22, 0.56), Vector3(0.76, 0.18, 0.42), paint.dark)
	block(at + Vector3(0, 0.28, 0.44), Vector3(0.72, 0.10, 0.30), gunmetal, Basis(Vector3.RIGHT, 0.32))
	block(at + Vector3(0, 0.24, 0.775), Vector3(0.46, 0.028, 0.015), paint.silver)

	# Swept heavy twin side upright columns + cantilevered armrests
	for sx: float in [-0.36, 0.36]:
		bar(at + Vector3(sx, 0.14, 0.64), at + Vector3(sx, 1.12, 0.46), 0.072, gunmetal)
		bar(at + Vector3(sx, 1.10, 0.46), at + Vector3(sx * 0.94, 1.08, 0.04), 0.056, paint.dark)
		bar(at + Vector3(sx * 0.94, 1.08, 0.04), at + Vector3(sx * 0.72, 1.04, 0.16), 0.048, gunmetal)
	# Swept front handlebar yoke + heart-rate pulse grips + red emergency stop key + water bottle tray
	bar(at + Vector3(-0.36, 1.14, 0.46), at + Vector3(0.36, 1.14, 0.46), 0.065, gunmetal)
	bar(at + Vector3(-0.24, 1.09, 0.34), at + Vector3(0.24, 1.09, 0.34), 0.044, paint.dark)
	for sx: float in [-0.14, 0.14]:
		block(at + Vector3(sx, 1.10, 0.33), Vector3(0.09, 0.032, 0.046), paint.silver)
	block(at + Vector3(0, 1.16, 0.48), Vector3(0.46, 0.08, 0.16), paint.dark)
	block(at + Vector3(0, 1.14, 0.38), Vector3(0.045, 0.035, 0.045), stop_red)
	for sx: float in [-0.20, 0.20]:
		_cyl(at + Vector3(sx, 1.18, 0.46), 0.042, 0.038, 0.07, gunmetal, 10)

	# Elevated Matrix HD Touchscreen Console (sculpted back-shell for street view + bright UI on runner face!)
	bar(at + Vector3(0, 1.16, 0.48), at + Vector3(0, 1.32, 0.46), 0.09, paint.dark)
	var screen_rot := Basis(Vector3.RIGHT, -0.34)
	block(at + Vector3(0, 1.46, 0.44), Vector3(0.56, 0.36, 0.085), paint.dark, screen_rot)
	# Street-facing back-shell bevel & Matrix silver badge
	block(at + Vector3(0, 1.46, 0.482), Vector3(0.44, 0.24, 0.025), gunmetal, screen_rot)
	block(at + Vector3(0, 1.50, 0.498), Vector3(0.24, 0.025, 0.01), paint.silver, screen_rot)
	# Runner-facing (-Z) glowing workout touchscreen UI
	block(at + Vector3(0, 1.47, 0.398), Vector3(0.49, 0.27, 0.018), screen_ui, screen_rot)
	block(at + Vector3(-0.12, 1.50, 0.386), Vector3(0.18, 0.12, 0.01), wd.gym_accent, screen_rot)
	block(at + Vector3(0.12, 1.50, 0.386), Vector3(0.16, 0.12, 0.01), wd.cool_glow, screen_rot)
	block(at + Vector3(0.0, 1.38, 0.386), Vector3(0.42, 0.05, 0.01), wd.white, screen_rot)


func _gym_elliptical(at: Vector3) -> void:
	var gunmetal := ink("WdGymGunmetal", Color("#4e5256"), 9, 0.15)
	block(at + Vector3(0, 0.05, -0.72), Vector3(0.64, 0.06, 0.10), paint.dark)
	block(at + Vector3(0, 0.05, 0.68), Vector3(0.64, 0.06, 0.10), paint.dark)
	bar(at + Vector3(0, 0.06, -0.72), at + Vector3(0, 0.06, 0.68), 0.07, gunmetal)
	_cyl(at + Vector3(0, 0.32, 0.44), 0.26, 0.26, 0.22, paint.dark, 18, Vector3(0, 0, PI * 0.5))
	_cyl(at + Vector3(0, 0.32, 0.44), 0.12, 0.12, 0.24, wd.gym_accent, 14, Vector3(0, 0, PI * 0.5))
	for i in range(2):
		var side := -1.0 if i == 0 else 1.0
		var px := side * 0.21
		var py_f := 0.24 if i == 0 else 0.40
		var py_r := 0.20 if i == 0 else 0.32
		bar(at + Vector3(px, py_f, 0.44), at + Vector3(px, py_r, -0.66), 0.04, paint.silver)
		block(at + Vector3(px, py_r + 0.04, -0.26), Vector3(0.18, 0.05, 0.42), paint.dark)
		var top_z := 0.36 if i == 0 else 0.18
		bar(at + Vector3(px, py_f, 0.44), at + Vector3(px * 1.25, 1.52, top_z), 0.036, gunmetal)
		bar(at + Vector3(px * 1.25, 1.22, top_z + (0.04 if i == 0 else -0.02)),
			at + Vector3(px * 1.25, 1.54, top_z), 0.044, paint.dark)
	bar(at + Vector3(0, 0.32, 0.52), at + Vector3(0, 1.38, 0.42), 0.08, gunmetal)
	bar(at + Vector3(-0.18, 1.22, 0.34), at + Vector3(0.18, 1.22, 0.34), 0.032, paint.silver)
	block(at + Vector3(0, 1.44, 0.40), Vector3(0.44, 0.28, 0.08), paint.dark, Basis(Vector3.RIGHT, -0.35))
	block(at + Vector3(0, 1.45, 0.365), Vector3(0.36, 0.18, 0.015), wd.cool_glow, Basis(Vector3.RIGHT, -0.35))


func _gym_cable_gantry(center: Vector3) -> void:
	var gunmetal := ink("WdGymGunmetal", Color("#4e5256"), 9, 0.15)
	var span_half := 1.18
	for side: float in [-1.0, 1.0]:
		var tx := center.x + side * span_half
		for dz: float in [-0.34, 0.34]:
			bar(Vector3(tx, center.y, center.z + dz), Vector3(tx, center.y + 2.38, center.z + dz), 0.068, paint.dark)
		block(Vector3(tx, center.y + 0.05, center.z), Vector3(0.36, 0.08, 0.88), gunmetal)
		block(Vector3(tx, center.y + 2.36, center.z), Vector3(0.28, 0.08, 0.78), gunmetal)
		for p in range(14):
			var py := center.y + 0.22 + float(p) * 0.095
			block(Vector3(tx, py, center.z), Vector3(0.16, 0.075, 0.36), paint.dark)
		block(Vector3(tx - side * 0.09, center.y + 0.86, center.z), Vector3(0.02, 1.28, 0.04), wd.fit_yellow)
		var rail_x := tx - side * 0.20
		bar(Vector3(rail_x, center.y + 0.12, center.z + 0.28), Vector3(rail_x, center.y + 2.32, center.z + 0.28), 0.036, paint.silver)
		block(Vector3(rail_x, center.y + 1.48, center.z + 0.28), Vector3(0.12, 0.14, 0.12), wd.gym_accent)
		bar(Vector3(rail_x, center.y + 1.48, center.z + 0.28), Vector3(rail_x - side * 0.22, center.y + 1.18, center.z + 0.28), 0.012, paint.iron)
		block(Vector3(rail_x - side * 0.22, center.y + 1.14, center.z + 0.28), Vector3(0.03, 0.12, 0.12), paint.silver)
	for dz: float in [-0.24, 0.24]:
		bar(Vector3(center.x - span_half, center.y + 2.34, center.z + dz),
			Vector3(center.x + span_half, center.y + 2.34, center.z + dz), 0.065, gunmetal)
	bar(Vector3(center.x - 0.55, center.y + 2.22, center.z + 0.30),
		Vector3(center.x + 0.55, center.y + 2.22, center.z + 0.30), 0.032, wd.gym_accent)
	# Adjustable incline bench underneath
	var bz := center.z + 0.05
	bar(Vector3(center.x, center.y + 0.18, bz - 0.55), Vector3(center.x, center.y + 0.18, bz + 0.55), 0.06, gunmetal)
	for sz: float in [-0.52, 0.52]:
		block(Vector3(center.x, center.y + 0.04, bz + sz), Vector3(0.46, 0.06, 0.08), paint.dark)
	bar(Vector3(center.x, center.y + 0.18, bz + 0.25), Vector3(center.x, center.y + 0.44, bz + 0.25), 0.05, gunmetal)
	block(Vector3(center.x, center.y + 0.46, bz + 0.26), Vector3(0.30, 0.08, 0.42), paint.dark)
	block(Vector3(center.x, center.y + 0.72, bz - 0.22), Vector3(0.30, 0.08, 0.72), paint.dark, Basis(Vector3.RIGHT, 0.62))


func _gym_dumbbell_rack(at: Vector3, rack_w: float) -> void:
	var gunmetal := ink("WdGymGunmetal", Color("#4e5256"), 9, 0.15)
	for sx: float in [-rack_w * 0.46, 0.0, rack_w * 0.46]:
		bar(at + Vector3(sx, 0.0, -0.22), at + Vector3(sx, 0.88, -0.22), 0.05, gunmetal)
		bar(at + Vector3(sx, 0.0, 0.22), at + Vector3(sx, 0.52, 0.22), 0.05, gunmetal)
		block(at + Vector3(sx, 0.03, 0.0), Vector3(0.08, 0.06, 0.52), paint.dark)
	var tray_tilt := Basis(Vector3.RIGHT, 0.24)
	block(at + Vector3(0, 0.46, 0.05), Vector3(rack_w, 0.045, 0.34), gunmetal, tray_tilt)
	block(at + Vector3(0, 0.82, -0.06), Vector3(rack_w, 0.045, 0.34), gunmetal, tray_tilt)
	for tier in range(2):
		var ty := (0.88 if tier == 0 else 0.54)
		var tz := (-0.04 if tier == 0 else 0.08)
		for di in range(8):
			var dx := lerpf(-rack_w * 0.44, rack_w * 0.44, float(di) / 7.0)
			var r_head := lerpf(0.052, 0.072, float(di) / 7.0) if tier == 0 else lerpf(0.074, 0.096, float(di) / 7.0)
			var dp := at + Vector3(dx, ty, tz)
			bar(dp + Vector3(0, 0, -0.10), dp + Vector3(0, 0, 0.10), 0.024, paint.silver)
			_cyl(dp + Vector3(0, 0, -0.10), r_head, r_head, 0.065, paint.dark, 10, Vector3(PI * 0.5, 0, 0))
			_cyl(dp + Vector3(0, 0, 0.10), r_head, r_head, 0.065, paint.dark, 10, Vector3(PI * 0.5, 0, 0))


# ==============================================================================
# 1F STOREFRONT 3: 兴华职业技术学校 — Realistic Chinese Vocational School Portal & Lobby
# ==============================================================================
func _bay_school_portal_lobby(x0: float, x1: float, front: float) -> void:
	var mid := (x0 + x1) * 0.5
	var w := x1 - x0
	var p_out := front + 0.44
	var col_w := 1.28
	var in_x0 := x0 + col_w
	var in_x1 := x1 - col_w
	var lobby_rear := front - 9.25
	var brass := ink("WdSchoolBrassPlaque", Color("#d2b26e"), 9, 0.14)
	var plaque_red := ink("WdSchoolRedBanner", Color("#9e2c26"), 5, 0.16)
	var grout := ink("WdLobbyTileGrout", Color("#b8b0a0"), 0, 0.16)
	var mat_grey := ink("WdLobbyDoorMat", Color("#4a4d50"), 3, 0.24)
	var exit_green := ink("WdExitSignGreen", Color("#2d9454"), 0, 0.06)
	materials[exit_green].set_shader_parameter("glow", 0.78)
	var gold_3d := ink("WdSchoolGold3D", Color("#ebe1c8"), 8, 0.12)
	var notice_blue := ink("WdNoticePaperBlue", Color("#d8e6f0"), 0, 0.10)
	var bench_blue := ink("WdBenchSeatBlue", Color("#3b556e"), 5, 0.18)

	# --- 1. Projecting Granite Portal Columns + Official Brass School Plaques + Warm Up-Down Sconces ---
	var col_xs: Array[float] = [x0 + col_w * 0.5, x1 - col_w * 0.5]
	var plaque_texts := ["兴\n华\n职\n业\n技\n术\n学\n校", "职\n业\n技\n能\n鉴\n定\n所"]
	for ci in range(2):
		var col_cx: float = col_xs[ci]
		span(col_cx - col_w * 0.5, col_cx + col_w * 0.5, 0.15, 0.62, front - 0.28, p_out, paint.base)
		span(col_cx - col_w * 0.5, col_cx + col_w * 0.5, 0.62, 3.14, front - 0.28, p_out - 0.02, paint.pillar_stone)
		# Subtle horizontal stone reveal seams on granite columns
		for sy: float in [1.22, 1.84, 2.46]:
			block(Vector3(col_cx, sy, p_out - 0.015), Vector3(col_w + 0.01, 0.016, 0.015), paint.riser)
		# Official Brushed-Brass Vertical Plaque mounted on each granite column!
		var p_off := -0.22 if ci == 0 else 0.22
		var pq := Vector3(col_cx + p_off, 1.66, p_out + 0.005)
		block(pq, Vector3(0.32, 1.48, 0.028), brass)
		block(pq + Vector3(0, 0.62, 0.016), Vector3(0.14, 0.14, 0.008), plaque_red)
		text_front(plaque_texts[ci], pq + Vector3(0, -0.06, 0.020), 0.118, Color("#241f18"), 0.0, bold_font)
		# Architectural matte-black up-down wall sconce on inner side of column
		var sc_x := col_cx + (0.34 if ci == 0 else -0.34)
		var sconce_pos := Vector3(sc_x, 2.28, p_out + 0.02)
		block(sconce_pos, Vector3(0.11, 0.30, 0.10), paint.dark)
		block(sconce_pos + Vector3(0, 0.16, 0), Vector3(0.09, 0.03, 0.08), wd.warm_glow)
		block(sconce_pos - Vector3(0, 0.16, 0), Vector3(0.09, 0.03, 0.08), wd.warm_glow)
		solid(col_cx - col_w * 0.5, col_cx + col_w * 0.5, front - 0.30, p_out)

	# --- 2. Projecting Stone-Trimmed Slate-Charcoal Header + 3D Raised Gold Lettering + Subtitle ---
	span(x0 - 0.08, x1 + 0.08, 3.12, F1_TOP, front - 0.28, p_out + 0.06, paint.pillar_stone)
	block(Vector3(mid, 3.58, p_out + 0.05), Vector3(w - 0.20, 0.80, 0.08), wd.portal_slate)
	block(Vector3(mid, 3.98, p_out + 0.07), Vector3(w - 0.12, 0.03, 0.10), brass)
	_text3d("兴 华 职 业 技 术 学 校", Vector3(mid, 3.65, p_out + 0.10), 0.42, 0.045, gold_3d)
	text_front("XINGHUA VOCATIONAL & TECHNICAL SCHOOL", Vector3(mid, 3.30, p_out + 0.102), 0.105, Color("#d4ccb8"), 0.0, bold_font)

	# --- 3. Wide Open Walkable Lobby Floor (Travertine Grid + Entrance Mat) & Coffered Ceiling ---
	span(in_x0, in_x1, 0.14, 0.175, lobby_rear, p_out, wd.lobby_floor)
	# Subtle 1.2m travertine tile grout grid lines
	for gx in range(1, 10):
		var tx := lerpf(in_x0, in_x1, float(gx) / 10.0)
		block(Vector3(tx, 0.177, (lobby_rear + p_out) * 0.5), Vector3(0.012, 0.004, p_out - lobby_rear), grout)
	for gz in range(1, 8):
		var tz := lerpf(lobby_rear, p_out, float(gz) / 8.0)
		block(Vector3(mid, 0.177, tz), Vector3(in_x1 - in_x0, 0.004, 0.012), grout)
	# Ribbed dark-grey anti-slip entrance doormat across the open central doorway
	block(Vector3(mid, 0.182, front - 0.18), Vector3(4.80, 0.012, 1.08), mat_grey)
	# Ceiling, soffit, recessed LED ceiling panels & hanging floor guide sign
	span(in_x0, in_x1, 3.48, F1_TOP, lobby_rear, front, wd.showroom_wall)
	span(in_x0, in_x1, 3.12, 3.48, front - 0.35, front + 0.02, paint.soffit)
	span(in_x0 - 0.18, in_x0, 0.175, 3.50, lobby_rear, front - 0.20, wd.showroom_wall)
	span(in_x1, in_x1 + 0.18, 0.175, 3.50, lobby_rear, front - 0.20, wd.showroom_wall)
	span(in_x0, in_x1, 0.175, 3.50, lobby_rear - 0.20, lobby_rear, wd.showroom_wall)
	for rx in range(4):
		var lx := lerpf(in_x0 + 1.6, in_x1 - 1.6, float(rx) / 3.0)
		for rz in range(3):
			var lz := lerpf(front - 1.6, lobby_rear + 1.8, float(rz) / 2.0)
			block(Vector3(lx, 3.46, lz), Vector3(0.46, 0.03, 0.46), paint.aluminum)
			block(Vector3(lx, 3.445, lz), Vector3(0.40, 0.02, 0.40), wd.warm_glow)
	add_omni_light(Vector3(mid - 2.4, 3.15, front - 2.2), Color("#ffd67a"), 1.40, 7.0)
	add_omni_light(Vector3(mid + 2.4, 3.15, front - 2.2), Color("#ffd67a"), 1.40, 7.0)
	add_omni_light(Vector3(mid, 3.15, front - 5.6), Color("#ffcf6e"), 1.05, 6.0)
	# Suspended directional floor guide sign in the lobby center (positioned cleanly below the glass transom!)
	for hx: float in [-1.20, 1.20]:
		bar(Vector3(mid + hx, 3.48, front - 2.40), Vector3(mid + hx, 2.62, front - 2.40), 0.012, paint.silver)
	block(Vector3(mid, 2.48, front - 2.40), Vector3(3.05, 0.30, 0.045), wd.portal_slate)
	block(Vector3(mid, 2.63, front - 2.40), Vector3(3.05, 0.022, 0.05), brass)
	text_front("2F 电工/焊工实训   3F 烹饪/面点   4F 服装/教务", Vector3(mid, 2.48, front - 2.372), 0.105, Color("#f0e6cc"), 0.0, bold_font)

	# --- 4. Lobby Entrance Glazing + 4 Open Folded-Back Glass Door Leaves ---
	var gz := front - 0.18
	var open_x0 := mid - 2.60
	var open_x1 := mid + 2.60
	block(Vector3(mid, 2.72, gz), Vector3(in_x1 - in_x0, 0.055, 0.09), paint.frame)
	span(in_x0 + 0.05, in_x1 - 0.05, 2.75, 3.12, gz - 0.01, gz + 0.01, "GlazedStorefront")
	for side_seg: Vector2 in [Vector2(in_x0, open_x0), Vector2(open_x1, in_x1)]:
		var smid := (side_seg.x + side_seg.y) * 0.5
		for mx: float in [side_seg.x + 0.03, smid, side_seg.y - 0.03]:
			block(Vector3(mx, 1.45, gz), Vector3(0.055, 2.56, 0.09), paint.frame)
		span(side_seg.x + 0.04, side_seg.y - 0.04, 0.175, 2.72, gz - 0.01, gz + 0.01, "GlazedStorefront")
		solid(side_seg.x, side_seg.y, gz - 0.12, gz + 0.12)
	for d_x: float in [open_x0 + 0.08, open_x0 + 0.86, open_x1 - 0.86, open_x1 - 0.08]:
		var dz_c := gz - 0.52
		block(Vector3(d_x, 1.44, dz_c), Vector3(0.05, 2.52, 0.96), "GlazedStorefront")
		block(Vector3(d_x, 2.68, dz_c), Vector3(0.055, 0.05, 0.98), paint.frame)
		block(Vector3(d_x, 0.20, dz_c), Vector3(0.055, 0.05, 0.98), paint.frame)
		bar(Vector3(d_x, 0.18, dz_c - 0.48), Vector3(d_x, 2.70, dz_c - 0.48), 0.05, paint.frame)
		bar(Vector3(d_x + (0.04 if d_x < mid else -0.04), 1.00, dz_c - 0.34),
			Vector3(d_x + (0.04 if d_x < mid else -0.04), 1.42, dz_c - 0.34), 0.018, paint.silver)

	# --- 5. Left Lobby: Wood-Slat Motto Backdrop Wall + L-Shaped Reception Desk + Equipment ---
	# Vertical oak-slat feature wall with raised gold school motto ("厚德精技 · 笃行致远")
	block(Vector3(in_x0 + 0.03, 1.85, front - 2.95), Vector3(0.05, 2.95, 3.10), paint.wood)
	for sl in range(14):
		var sz := lerpf(front - 4.35, front - 1.55, float(sl) / 13.0)
		block(Vector3(in_x0 + 0.065, 1.85, sz), Vector3(0.03, 2.88, 0.045), paint.wood_light)
	block(Vector3(in_x0 + 0.085, 2.28, front - 2.95), Vector3(0.02, 0.54, 2.40), wd.portal_slate)
	text_front("厚 德 精 技  ·  笃 行 致 远", Vector3(in_x0 + 0.10, 2.34, front - 2.95), 0.155, Color("#f2d894"), PI * 0.5, bold_font)
	text_front("报名咨询 · 实训登记 · 证书查询", Vector3(in_x0 + 0.10, 2.12, front - 2.95), 0.082, Color("#d8d2c4"), PI * 0.5, bold_font)
	# Light-Oak L-Shaped Reception Desk + White Marble Countertop + Desktop PC + Phone + Visitor Log
	span(in_x0 + 0.35, in_x0 + 3.15, 0.175, 1.08, front - 4.10, front - 3.35, paint.wood_light)
	span(in_x0 + 2.40, in_x0 + 3.15, 0.175, 1.08, front - 4.10, front - 1.85, paint.wood_light)
	span(in_x0 + 0.30, in_x0 + 3.22, 1.08, 1.14, front - 4.16, front - 3.28, wd.white)
	span(in_x0 + 2.34, in_x0 + 3.22, 1.08, 1.14, front - 4.16, front - 1.80, wd.white)
	# Desktop monitor, keyboard, landline phone, visitor register & "咨询接待" desk plaque
	block(Vector3(in_x0 + 2.75, 1.34, front - 2.75), Vector3(0.04, 0.34, 0.54), paint.dark)
	block(Vector3(in_x0 + 2.72, 1.16, front - 2.75), Vector3(0.14, 0.04, 0.18), paint.dark)
	block(Vector3(in_x0 + 2.54, 1.15, front - 2.75), Vector3(0.14, 0.015, 0.40), paint.dark)
	block(Vector3(in_x0 + 2.86, 1.18, front - 2.18), Vector3(0.20, 0.07, 0.22), paint.dark)
	block(Vector3(in_x0 + 2.98, 1.155, front - 3.55), Vector3(0.24, 0.025, 0.32), notice_blue)
	block(Vector3(in_x0 + 3.12, 1.22, front - 2.35), Vector3(0.03, 0.14, 0.34), wd.portal_slate)
	text_front("咨询接待", Vector3(in_x0 + 3.145, 1.22, front - 2.35), 0.068, Color("#f2d894"), PI * 0.5, bold_font)
	_potted_plant(Vector3(in_x0 + 0.55, 0.175, front - 1.45), 1.55, true)
	solid(in_x0 + 0.25, in_x0 + 3.22, front - 4.16, front - 1.80)

	# Rear-Left Courtyard Window + 3-Seat Steel Lobby Waiting Bench
	var rw_pos := Vector3(in_x0 + 2.45, 1.75, lobby_rear + 0.04)
	block(rw_pos, Vector3(1.96, 1.56, 0.03), wd.cool_glow)
	block(rw_pos + Vector3(0, -0.36, 0.02), Vector3(1.86, 0.68, 0.02), wd.foliage_bright)
	for sx: float in [-0.95, 0.0, 0.95]:
		block(rw_pos + Vector3(sx, 0, 0.04), Vector3(0.05, 1.58, 0.04), paint.frame)
	for sy: float in [-0.76, 0.35, 0.76]:
		block(rw_pos + Vector3(0, sy, 0.04), Vector3(1.98, 0.05, 0.04), paint.frame)
	# 3-seat steel lobby waiting bench below rear-left window
	var wb := Vector3(in_x0 + 2.45, 0.175, lobby_rear + 0.68)
	bar(wb + Vector3(-0.78, 0.38, 0), wb + Vector3(0.78, 0.38, 0), 0.045, paint.silver)
	for lx: float in [-0.72, 0.72]:
		bar(wb + Vector3(lx, 0, -0.18), wb + Vector3(lx, 0.38, 0), 0.04, paint.dark)
		bar(wb + Vector3(lx, 0, 0.18), wb + Vector3(lx, 0.38, 0), 0.04, paint.dark)
	for si in range(3):
		var sx := lerpf(-0.56, 0.56, float(si) / 2.0)
		block(wb + Vector3(sx, 0.43, 0.04), Vector3(0.46, 0.05, 0.42), bench_blue)
		block(wb + Vector3(sx, 0.66, -0.16), Vector3(0.46, 0.40, 0.045), bench_blue, Basis(Vector3.RIGHT, -0.12))
	solid(wb.x - 0.85, wb.x + 0.85, wb.z - 0.25, wb.z + 0.28)

	# --- 6. Rear-Right: Grand Granite Staircase w/ Anti-Slip Nosing + Glowing EXIT Sign ---
	var st_x0 := mid + 0.15
	var st_x1 := mid + 3.75
	var st_mid := (st_x0 + st_x1) * 0.5
	var n_steps := 13
	for s in range(n_steps):
		var sy := 0.175 + float(s + 1) * 0.185
		var sz := front - 4.85 - float(s) * 0.29
		span(st_x0, st_x1, 0.175, sy, sz - 0.31, sz, paint.riser)
		span(st_x0 - 0.02, st_x1 + 0.02, sy - 0.03, sy + 0.005, sz - 0.31, sz + 0.02, paint.threshold)
		# Authentic yellow anti-slip step nosing strip along each granite tread!
		block(Vector3(st_mid, sy + 0.007, sz - 0.02), Vector3(st_x1 - st_x0 - 0.24, 0.004, 0.028), wd.fit_yellow)
	var land_y := 0.175 + float(n_steps) * 0.185
	span(st_x0, st_x1, land_y - 0.18, land_y, lobby_rear, front - 8.55, paint.threshold)
	var lw_pos := Vector3(st_mid, land_y + 0.58, lobby_rear + 0.04)
	block(lw_pos, Vector3(2.24, 0.96, 0.03), wd.cool_glow)
	block(lw_pos + Vector3(0, -0.22, 0.02), Vector3(2.14, 0.44, 0.02), wd.foliage_bright)
	for sx: float in [-1.09, 0.0, 1.09]:
		block(lw_pos + Vector3(sx, 0, 0.04), Vector3(0.05, 0.98, 0.04), paint.frame)
	for sy: float in [-0.46, 0.46]:
		block(lw_pos + Vector3(0, sy, 0.04), Vector3(2.26, 0.05, 0.04), paint.frame)
	for rail_x: float in [st_x0 + 0.08, st_x1 - 0.08]:
		var p_bot := Vector3(rail_x, 1.05, front - 4.85)
		var p_top := Vector3(rail_x, land_y + 0.90, front - 8.55)
		bar(p_bot, p_top, 0.042, paint.silver)
		bar(p_bot - Vector3(0, 0.26, 0), p_top - Vector3(0, 0.26, 0), 0.022, paint.dark)
		for b_i in range(7):
			var t := float(b_i) / 6.0
			var bx_p := p_bot.lerp(p_top, t)
			bar(bx_p - Vector3(0, 0.88, 0), bx_p, 0.022, paint.iron)
	# Glowing green "安全出口 EXIT" wall sign beside staircase
	block(Vector3(st_x0 - 0.55, 2.75, front - 4.78), Vector3(0.42, 0.16, 0.04), exit_green)
	text_front("安全出口 EXIT", Vector3(st_x0 - 0.55, 2.75, front - 4.752), 0.06, Color("#f2fff4"), 0.0, bold_font)
	solid(st_x0, st_x1, lobby_rear, front - 4.80)

	# --- 7. Right Wall: Red-Header School Bulletin Board, Floor Directory & Honor Trophy Display ---
	# Red-header glass-framed school bulletin board ("校务公开 · 招生简章") with pinned A4 notices
	var bb_z := front - 2.30
	block(Vector3(in_x1 - 0.03, 1.72, bb_z), Vector3(0.06, 1.24, 1.68), paint.wood)
	block(Vector3(in_x1 - 0.065, 2.18, bb_z), Vector3(0.015, 0.24, 1.58), plaque_red)
	text_front("校务公开  ·  招生简章", Vector3(in_x1 - 0.078, 2.18, bb_z), 0.085, Color("#f5e8c4"), -PI * 0.5, bold_font)
	block(Vector3(in_x1 - 0.062, 1.58, bb_z), Vector3(0.015, 0.92, 1.58), wd.white)
	for ni in range(4):
		var nz := lerpf(bb_z - 0.56, bb_z + 0.56, float(ni) / 3.0)
		block(Vector3(in_x1 - 0.072, 1.74, nz), Vector3(0.008, 0.34, 0.26), notice_blue if ni % 2 == 0 else wd.curtain)
		block(Vector3(in_x1 - 0.072, 1.34, nz), Vector3(0.008, 0.32, 0.26), wd.curtain if ni % 2 == 0 else notice_blue)
	# Floor Directory Board ("楼层索引 1F-4F") further back along right wall
	var dir_z := front - 4.15
	block(Vector3(in_x1 - 0.03, 1.72, dir_z), Vector3(0.06, 1.18, 0.98), wd.portal_slate)
	block(Vector3(in_x1 - 0.065, 2.14, dir_z), Vector3(0.012, 0.20, 0.88), brass)
	text_front("楼层索引\n4F 服装 / 教务\n3F 烹饪 / 面点\n2F 电工 / 焊工\n1F 接待 / 大厅", Vector3(in_x1 - 0.074, 1.66, dir_z), 0.076, Color("#ebe3cf"), -PI * 0.5, bold_font)

	_potted_plant(Vector3(st_x0 - 0.65, 0.175, front - 5.40), 1.15)
	_potted_plant(Vector3(st_x1 + 0.45, 0.175, front - 5.10), 1.25)
	_potted_plant(Vector3(in_x1 - 0.65, 0.175, front - 1.15), 1.35)

	solid(in_x0 - 0.25, in_x0 + 0.05, lobby_rear, front)
	solid(in_x1 - 0.05, in_x1 + 0.25, lobby_rear, front)
	solid(in_x0, in_x1, lobby_rear - 0.30, lobby_rear + 0.10)
