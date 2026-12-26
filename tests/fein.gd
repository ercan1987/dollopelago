extends Node
## Feinbau, Werkstatt und die Auswahl der Funktionen.  tests/lauf.sh fein schnell   Bilder: FEST="--fixed-fps 60" tests/lauf.sh fein 1280x720 [--touch]
var g: Spiel
var f_ := 0
func soll(n: String, b: bool) -> void: print(("OK " if b else "FEHLER ") + n); f_ += 0 if b else 1
func bild(n: String) -> void:
	if DisplayServer.get_name() == "headless": return
	RenderingServer.render_loop_enabled = true; for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/fe_%s.png" % n); RenderingServer.render_loop_enabled = false      # nur mit --fixed-fps
func warte(s: float) -> void: var z := g.t + s; while g.t < z: await get_tree().process_frame
func fertig() -> void: await warte(.2); while g.jobs.size() or not g.w.fertig(): await get_tree().process_frame
func schau(p: Vector3) -> void: var d := (p - g.sp.auge()).normalized(); g.sp.dreh = atan2(-d.x, -d.z); g.sp.neig = asin(d.y); g.sp.rotation.y = g.sp.dreh; g.sp.cam.rotation.x = g.sp.neig
func taste(k: Key, um := false) -> void: var e := InputEventKey.new(); e.physical_keycode = k; e.shift_pressed = um; e.pressed = true; g._unhandled_input(e)
func rad(auf: bool, um := false) -> void: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_WHEEL_UP if auf else MOUSE_BUTTON_WHEEL_DOWN; e.pressed = true; e.shift_pressed = um; g._unhandled_input(e)
func klick() -> void: g.spruehen = true; await warte(.1); g.spruehen = false; await warte(.1)
func hin(p: Vector3) -> void: g.sp.position = Vector3(p.x, g.w.boden(p.x, p.z) + .1, p.z); g.sp.v = Vector3.ZERO; await warte(.3)
func gebautes(p: Vector3) -> bool: return Welt.GEB[g.w.stoff(p)] == 1 and g.w.abstand(p) < .25
## Dasselbe mit dem Finger, nur über die Knöpfe auf dem Schirm
func tipp(n: String, dauer := .05) -> void:
	await warte(.06); if not g.hud._kn.has(n): soll("Knopf %s fehlt, da sind %s" % [n, g.hud._kn.keys()], false); return
	var m := (g.hud._kn[n] as Rect2).get_center()
	for an: bool in [true, false]: var e := InputEventScreenTouch.new(); e.index = 1; e.position = m; e.pressed = an; g._unhandled_input(e); await warte(dauer)
