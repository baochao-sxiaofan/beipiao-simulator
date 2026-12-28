extends RefCounted

static var cache := {}
const GOLD := "#ffda69"
const WHITE := "#fffaf0"

static func tier(score: int) -> int:
	return 0 if score>=70 else (1 if score>=40 else 2)

static func icon(kind: String, stage := 0, tint := WHITE) -> Texture2D:
	var key := kind+str(stage)+tint
	if cache.has(key): return cache[key]
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><g stroke="%s" stroke-width="3.3" stroke-linecap="round" stroke-linejoin="round" fill="none">' % (WHITE if kind in ["outfit","裤子","鞋子","jacket","knit","boot"] else tint)
	svg += paths(kind,stage,tint) + '</g></svg>'
	var image := Image.new()
	if image.load_svg_from_string(svg,2.0)!=OK: push_error("Invalid player icon "+kind)
	cache[key] = ImageTexture.create_from_image(image)
	return cache[key]

static func paths(kind: String, s: int, tint_for_outfit: String) -> String:
	match kind:
		"饥饿值":
			return [
				'<path d="M23 5v10q0 14 10 8C48 7 64 26 54 43Q45 59 26 50Q16 44 15 58H7Q8 35 23 40Q32 40 26 32Q15 30 15 16V5"/><path stroke="#ffda69" d="M48 32Q48 46 36 45M42 31l-3 5"/>',
				'<path d="M23 5v11q0 13 10 10C50 14 58 34 48 45Q41 53 26 48Q16 44 15 58H7Q8 35 23 40Q32 40 26 32Q15 30 15 16V5"/><path d="M43 31l-5 3 5 3-6 4"/>',
				'<path d="M23 5v11q0 14 10 12C46 19 52 39 41 45Q36 48 26 46Q16 44 15 58H7Q8 35 23 40Q32 40 26 34Q15 30 15 16V5"/><path d="M37 31l-4 3 6 3-5 4M49 18l6-5M52 24h7M53 31l5 4"/>'][s]
		"情绪":
			return '<circle cx="32" cy="32" r="25"/>' + [
				'<path d="M17 27q5-10 10 0M37 27q5-10 10 0M19 37q13 20 26 0Z"/>',
				'<path d="M22 23v5M42 23v5M23 42h18"/>',
				'<path d="M17 26l10-5M37 21l10 5M22 45q10-14 20 0M20 32l-3 5q3 5 6 0ZM44 32l-3 5q3 5 6 0Z"/>'][s]
		"健康":
			var arm: String = [
				'M24 27Q17 19 12 26L13 17L18 16L17 9L9 9Q2 17 3 32Q8 41 19 37L23 43L23 56',
				'M25 28Q19 25 12 30L12 20L16 18L15 12L8 12Q4 21 5 34Q11 39 21 36L25 44L25 56',
				'M27 29L13 34L11 25L14 22L11 17L6 19L8 40L23 36L27 45L27 56'][s]
			return '<circle cx="32" cy="17" r="7"/><path d="%s"/><path transform="translate(64 0) scale(-1 1)" d="%s"/>' % [arm,arm] + ['<path d="M22 32q10 10 20 0M32 38v13M27 44h10M27 50h10"/>','<path d="M26 34q6 5 12 0"/>','<path d="M28 35l4 2 4-2M29 41h6"/>'][s]
		"整洁":
			return '<path d="M22 8Q32 21 42 8L52 12L61 26L50 32L46 27V56H18V27L14 32L3 26L12 12Z"/><path d="M20 10Q32 30 44 10"/>' + ['<path stroke="#ffda69" d="M31 29v13M25 36h12"/>','<path fill="#ba926c" stroke="none" d="M21 43q-2-8 6-8l5 5-3 8-6 1Z"/>','<path fill="#ad8763" stroke="none" d="M17 42l6-10 8 4 5 10-5 9H18ZM35 23l9 1-1 10-6-3ZM9 20l5-6 7 5-6 6Z"/><path d="M23 38l6 4-5 4M39 40l-3 6"/>'][s]
		"体力": return '<g transform="rotate(-35 32 32)"><path d="M18 28h28v8H18zM4 25v14h6V25zM54 25v14h6V25z"/><rect x="10" y="15" width="9" height="34" rx="3"/><rect x="45" y="15" width="9" height="34" rx="3"/></g>'
		"学历": return '<path d="M3 23L32 10L61 23L32 36ZM14 29v15q18 14 36 0V29M57 26v17l-2 6h5l-3-6"/>'
		"工作经验": return '<path d="M27 5h10l2 7 5 2 7-4 6 8-4 6 2 4 6 1v9l-7 2-2 5 4 6-7 6-6-4-5 2-2 6h-9l-2-7-5-2-6 4-7-7 4-6-2-5-6-2v-9l7-2 2-5-4-6 7-7 6 5 5-2Z"/><circle cx="32" cy="32" r="10"/>'
		"专业能力": return '<path d="M56 10L45 21L36 18L34 10L43 3Q23 3 26 24L6 44Q-1 56 14 59L21 55L40 34Q60 35 56 10Z"/><circle cx="14" cy="50" r="3"/>'
		"bread": return '<path fill="#ca8746" d="M8 31Q3 12 27 10Q56 4 58 24V44Q58 50 48 52L17 57Q7 57 8 49Z"/><path fill="#efbe77" d="M8 31Q1 16 20 16Q42 15 36 33V54L16 57Q8 57 8 50Z"/><path d="M30 10l6 6M41 10l6 6"/>'
		"water": return '<path fill="#719bbd" d="M25 12V5h14v7l-1 5 7 10v28q-1 6-13 3-12 3-13-3V27l7-10Z"/><path d="M25 13h14M19 31h26M19 45h26M26 23l-2 4"/>'
		"drink": return '<path d="M11 18h42L46 57H18ZM34 17l5-12h12M16 30q12-6 18 0t15 0"/><circle cx="32" cy="41" r="5"/>'
		"food": return '<path d="M5 31h54q-3 19-21 21v4H26v-4Q8 47 5 31ZM19 24q-6-4 0-10M32 24q-7-5 0-14M45 24q-6-4 0-10"/>'
		"jacket": return '<path fill="%s" d="M22 8H42L43 13L54 18L60 50L51 52L44 30V54H20V30L13 52L4 50L10 18L21 13Z"/><path d="M32 9V53M20 48H44M22 28H27M37 28H42"/>' % tint_for_outfit
		"knit": return '<path fill="%s" d="M21 9L32 32L43 9L54 17L60 52H51L45 32V56H19V32L13 52H4L10 17Z"/><path d="M32 32V55M19 49H45M16 14L28 33M48 14L36 33"/>' % tint_for_outfit
		"boot": return '<path fill="%s" d="M7 13H33V26L43 35Q60 37 59 52H7Z"/><path d="M7 46H58M8 20H31M26 27H33M30 32H37"/>' % tint_for_outfit
		"裤子": return '<path fill="%s" d="M16 6H48L53 57H38L32 25L26 57H11Z"/><path d="M16 14H48M32 14V21M17 23L23 15M47 23L41 15"/>' % tint_for_outfit
		"鞋子": return '<path fill="%s" d="M6 47V22L17 25L25 16L42 32Q60 35 59 47Z"/><path d="M6 41H58M30 23L24 29M36 28L30 34"/>' % tint_for_outfit
		"outfit": return '<path fill="#%s" d="M22 8L32 21L42 8L52 12L61 26L50 32L46 27V56H18V27L14 32L3 26L12 12Z"/><path d="M32 21v34M22 9l2 15 8-3 8 3 2-15M37 33h5"/>' % Color(tint_for_outfit).to_html(false)
	return '<path d="M9 21h46l-3 36H12ZM21 27V15a11 11 0 0 1 22 0v12M24 40h16"/>'
