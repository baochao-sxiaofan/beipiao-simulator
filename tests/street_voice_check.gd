extends SceneTree

const Dialogue = preload("res://street/street_dialogue.gd")
const People = preload("res://street/street_interactions.gd")
var ui := Dialogue.new()
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		push_error(label)


func check_line(cue: String) -> void:
	var path := "res://assets/dialogue/yang_ziwen/%s.wav" % cue
	check(ui.voice.playing and ui.voice.stream.resource_path == path and ui.voice.stream.get_length() > 1.0, cue)


func _run() -> void:
	root.add_child(ui)
	ui.talk_to(People.PEOPLE.MixueClerk)
	check_line("entry")
	for item in People.PEOPLE.MixueClerk.items:
		ui._yang_after_buy(item)
		check_line("buy_" + item[0])
	ui._yang_entry()
	check_line("regular")
	for cue in ["stage1_part1", "stage1_part2", "stage1_gf", "stage1_end", "casual_chat", "startup_trigger"]:
		ui.call("_yang_" + cue)
		check_line(cue)
	ui.dismiss()
	check(not ui.voice.playing, "离开后停止")
	ui.talk_to(People.PEOPLE.MixueClerk)
	check_line("regular")
	ui.talk_to(People.PEOPLE.RiverOrchard)
	check(not ui.voice.playing, "切换角色无串音")
	ui.queue_free()
	await create_timer(0.4).timeout
	print("Voice failures: ", failures)
	quit(failures)
