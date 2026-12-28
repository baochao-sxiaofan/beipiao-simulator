extends SceneTree

const Map = preload("res://street/commercial_street.tscn")
const Game = preload("res://street/street_game.gd")
const L = Game.Layout
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func run() -> void:
	root.size = Vector2i(1360,850)
	var g: Game = Map.instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var d := g.dialogue
	var panel := d.recruitment_panel
	var args := OS.get_cmdline_user_args()
	d.set_hour_for_test(9.5)
	for i in panel.Listings.BOOTHS.size():
		var listing: Dictionary = panel.Listings.BOOTHS[i]
		check(g.clerks_by_name.has(listing.staff),"mapped store "+listing.staff)
		if i == 3:
			check(listing.staff=="NoodleOwner" and panel.Listings.titles(i)=="后厨帮工","noodle shop")
		for job in listing.jobs:
			var costs := panel.Listings.shift_costs(job)
			check(costs.size()==3 and costs.min()>0 and costs[1]==d.progress.food_cost((job.end-job.start)*60),"costs "+job.title)
		var multiple: bool = listing.jobs.size()>1
		var center := L.MarketPlan.booth_center(i) + L.MARKET_OFFSET
		g.ground_point = center - Vector2(0,1.1)
		g._update_interaction_prompt()
		check(not d.is_open(),"back of board %d"%i)
		g.ground_point = center + Vector2(.72,1.4)
		check(g._static_ground_clear(g.ground_point,.33),"access %d"%i)
		g._update_view()
		g._update_world_time(true)
		g._update_interaction_prompt()
		check(panel.visible and d.is_open() and panel.booth==i and not g.hud.board.visible,"approach %d"%i)
		check(panel.tabs[1].visible == multiple and panel.tabs[0].visible == multiple,"tabs %d"%i)
		if not args.is_empty() and i in [0,3,5]:
			for frame in 8: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(args[0]+"/booth%d.png"%i)
		if i==3:
			panel.select(0)
			check(panel.is_processing(),"pulse active")
			panel.set_process(false)
			for frame in 33:
				if frame > 0: panel._process(panel.PULSE_SECONDS/32.)
				if frame % 8 == 0:
					var expected := panel.GREEN.lerp(panel.WHITE,[0.,.5,1.,.5,0.][frame/8])
					check(panel.loss.bg_color.is_equal_approx(expected),"pulse %d"%frame)
				if not args.is_empty() and frame % 8 == 0:
					await process_frame
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png(args[0]+"/pulse%02d.png"%frame)
			panel.set_process(true)
		if multiple:
			panel.tabs[1].pressed.emit()
			check(panel.selected==1 and panel.loss.bg_color==panel.GREEN,"switch %d"%i)
		panel.closed.emit()
		check(not panel.is_processing(),"stop blinking %d"%i)
		g._update_interaction_prompt()
		check(not d.is_open() and g.hud.board.visible,"dismiss %d"%i)
		g._try_talk()
		check(panel.visible and panel.selected==0,"reopen %d"%i)
		d.dismiss()
		g.ground_point.x += 1.2
		g._update_interaction_prompt()
		check(not d.is_open(),"aisle %d"%i)
		g.ground_point.x -= 1.2
		g._update_interaction_prompt()
		check(panel.visible,"return %d"%i)
		d.dismiss()
	check(d.cash==1000 and d.progress.labor_shifts==0,"read only")
	print("Recruitment checks, failures: ",failures)
	quit(failures)
