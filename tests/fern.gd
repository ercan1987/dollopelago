extends Node
## Spielt die endlose Welt durch: hinausfahren, Schatz, Bewohner, kneten, Fahne, heimreisen, speichern. --bilder macht Fotos
var g: Spiel
var fehler := 0
var bilder := false
var L: Array[float] = []
var _t := 0
var miss := false
func _process(_d: float) -> void:
	var n := Time.get_ticks_usec(); if miss: L.append((n - _t) / 1000.0)
	_t = n
func soll(n: String, ok: bool) -> void: print(("OK " if ok else "FEHLER ") + n); fehler += 0 if ok else 1
func warte(s: float) -> void: var z := g.t + s; while g.t < z: await get_tree().process_frame
func bild(n: String) -> void:
	if not bilder: return
	RenderingServer.render_loop_enabled = true; for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/f_%s.png" % n); RenderingServer.render_loop_enabled = false      # nur mit --fixed-fps
func schau(p: Vector3) -> void: var d := (p - g.sp.auge()).normalized(); g.sp.dreh = atan2(-d.x, -d.z); g.sp.neig = asin(d.y); g.sp.rotation.y = g.sp.dreh; g.sp.cam.rotation.x = g.sp.neig
func messe(n: String) -> void:
	miss = false; L.sort(); var m := 0.0; for x in L: m += x
	print("Info %-20s Mittel %.2f  95%% %.2f  99%% %.2f  längstes %.1f ms (%d Bilder)" % [n, m / L.size(), L[int(L.size() * .95)], L[int(L.size() * .99)], L[-1], L.size()]); L.clear()
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); bilder = "--bilder" in a; get_window().size = Vector2i(1280, 720); for x in a: if x.split("x").size() == 2 and x.split("x")[0].is_valid_int(): get_window().size = Vector2i(int(x.split("x")[0]), int(x.split("x")[1]))
	if bilder: RenderingServer.render_loop_enabled = false
	g = load("res://scenes/main.tscn").instantiate(); add_child(g); for i in 90: await get_tree().process_frame
	await bild("titel"); g.los(); g.formen_frei = 9; g.auftrag = 19; await warte(1)
	# Mit dem Kahn hinaus nach Osten
	var k := g.de.kahn; k.position = Vector3(46, Welt.WASSER, 4); k.gier = PI / 2; g.sp.faehrt = k; g.sp.position = k.sitz(); g.sp.dreh = -PI / 2; await warte(.3); miss = true; g.stick = Vector2(0, 1); var I := g.w.arch.insel(Vector2i(1, 0)); var st := g.t
	while g.t - st < 25 and g.wild.ufer(I, g.sp.position) > 3 and (absf(k.tempo) > .5 or g.t - st < 2): await get_tree().process_frame; if absf(g.t - st - 3) < .01: await bild("fahrt")
	messe("Kahnfahrt"); g.stick = Vector2.ZERO; soll("Fern gefahren: %.0f m, Fenster %s" % [k.position.x, Welt.ecke], k.position.x > 80 and Welt.ecke.x >= 6)
	g.steig(); await warte(.5); var q := I.m; g.sp.position = Vector3(q.x, g.w.boden(q.x, q.y) + .2, q.y); await warte(2.5); soll("Insel entdeckt: %s" % g.wild.titel, g.wild.besucht.has(Vector2i(1, 0))); await bild("angekommen")
	# Zu Fuß durch die Landschaft: laufen, dabei rechnet das Fenster weiter
	miss = true; for i in 8: g.sp.dreh = i * .8; g.stick = Vector2(0, 1); await warte(1.2)
	messe("Zu Fuß"); g.stick = Vector2.ZERO
	# Schatz
	var e: Dictionary = g.wild.an[Vector2i(1, 0)]; soll("Schätze da: %d" % e.truhen.size(), e.truhen.size() == I.schatz.size()); var t: Dictionary = e.truhen[0]; g.sp.position = t.n.position + Vector3(2.6, .6, 0); g.sp.v = Vector3.ZERO; await warte(.7); schau(t.n.position); await bild("schatz")
	var v0 := g.entdeckt.size(); g.sp.position = t.n.position + Vector3(.5, .4, 0); await warte(.6); soll("Schatz geöffnet: %s" % Welt.NAME[g.mat], g.wild.truhen_auf.size() == 1 and g.entdeckt.size() == v0 + 1); await bild("schatz2")
	for b: Dictionary in e.truhen: if b.tief: soll("Ein Schatz liegt vergraben", g.w.abstand(b.n.position + Vector3(0, .4, 0)) < .1)
	# Kneten am Mischtopf
	g.lager = {Welt.GUMMI: 900, Welt.HONIG: 900, Welt.WOLKE: 900, Welt.BETON: 900, Welt.LEHM: 300}; g.mat = Welt.GUMMI; g.sp.position = Vector3(q.x, g.w.boden(q.x, q.y) + .2, q.y); await warte(1.0); g._stelle("topf", Welt.KERAMIK, g.sp.position + Vector3(2, 0, 0), 0); await warte(.3); soll("Mischtopf in der Nähe", g._nah)
	g.mische_auf(); await warte(.2)
	for z: Array in [["m7", "m12", [7, 12]], ["m%d" % Welt.knete(7, 12), "m14", [7, 12, 14]], ["m%d" % Welt._aus[1 << 7 | 1 << 12 | 1 << 14], "m5", null]]:
		g.zutat(z[0]); await warte(.2); if z[2] and z[2].size() == 2: await bild("mischer")
		g.zutat(z[1]); await warte(1.8); if z[2] == null: soll("Vier Stoffe sind zu viel", g.ergebnis == -4); continue
		soll("%s: %s" % [Welt.NAME[g.ergebnis], g.kann_text(g.ergebnis)], g.ergebnis > 21 and Welt.TEILE[g.ergebnis] == z[2])
	await bild("mischer2"); g.mische_zu(); await warte(.2)
	# Der Stoff kann beides: hüpfen und kleben
	var m: int = Welt.knete(7, 12); g.lager[m] = 3000; g.mat = m; g.werkzeug("kuppel"); g.sp.position = Vector3(q.x, g.w.boden(q.x, q.y) + .1, q.y); await warte(.5); var bo := g.sp.position - Vector3(0, 0, 7); bo.y = g.w.boden(bo.x, bo.z); g.jobs.append(g._job("kuppel", Vector3(bo.x, g.w.boden(bo.x, bo.z), bo.z), bo, .37, 3.2)); await warte(1.2); schau(Vector3(bo.x, bo.y + 1.5, bo.z)); await bild("kuppel")
	soll("Kuppel aus Mischung steht (%d)" % g.menge(bo, 5, m), g.menge(bo, 5, m) > 200 and g.menge(bo, 5, Welt.GUMMI) > 200); g.sp.position = Vector3(bo.x, g.w.boden(bo.x, bo.z) + 3, bo.z); g.sp.v = Vector3.ZERO; var hv := 0.0; for i in 60: await get_tree().process_frame; hv = maxf(hv, g.sp.v.y)
	soll("Mischung federt (%.1f)" % hv, hv > 5)
	# Bewohner
	var wer: Kiesel = null; var wo := Vector2i.ZERO
	for f: Vector2i in [Vector2i(1, 1), Vector2i(0, 1), Vector2i(1, -1), Vector2i(-1, 1)]: var J := g.w.arch.insel(f); if J.bereit and J.wer != null: wo = f; break
	soll("Bewohner gibt es auf %s" % g.w.arch.insel(wo).name_, wo != Vector2i.ZERO); var ort: Vector3 = g.w.arch.insel(wo).wer; g.w.sofort(ort); g.sp.position = ort + Vector3(3, 2, 3); await warte(3)
	for x in g.leute: if x.wild == wo: wer = x
	if wer: print("Info ", wer.position, " ich ", g.sp.position, " ", g.wild.titel, " ", g.au._fremder())
	soll("Bewohner %s steht da" % (wer.name_ if wer else "?"), wer != null and g.texte().wer == wer.name_); schau(wer.position + Vector3(0, .8, 0)); await warte(.3); await bild("bewohner"); print("Info Wunsch: %s | %s" % [g.texte().t, g.texte().tipp])
	var wm: int = wer.wunsch.m; g.lager[wm] = 3000; g.mat = wm; g.jobs.append(g._job("kuppel", wer.position, wer.position, .37, 3.0)); await warte(1.0); for i in 9: g.w.saug(wer.position + Vector3(3, .4 + i % 3 * .6, -.6 + i / 3 * .6), .9)
	await warte(1.5); soll("Haus gebaut: %s %d" % [g.haus(wer.position), g.menge(wer.position, 5.5, wm)], wer.hat_haus and g.wild.haeuser.has(wo)); await bild("haus")
	# Fahne, Karte, Heimreise, zurück
	g._stelle("fahne", Welt.REGEN, g.sp.position + Vector3(1, 0, 0), 0); g.buch_auf(); await warte(.3); await bild("karte"); g.reise_zu(Vector2i.ZERO); await warte(1.0); soll("Zu Hause: %s" % g.sp.position, Welt.ecke == Vector2i.ZERO and g.sp.position.length() < 25 and g.sp.steht); await warte(.5); await bild("daheim")
	soll("Heimatboden heil", absf(g.w.boden(5, 4) - 6.0) < 1.5 and g.menge(Vector3(9, 6.6, -5), 5, Welt.BETON) > 100); g.reise_zu(wo); await warte(1.5); soll("Haus steht noch: %d" % g.menge(ort, 5.5, wm), g.menge(ort, 5.5, wm) > 100 and g.sp.position.distance_to(ort) < 12)
	# Speichern und laden
	g.w._fern_neu = true; g.w.stand_sichern("user://x1.dat", "user://x2.dat"); var w2 := Welt.new(); add_child(w2); w2.laden("res://assets/welt/insel.bin"); w2.stand_laden("user://x1.dat"); w2.weite_laden("user://x2.dat"); w2.sofort(ort); var g0 := g.w; g.w = w2; soll("Haus nach dem Laden da: %d" % g.menge(ort, 5.5, wm), g.menge(ort, 5.5, wm) > 100); g.w = g0; w2.queue_free()
	# Link von unterwegs enthält nur die Heimatinsel
	var li := Teilen.packen(g.w, g.beschreibung()); soll("Link von unterwegs: %d Zeichen" % li.length(), li.length() > 40 and li.length() < 9000)
	print("Fehler: %d" % fehler); get_tree().quit()
