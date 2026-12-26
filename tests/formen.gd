extends Node
## Bilder jeder Funktion wie ein Spieler sie benutzt: Vorschau, Ziehen, Ergebnis.  FEST="--fixed-fps 60" tests/lauf.sh formen 1280x720 [--touch] [--nur=wand/ring] [--ohne=2] [--klein]
var g: Spiel
var ohne := ""
func bild(n: String) -> void:
	if n.right(1) in ohne or DisplayServer.get_name() == "headless": return
	RenderingServer.render_loop_enabled = true; for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/fo_%s.png" % n); RenderingServer.render_loop_enabled = false      # nur mit --fixed-fps
func netz_weg() -> void: g.saugen = false; g.fo.aus(); g.stand = "bild"
func warte(s: float) -> void: var z := g.t + s; while g.t < z: await get_tree().process_frame
func schau(p: Vector3) -> void: var d := (p - g.sp.auge()).normalized(); g.sp.dreh = atan2(-d.x, -d.z); g.sp.neig = asin(d.y); g.sp.rotation.y = g.sp.dreh; g.sp.cam.rotation.x = g.sp.neig
const M := [Welt.GUMMI, Welt.KERAMIK, Welt.BETON, Welt.MOOS, Welt.HONIG, Welt.TURBO, Welt.SEIFE, Welt.LEUCHT]
func _ready() -> void:
	var nur := ""; for x: String in OS.get_cmdline_user_args(): if x.begins_with("--nur="): nur = x.substr(6)
	for x: String in OS.get_cmdline_user_args(): if x.begins_with("--ohne="): ohne = x.substr(7)
	RenderingServer.render_loop_enabled = false; get_window().size = Vector2i(1280, 720); for x: String in OS.get_cmdline_user_args(): if x.split("x").size() == 2 and x.split("x")[0].is_valid_int(): get_window().size = Vector2i(int(x.split("x")[0]), int(x.split("x")[1]))
	g = load("res://scenes/main.tscn").instantiate(); add_child(g); for i in 60: await get_tree().process_frame
	g.los(); g.formen_frei = 10; g.auftrag = 19; g.nacht_.kennt = true; g.einst.friedlich = true; g.hud.neu_t = 9; for e: Dictionary in g.de.dinge: if absf(e.p.x + 5) < 13 and absf(e.p.z - 4) < 10: e.weg = 999.0; e.k = 0.0; g.de.setze(e)
	g.nacht_.visible = "--klecks" in OS.get_cmdline_user_args(); var nr := 0; var f_ := 0
	for f: String in Former.FUNK:
		nr += 1; if nur != "" and not f in nur.split("/"): continue
		var m: int = M[nr % M.size()]; g.lager = {m: 9000}; g.mat = m; g.fo.mass.clear(); g.werkzeug(f); g.hud._sag_t = 0; var ar := g.fo.art()
		g.sp.position = Vector3(0, g.w.boden(0, 4) + .1, 4); g.sp.v = Vector3.ZERO; await warte(.4); var a := Vector3(-6, 6.7, 1); var b := Vector3(-6.5, 6.7, 7)
		if ar == Former.FUSS: b = Vector3(-12, 7, 5) if f != "rutsche" else Vector3(-9, 6.6, 5); a = b
		if ar == Former.PUNKT: a = Vector3(-6.5, 6.7, 4); b = a + Vector3(0, 0, 3.4)
		if f in Former.HOCHZIEH: b = a + Vector3(0, 6, 0)
		var steht: bool = ar in [Former.LOCH, Former.BOHR, Former.DING] and f != "stempel" or f in ["faerben", "glaetten"]; var hinten := Vector3(-6.5, 7.6, 4)
		if steht:
			var j := g._job("kuppel", Vector3(-6.5, g.w.boden(-6.5, 4), 4), Vector3.ZERO, .37, 2.4); if f == "tunnel": j = g._job("strang", Vector3(-6.5, 6.4, 4), Vector3(-6.5, 6.4, 4), 3.0, 0)
			if f == "fahrzeug": j = g._job("platte", Vector3(-6.5, 7.2, 4), Vector3(-6.5, 7.2, 4), .38, 1.4)
			j.b = j.a; g.jobs.append(j); await warte(1.5); a = Vector3(-4.3, 7.4, 4.2); b = a; if f == "fenster" or f == "loch": a = Vector3(-4.5, 7.9, 5.4); b = a
			if f == "fahrzeug": a = Vector3(-6.3, 7.2, 4); b = a
			if ar == Former.PINSEL: a = Vector3(-4.6, 8.2, 3.2); b = Vector3(-4.6, 8.2, 5.0)
			if f == "faerben": g.mat = Welt.LEUCHT; g.lager[g.mat] = 9000
			if f == "kappen": a = Vector3(-4.8, 8.4, 4.0); b = a
		if f == "stempel":
			if g.vorlagen.is_empty(): g.jobs.append(g._job("kuppel", Vector3(-6.5, g.w.boden(-6.5, 4), 4), Vector3(-6.5, g.w.boden(-6.5, 4), 4), .37, 2.0)); await warte(1.5); schau(hinten); await warte(.3); g._kopiere(Vector3(-6.5, 7, 4), 3.0); await warte(.3); g.werkzeug("stempel")
			g.lager = {m: 9000}; g.mat = m; a = Vector3(-3, 6.4, 7.5); b = a
		schau(a); await warte(.3); await bild(f + "_0"); var da: int = g.lager[g.mat]; g.spruehen = true; await warte(.05)
		for i in 40: var k := i / 39.0; schau(a.lerp(b, k) + Vector3(0, sin(i * 1.1) * .06, cos(i * .8) * .05)); await warte(.035)
		var ko: int = g.fo.plan.get("k", 0); var tx: String = g.fo.text; await bild(f + "_1"); g.spruehen = false; await warte(.1); var ms := 0.0
		for i in 130: var t0 := Time.get_ticks_usec(); g._baue(); ms = maxf(ms, (Time.get_ticks_usec() - t0) / 1000.0); await get_tree().process_frame
		var echt: int = da - g.lager[g.mat]; var gut := ko == 0 or absf(echt - ko) < maxf(14, ko * .22) or ar == Former.FUSS and echt < ko      # liegt zum Teil im Boden; if not gut: f_ += 1
		print("%s %-12s %-40s Kosten geschätzt %d, echt %d, längster Schritt %.1f ms" % ["OK" if gut else "FEHLER", f, tx, ko, echt, ms])
		if f == "versetzen": schau(Vector3(-3, 6.4, 8.5)); await warte(.3); await bild(f + "_1"); g.spruehen = true; await warte(.1); g.spruehen = false; await warte(1)
		var mi := (a + b) * .5; if ar == Former.FUSS: mi = Vector3(-5, 7, 4.5)
		g.sp.position = Vector3(-1.5, g.w.boden(-1.5, 10) + .1, 10); if f == "kappen": g.sp.position.y += 3; g.sp.v.y = 0
		await warte(.3 if f != "kappen" else .05); schau(mi + Vector3(0, .8, 0)); g.fo.aus(); await warte(.02); g.spruehen = false; netz_weg(); await bild(f + "_2")
		g.stand = "spiel"; g.fo.aus(); for i in 3: g.zurueck()
		if steht or f == "stempel": var c := Vector3(-6.5, 8.5, 4); for q in 3: g.jobs.append({"f": "strang", "a": (c - Welt.O) / Welt.V, "b": (c - Welt.O) / Welt.V, "r": .1, "h": 0.0, "m": m, "y": 0, "y1": 0, "p": c})
		g.w.laden("res://assets/welt/insel.bin"); g.w.alles(); g.jobs.clear(); for x in g.eigene.duplicate(): g.zerlege(x)
		var z := g.t; await warte(.1); while not g.w.fertig(): await get_tree().process_frame
		if g.t - z > 1.5: print("Info %s: Netze neu nach %.1f s" % [f, g.t - z])
	print("Info Abweichungen bei den Kosten: %d" % f_); get_tree().quit()
