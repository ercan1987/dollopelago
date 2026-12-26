extends Node
## Bilder und Messwerte von fernen Inseln: tests/lauf.sh reise 960x540 [--nur=1,0]   schnell = nur messen
var g: Spiel
func bild(n: String) -> void:
	if DisplayServer.get_name() == "headless": return
	for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/r_%s.png" % n)
func schau(p: Vector3) -> void: var d := (p - g.sp.auge()).normalized(); g.sp.dreh = atan2(-d.x, -d.z); g.sp.neig = asin(d.y)
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var nur := ""; for x in a: if x.begins_with("--nur="): nur = x.substr(6)
	for x in a: if x.split("x").size() == 2 and x.split("x")[0].is_valid_int(): get_window().size = Vector2i(int(x.split("x")[0]), int(x.split("x")[1]))
	g = load("res://scenes/main.tscn").instantiate(); add_child(g); for i in 4: await get_tree().process_frame
	g.los(); g.formen_frei = 9; if "nacht" in a: g.nacht = 1; g.nacht_soll = 1; g.au.nr = 0
	var L := [Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1)]
	if nur: L = [Vector2i(int(nur.get_slice(",", 0)), int(nur.get_slice(",", 1)))]
	RenderingServer.render_loop_enabled = false      # nur mit --fixed-fps
	for q: Vector2i in L:
		var I := g.w.arch.insel(q); g.wild.titel_t = 0; var t := Time.get_ticks_usec(); var r := RandomNumberGenerator.new(); r.seed = 3; var bes := Vector3(I.m.x, 0, I.m.y); var bw := 0.0
		for v in 40: var w := r.randf() * TAU; var p := I.m + Vector2(cos(w), sin(w)) * I.r * r.randf_range(.45, .85); var h := I.hoehe(p.x, p.y); if h > 5.6 and h > bw and h < 12 and I.frei(p.x, p.y, 2): bw = h; bes = Vector3(p.x, h, p.y)
		g.sp.position = Vector3(bes.x, 24, bes.z); g.w.sofort(g.sp.position); var t1 := Time.get_ticks_usec(); g.w.rechne(1000000000); var t2 := Time.get_ticks_usec(); g.sp.position.y = g.w.boden(bes.x, bes.z) + .2; g.sp.v = Vector3.ZERO
		print("Info %s %s %s r %.0f Form %d Teile %d Schätze %d: rechnen %.0f ms, Netz %.0f ms" % [q, I.name_, Archipel.ARTEN[I.art][0], I.r, I.form, I.teile.size(), I.schatz.size(), (t1 - t) / 1000.0, (t2 - t1) / 1000.0])
		for i in 30: await get_tree().process_frame
		var fr := 0.0
		for v in 24: var c := v * TAU / 24; var d := Vector3(cos(c), -.04, sin(c)); var tr: Variant = g.w.strahl(g.sp.auge(), d, 45); var l: float = 45.0 if tr == null else g.sp.auge().distance_to(tr); l -= absf(wrapf(c - atan2(I.m.y - bes.z, I.m.x - bes.x), -PI, PI)) * 6; if l > fr: fr = l; schau(g.sp.auge() + d)
		for i in 40: await get_tree().process_frame
		RenderingServer.render_loop_enabled = true; for i in 3: await get_tree().process_frame
		await bild("%d_%d" % [q.x, q.y]); g.tcam.position = Vector3(I.m.x + I.r * 1.1, 30, I.m.y + I.r * 1.25); g.tcam.look_at(Vector3(I.m.x, 6, I.m.y)); g.tcam.make_current(); g.hud.visible = false; await bild("%d_%d_o" % [q.x, q.y]); g.hud.visible = true; g.sp.cam.make_current(); RenderingServer.render_loop_enabled = false
	get_tree().quit()