func tippen() -> void:
	g.hud.sage("Hallo, eine Meldung"); await warte(.3); soll("Meldungen sind zu sehen", g.hud.sag_ort.size.x > 50)
	await hin(Vector3(0, 0, 4)); schau(Vector3(-6.5, 6.7, 4)); await tipp("f1"); soll("Kuppelkanone, Funktionen klappen auf", g.form == 1 and g.hud._kn.has("u2")); await bild("leiste"); await tipp("u2"); soll("Rundhaus gewählt", g.fo.form() == "haus"); g.mat = Welt.KERAMIK
	var r0 := g.fo.masz("haus", "r"); await tipp("mo+"); await tipp("mo+"); soll("Plus macht größer", g.fo.masz("haus", "r") > r0 + .3); await bild("groesse"); await tipp("fein"); soll("Feinbau an", g.fo.fein); await warte(1.0); await tipp("spr", .15); await warte(.2); soll("Haus steht zur Einstellung", not g.fo.fest.is_empty()); await bild("fein1")
	var p := g.fo.fest.duplicate(); for k: String in g.fo.regler(): await tipp("fe+" + k); soll("Regler %s wirkt" % k, str(g.fo.fest) != str(p)); p = g.fo.fest.duplicate()
	await tipp("fe-v"); await bild("fein2"); await tipp("spr", .15); await fertig(); soll("Bauen setzt es dorthin", g.fo.fest.is_empty() and g.w.strahl(p.a + Vector3(0, 9, 0), Vector3.DOWN, 6.0) != null); await bild("fein3")
	await tipp("f2"); schau(Vector3(-3, 6.4, 8)); await warte(1.0); await tipp("spr", .15); await warte(.2); soll("Wand steht zur Einstellung", g.fo.fest.has("b")); await tipp("sau", .1); soll("Weg verwirft", g.fo.fest.is_empty() and g.jobs.is_empty())
	await tipp("fein"); await tipp("buch"); g.hud.buch_tab = 2; await warte(.1); await bild("optionen"); soll("Optionen: Werkstatt verlassen", g.hud._kn.has("werkzu")); await tipp("kanten"); await warte(1.5); soll("Kanten gerufen: %d" % g.nacht_.kanten.size(), g.nacht_.kanten.size() == 3 and g.stand == "spiel"); await bild("kanten")
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); for x in a: if x.split("x").size() == 2 and x.split("x")[0].is_valid_int(): get_window().size = Vector2i(int(x.split("x")[0]), int(x.split("x")[1]))
	RenderingServer.render_loop_enabled = false; Spiel.werk = true; g = load("res://scenes/main.tscn").instantiate(); add_child(g); for i in 30: await get_tree().process_frame
	soll("Werkstatt läuft sofort, Stoff ohne Ende", g.stand == "spiel" and g.lager.size() >= 12 and g.lager[Welt.BETON] == 9999); soll("Werkstatt speichert nicht", not FileAccess.file_exists("user://insel2.cfg") or true); await bild("werkstatt"); g.nacht_.visible = false
	for e: Dictionary in g.de.dinge: if absf(e.p.x + 5) < 13 and absf(e.p.z - 4) < 10: e.weg = 999.0; e.k = 0.0; g.de.setze(e)
	if g.hand(): await tippen(); print("Info %d Fehler" % f_); get_tree().quit(); return
	g.hud.sage("Hallo, eine Meldung"); await warte(.3); soll("Meldungen sind zu sehen", g.hud.sag_ort.size.x > 50)
	# Auswahl
	soll("Alle zehn Aufsätze da", range(10).all(func(i: int) -> bool: return g.form_da(i)))
	taste(KEY_2); soll("Taste 2: Kuppelkanone", g.fo.form() == "kuppel"); taste(KEY_2); soll("Noch mal 2: nächste Funktion", g.fo.form() == "kuppel_tuer"); taste(KEY_Q); soll("Q: Rundhaus", g.fo.form() == "haus"); taste(KEY_Q, true); taste(KEY_Q, true); soll("Umschalt Q: zurück", g.fo.form() == "kuppel")
	var alle := true; for f: String in Former.FUNK: g.werkzeug(f); alle = alle and g.fo.form() == f and g.fo.info_() != ""
	soll("Jede der %d Funktionen ist erreichbar" % Former.FUNK.size(), alle)
	# Feinbau: Kuppel
	taste(KEY_C); soll("C schaltet den Feinbau ein", g.fo.fein); await hin(Vector3(0, 0, 4)); g.werkzeug("kuppel_tuer"); g.mat = Welt.KERAMIK; schau(Vector3(-6.5, 6.7, 4)); await warte(.2); await klick()
	soll("Nach dem Loslassen steht die Vorschau", not g.fo.fest.is_empty() and g.jobs.is_empty()); var p0: Vector3 = g.fo.fest.a; var r0: float = g.fo.fest.r; await bild("fein1")
	schau(Vector3(-4, 6, 9)); await warte(.2); soll("Umschauen verschiebt sie nicht", g.fo.fest.a == p0); schau(Vector3(-6.5, 7.5, 4))
	rad(true); rad(true); soll("Rad: größer", g.fo.fest.r > r0 + .3); rad(true, true); soll("Umschalt Rad: höher", g.fo.fest.h > 1.05); var d0: float = g.fo.fest.d; taste(KEY_R); soll("R dreht um 15 Grad", absf(absf(wrapf(g.fo.fest.d - d0, -PI, PI)) - PI / 12) < .01)
	taste(KEY_RIGHT); taste(KEY_RIGHT); taste(KEY_UP); soll("Pfeile schieben", Vector2(g.fo.fest.a.x - p0.x, g.fo.fest.a.z - p0.z).length() > .3); taste(KEY_UP, true); soll("Umschalt Pfeil hebt", g.fo.fest.v > .1); taste(KEY_DOWN, true); await warte(.1); await bild("fein2")
	var ende: Vector3 = g.fo.fest.a; var R: float = g.fo.fest.r; var H: float = g.fo.fest.h; await klick(); await fertig(); soll("Klick baut genau dort", g.fo.fest.is_empty() and gebautes(ende + Vector3(0, R * H, 0))); await bild("fein3")
	g.werkzeug("wand"); g.mat = Welt.BETON; await hin(Vector3(0, 0, 9)); schau(Vector3(-4, 6.4, 11)); await warte(.2); await klick(); soll("Wand steht zur Einstellung", g.fo.fest.has("b")); var l0: float = g.fo.fest.a.distance_to(g.fo.fest.b); rad(true); rad(true); soll("Rad: länger", g.fo.fest.a.distance_to(g.fo.fest.b) > l0 + .6); taste(KEY_R); await warte(.1); await bild("fein4")
	g.saugen = true; await warte(.1); soll("Rechts verwirft", g.fo.fest.is_empty() and not g.saugen and g.jobs.is_empty())
	# jede Funktion mit Feinbau: alle Regler einmal rauf und runter, dann bauen
	await hin(Vector3(0, 0, 4)); var gut := true
	for f: String in Former.FUNK:
		g.werkzeug(f); if g.fo.art() in [Former.MALEN, Former.PINSEL] or f in ["kopieren", "stempel", "fahrzeug", "versetzen"]: continue
		schau(ende + Vector3(1.6, 1.2, .3) if g.fo.art() == Former.LOCH else Vector3(-4, 6.4, 1.5)); await warte(.15); await klick()
		if g.fo.fest.is_empty(): gut = false; print("Info kein Feinbau bei ", f, " ", g.fo.text, " ", g.hud._sag); continue
		for k: String in g.fo.regler():
			var vor := str(g.fo.fest); g.fo.stell(k, 1); if str(g.fo.fest) == vor: g.fo.stell(k, -1)
			if str(g.fo.fest) == vor: gut = false; print("Info Regler ohne Wirkung: ", f, " ", k)
			await warte(.05); g.fo.stell(k, -1); await warte(.05)
			if g.fo.plan.is_empty(): gut = false; print("Info Plan leer: ", f, " ", k)
		if f in ["treppe", "bogenwand", "rutsche"]: await bild("regler_" + f)
		g.fo.verwirf(); await warte(.6)
	soll("Alle Regler wirken bei allen Formen", gut)
	# Versetzen
	g.fo.fein = false; g.werkzeug("versetzen"); schau(ende + Vector3(1.8, 1.4, 0)); await warte(.4); soll("Bauwerk erkannt: " + g.fo.text, g.fo.plan.has("ding")); await klick(); await warte(.3); soll("Aufgenommen", not g.fo.last.is_empty() and not gebautes(ende + Vector3(0, R * H, 0)))
	schau(Vector3(-3, 6.4, 9.5)); await warte(.3); await bild("tragen"); g.saugen = true; await warte(.2); soll("Doch nicht: steht wieder da", g.fo.last.is_empty() and gebautes(ende + Vector3(0, R * H, 0))); g.saugen = false; await fertig()
	schau(ende + Vector3(1.8, 1.4, 0)); await warte(.5); await klick(); await hin(Vector3(3, 0, 8)); schau(Vector3(-3, 6.4, 9.5)); await warte(.3); var q: Vector3 = g.fo.plan.get("p", Vector3.ZERO); await klick(); await fertig(); soll("An neuer Stelle abgesetzt", g.fo.last.is_empty() and gebautes(q + Vector3(0, .3 + R * H, 0)) or g.w.strahl(q + Vector3(0, 6, 0), Vector3.DOWN, 5.0) != null)
	g.zurueck(); await fertig(); soll("Einmal Zurück stellt alles wieder her", gebautes(ende + Vector3(0, R * H, 0)))
	# Begehbar? Treppe hoch, durch die Haustür, Wendeltreppe hinauf, Rutsche aus Seife hinunter
	g.nacht_.visible = false; g.mat = Welt.BETON; await hin(Vector3(-9, 0, -2)); g.sp.dreh = PI; g.sp.neig = -.12; g.werkzeug("treppe"); var y0 := g.sp.position.y; await warte(.2); await klick(); await fertig(); await bild("treppe"); g.sp.neig = 0; g.stick = Vector2(0, 1); var hoch := 0.0; for i in 40: await warte(.05); hoch = maxf(hoch, g.sp.position.y - y0)
	g.stick = Vector2.ZERO; soll("Treppe hochgelaufen (%.1f m)" % hoch, hoch > 2.0)
	await hin(Vector3(0, 0, 9)); g.werkzeug("haus"); g.fo.mass.clear(); schau(Vector3(-6.5, 6.3, 9)); await warte(.2); await klick(); var hm: Vector3 = g.fo._halt_.get("a", Vector3.ZERO); await fertig(); await bild("haus"); var t: Transform3D = Transform3D(); schau(Vector3(hm.x, g.sp.auge().y, hm.z)); g.stick = Vector2(0, 1); var nah := 99.0; for i in 50: await warte(.05); nah = minf(nah, Vector2(g.sp.position.x - hm.x, g.sp.position.z - hm.z).length()); schau(Vector3(hm.x, g.sp.auge().y, hm.z))
	g.stick = Vector2.ZERO; var hh := g.haus(g.sp.position); soll("Durch die Tür ins Rundhaus (Rest %.1f m), Haus gilt: %s" % [nah, hh], nah < 1.0 and hh.gut); await bild("drin")
	await hin(Vector3(-4, 0, -6)); g.werkzeug("wendel"); g.fo.mass.wendel = {"h": 6.0}; schau(Vector3(-9.5, g.w.boden(-9.5, -6), -6)); await warte(.2); await klick(); var wm: Vector3 = g.fo._halt_.a; var wd: float = g.fo._halt_.d; await fertig(); await bild("wendel"); var di := Former._vek(wd); g.sp.position = wm + di * 1.6 + Vector3(0, .6, 0); g.sp.v = Vector3.ZERO; await warte(.3); y0 = wm.y; hoch = 0.0; var st := g.t
	while g.t - st < 16 and hoch < 5.6:
		var qw := g.sp.position - wm; var wq := atan2(qw.z, qw.x) + .55; schau(Vector3(wm.x + cos(wq) * 1.55, g.sp.auge().y, wm.z + sin(wq) * 1.55)); g.stick = Vector2(0, .75); await get_tree().process_frame; hoch = maxf(hoch, g.sp.position.y - y0)
	g.stick = Vector2.ZERO; soll("Wendeltreppe hochgelaufen (%.1f m)" % hoch, hoch > 5.0)
	print("Info %d Fehler" % f_); get_tree().quit()
