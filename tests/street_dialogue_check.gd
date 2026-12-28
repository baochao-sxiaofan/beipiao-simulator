extends SceneTree

const MAP := preload("res://street/commercial_street.tscn")
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1


func _run() -> void:
	var game := MAP.instantiate()
	root.add_child(game)
	game.dialogue.set_hour_for_test(14)
	game.set_physics_process(false)
	var ui = game.dialogue
	game.ground_point = Vector2(13.45, -4.35)
	game._update_view()
	game._update_interaction_prompt()
	game._update_interaction_focus(1.0)
	var near_fov: float = game.camera.fov
	check(ui.prompt.visible and near_fov < game.walking_fov, "店前推镜")
	game._try_talk()
	check(ui.dialogue.visible and ui.dialogue.position.y >= ui.size.y and not game.hud.board.visible, "从屏幕下方入场")
	game._update_interaction_focus(1.0)
	check(game.camera.fov < near_fov and game.interaction_focus == 1.0, "进入对话")
	ui.dismiss()
	game._try_talk()
	await create_timer(0.5).timeout
	check(ui.dialogue.get_rect().end.y <= ui.size.y and ui.dialogue.position.y > 0, "快速重开后面板就位")
	ui._shen_show_menu()
	await process_frame
	check(not ui.dialogue.visible and ui.clothing_shop.visible and ui.clothing_shop.cards.get_child_count() >= 7, "进入服装选购界面")
	var shop_preview_jacket: MeshInstance3D = ui.clothing_shop.preview.model.clothing.parts["上衣"]
	check(shop_preview_jacket.mesh != game.actor.clothing.parts["上衣"].mesh, "选购界面实时试穿预览")
	ui.clothing_shop._reset_try_on()
	check(shop_preview_jacket.mesh == game.actor.clothing.parts["上衣"].mesh, "恢复当前穿搭")
	ui.clothing_shop._select_garment(ui.person.items[0])
	var before_cash: int = ui.cash
	ui.clothing_shop._buy_selected(true)
	check(ui.cash == before_cash - int(ui.person.items[0][2]) and ui.worn_outfit == String(ui.person.items[0][0]) and ui.shen_bought, "选购界面购买并穿戴")
	check(game.actor.clothing.parts["上衣"].mesh == shop_preview_jacket.mesh, "购买后同步主角建模")
	ui.clothing_shop._back_to_dialogue()
	await process_frame
	check(ui.dialogue.visible and not ui.clothing_shop.visible, "返回服装店对话")
	ui._shen_show_menu()
	await process_frame
	ui.dismiss()
	game.ground_point = game.Layout.SPAWN
	game._update_interaction_prompt()
	game._update_interaction_focus(1.0)
	check(game.camera.fov == game.walking_fov and game.hud.board.visible, "离开后恢复")
	game.queue_free()
	await process_frame
	quit(failures)
