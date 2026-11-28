@tool
extends RefCounted

const FACE := preload("res://assets/NotoSansSC.ttf")


static func at_weight(weight: int) -> FontVariation:
	var variation := FontVariation.new()
	variation.base_font = FACE
	var weight_tag := TextServerManager.get_primary_interface().name_to_tag("wght")
	variation.variation_opentype = {weight_tag: weight}
	return variation
