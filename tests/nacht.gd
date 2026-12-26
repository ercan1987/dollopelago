extends Node
## Rund gegen Eckig: erste Kante, Füttern, Nacht ohne und mit Mauer, Stoffe, Treffer, Niederlage, Speichern.  tests/lauf.sh nacht schnell   Bilder: FEST="--fixed-fps 60" tests/lauf.sh nacht --bilder 1280x720
var g: Spiel
var n: Nacht
var fehler := 0
var bilder := false
func soll(t: String, ok: bool) -> void: print(("OK " if ok else "FEHLER ") + t); fehler += 0 if ok else 1
func warte(s: float) -> void: var z := g.t + s; while g.t < z: await get_tree().process_frame
func bis(f: Callable, s: float) -> bool:
	var z := g.t + s
	while g.t < z:
		if f.call(): return true
		await get_tree().process_frame
	return f.call()
func bild(t: String) -> void:
	if not bilder: return
	RenderingServer.render_loop_enabled = true; for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/na_%s.png" % t); RenderingServer.render_loop_enabled = false      # nur mit --fixed-fps
func schau(p: Vector3) -> void: var d := (p - g.sp.auge()).normalized(); g.sp.dreh = atan2(-d.x, -d.z); g.sp.neig = asin(d.y); g.sp.rotation.y = g.sp.dreh; g.sp.cam.rotation.x = g.sp.neig
func hin(p: Vector3) -> void: g.sp.position = Vector3(p.x, g.w.boden(p.x, p.z) + .1, p.z); g.sp.v = Vector3.ZERO; await warte(.3)
func neben(a: float, d: float) -> Vector3: return n.ort + Vector3(cos(a), 0, sin(a)) * d
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); bilder = "--bilder" in a; get_window().size = Vector2i(1280, 720); for x in a: if x.split("x").size() == 2 and x.split("x")[0].is_valid_int(): get_window().size = Vector2i(int(x.split("x")[0]), int(x.split("x")[1]))
	if bilder: RenderingServer.render_loop_enabled = false
	seed(4); g = load("res://scenes/main.tscn").instantiate(); add_child(g); for i in 40: await get_tree().process_frame
	n = g.nacht_; g.los(); g.einst.musik = false; soll("Urklecks steht bei %s" % n.ort, n.visible and n.ort.y > 5.3); await warte(.3)
	# Erste Kante
	g.auftrag = 1; g.gebaut = 60; await warte(.8); soll("Erste Kante ist da", g.auftrag == 23 and n.kanten.size() == 1); await warte(1.5); var k := n.kanten[0]; schau(k.mitte()); await warte(.2); await bild("erste"); soll("Text: %s" % g.texte().t, g.texte().wer == "Rita")
	var st := g.t; g.saugen = true
	while n.kanten.size() and g.t - st < 8: schau(k.mitte()) if is_instance_valid(k) and k.leben > 0 else null; await get_tree().process_frame
	g.saugen = false; soll("Kante rund gesaugt in %.1f s" % (g.t - st), n.kanten.is_empty()); await warte(3); soll("Murmel eingesammelt (%d), Auftrag 24" % n.murmeln, n.murmeln >= 1 and g.auftrag == 24)
	await hin(neben(1, 3.4)); await warte(2.5); soll("Urklecks satt %d" % n.satt, n.satt >= 1 and g.auftrag == 9)
	# Nacht ohne Verteidigung
	g.auftrag = 25; g.tageszeit = Nacht.TAG - 20; await hin(neben(n.richtung + PI, 6)); schau(n.tor() + Vector3(0, 1, 0)); await warte(.5); await bild("warnung"); soll("Warnung läuft (%.0f s)" % n.bis(), n.warnt()); await warte(21); soll("Nacht 1 beginnt: %d Kanten insgesamt" % n.uebrig(), n.laeuft and n.uebrig() == 4)
	var ort0 := g.sp.position; st = g.t; await bis(func() -> bool: return n.leben < 100, 60); soll("Kanten erreichen den Urklecks nach %.0f s, Leben %.0f" % [g.t - st, n.leben], n.leben < 100); await bild("angriff")
	st = g.t
	while n.laeuft and g.t - st < 80:
		var b: Kante = null; for x in n.kanten: if b == null or x.position.distance_to(n.ort) < b.position.distance_to(n.ort): b = x
		if b and b.position.distance_to(g.sp.position) > 7: var d := b.position - n.ort; d.y = 0; await hin(n.ort + d.normalized() * maxf(3.0, d.length() - 4))
		if b and is_instance_valid(b) and b.leben > 0: schau(b.mitte())
		g.saugen = n.kanten.size() > 0; await get_tree().process_frame
	g.saugen = false; soll("Nacht 1 überstanden (%d), Murmeln %d" % [n.naechte, n.murmeln + n._kug.size()], n.naechte == 1 and not n.eckig); await warte(4); soll("Auftrag 26", g.auftrag == 26); await hin(neben(2, 3.4)); await warte(4); soll("Stufe %d, Tank %d, Auftrag %d" % [n.stufe, g.tank(), g.auftrag], n.stufe == 2 and g.tank() == 1500 and g.auftrag == 6); schau(n.ort + Vector3(0, 1.5, 0)); await bild("stufe2")
	# Stoffe: was macht eine Wand mit einer Kante?
	g.auftrag = 19; g.tageszeit = 0; n.stufe = 1; n._form(); var w := g.w; var mp := Vector3(-9, 0, 4)
	for e: Array in [["Beton", Welt.BETON], ["Keramik", Welt.KERAMIK], ["Gummi", Welt.GUMMI], ["Honig", Welt.HONIG], ["Lehm", Welt.LEHM]]:
		var ri := (n.ort - mp).normalized(); ri.y = 0; var q := Vector3(ri.z, 0, -ri.x); var mi := n.ort - ri * 3.6; var A := mi - q * 2.6; var B := mi + q * 2.6; var y := w.boden(mi.x, mi.z) - .5; A.y = y; B.y = y; w.rueck_neu(g.lager)
		w.auftrag("wand", (A - Welt.O) / Welt.V, (B - Welt.O) / Welt.V, Former.DICK / Welt.V, 3.0 / Welt.V, e[1], 1, 60); w.rechne(100000000); await hin(neben(2.5, 7)); var kk := n.setze(1, Vector3(mp.x, w.boden(mp.x, mp.z), mp.z)); kk.tempo = 1.0; st = g.t; var durch := false
		while g.t - st < 26 and is_instance_valid(kk) and kk.leben > 0: await get_tree().process_frame; if is_instance_valid(kk) and kk.tut == Kante.FRISST: durch = true; break
		print("Info Wand aus %-8s: %s nach %.1f s, Leben %.1f" % [e[0], "durch" if durch else "hält", g.t - st, kk.leben if is_instance_valid(kk) else 0.0]); if e[0] == "Beton": schau(mi + Vector3(0, .8, 0)); await bild("biss")
		if is_instance_valid(kk) and kk in n.kanten: n.weg(kk)
		w.rueck_neu(g.lager); w.saug(mi, 3.2); w.rechne(100000000); n.leben = 100
		for i in 40: var o := A.lerp(B, i / 39.0); w.saug(o + Vector3(0, 2.2, 0), 1.5)
		w.rechne(100000000)
	# Besprühen und Treffer
	for m: int in [Welt.BETON, Welt.GUMMI, Welt.HONIG, Welt.WOLKE, Welt.SEIFE]:
		await hin(neben(0, 8)); var kk := n.setze(1, neben(0, 4.5) + Vector3(0, .3, 0)); g.mat = m; g.lager[m] = 900; st = g.t; kk.tut = Kante.FLIEGT; g.spruehen = true
		while g.t - st < 20 and is_instance_valid(kk) and kk.leben > 0: schau(kk.mitte()); await get_tree().process_frame
		g.spruehen = false; soll("Besprüht mit %s: rund nach %.1f s, Verbrauch %d" % [Welt.NAME[m], g.t - st, 900 - g.lager[m]], not is_instance_valid(kk) or kk.leben <= 0 or m == Welt.GUMMI and kk.leben < 4); if is_instance_valid(kk) and kk in n.kanten: n.weg(kk)
		await warte(.3)
	soll("Beim Zielen auf Kanten wird nichts gebaut", g.jobs.is_empty()); g.lager = {Welt.BETON: 800}; g.mat = Welt.BETON; n.murmeln = 5
	for i in 3: n.schonzeit = 0; var kk := n.setze(0, g.sp.position + Vector3(.5, 0, 0)); await warte(.2); if kk in n.kanten: n.weg(kk)
	await warte(.3); soll("Nach drei Treffern beim Urklecks, Tank %d" % g.lager[Welt.BETON], n.nah(g.sp.position, 4) and g.lager[Welt.BETON] == 600)
	# Große Nacht mit Ringmauer
	n.ecken = 0; n.naechte = 4; n.stufe = 2; n._form(); n.leben = 100; n.kanten.clear(); for m in [Welt.BETON, Welt.HONIG, Welt.GUMMI]: g.lager[m] = 1500
	await hin(neben(n.richtung + 2.6, 2.6)); g.formen_frei = 9; g.form = 2; g.fo.wahl.wand = 1; g.fo.groesse.ring = 6.0; g.mat = Welt.HONIG; schau(n.ort + Vector3(-.5, .1, -.5)); g.sp.neig = -1.2; g.jobs.append(g._job("ring", n.ort - Vector3(0, 1.2, 0), n.ort + Vector3(6, -1.2, 0), Former.DICK, 3.6)); await warte(2.0); g.tageszeit = Nacht.TAG - .5; await warte(1.0); st = g.t; var tx := 0.0; await hin(neben(n.richtung + 2.9, 4.4)); g.sp.position.y += 0; var L: Array[float] = []; var letzt := Time.get_ticks_usec(); var mal := 0
	while n.laeuft and g.t - st < 130:
		var b: Kante = null; for x in n.kanten: if b == null or x.position.distance_to(n.ort) < b.position.distance_to(n.ort): b = x
		if b and b.leben > 0: schau(b.mitte())
		g.saugen = b != null; await get_tree().process_frame; var j := Time.get_ticks_usec(); L.append((j - letzt) / 1000.0); letzt = j
		if absf(g.t - st - 14 - mal * 12) < .02 and mal < 5:
			mal += 1; if bilder: g.saugen = false; var alt := g.sp.position; g.sp.position = neben(n.richtung + PI, 5.0) + Vector3(0, 6.0, 0); schau(neben(n.richtung, 6)); g.stand = "bild"; await bild("nacht%d" % mal); g.stand = "spiel"; g.sp.position = alt; letzt = Time.get_ticks_usec()
	g.saugen = false; L.sort(); print("Info Nacht 5: %s, Leben %.0f, %.0f s, Bild im Mittel %.2f ms, 99%% %.2f, längstes %.1f" % ["gewonnen" if n.naechte == 5 else "verloren", n.leben, g.t - st, Array(L).reduce(func(x: float, y: float) -> float: return x + y, 0.0) / L.size(), L[int(L.size() * .99)], L[-1]]); soll("Nacht 5 zu Ende", not n.laeuft); await warte(1.0)
	# Niederlage
	n.stufe = 1; n._form(); n.satt = 6; n.murmeln = 0; n._kug.clear(); g.sp.position = neben(1.5, 9) + Vector3(0, 3, 0); g.tageszeit = Nacht.TAG - .2; await warte(3); n.leben = 1; for x in n.kanten: x.position = neben(0, 1.6) + Vector3(0, .5, 0); x.tut = Kante.DENKT
	await bis(func() -> bool: return n.eckig, 12); soll("Urklecks wird eckig", n.eckig and n.satt == 3); await hin(neben(1.5, 5)); schau(n.ort + Vector3(0, 1, 0)); await warte(.6); await bild("eckig"); await bis(func() -> bool: return not n.laeuft, 25); soll("Am Morgen wieder rund, Nächte %d" % n.naechte, not n.eckig and n.leben == 100)
	# Speichern
	var d := n.sichern(); var n2 := Nacht.new(); n2.laden(d); soll("Gespeichert: %s" % d, n2.stufe == n.stufe and n2.ort == n.ort and n2.naechte == n.naechte); n2.free()
	n.stufe = 4; n._form(); await hin(neben(1.2, 7.5)); schau(n.ort + Vector3(0, 2, 0)); g.tageszeit = 0; await warte(5); await bild("stufe4")
	print("Fehler: %d" % fehler); get_tree().quit()
