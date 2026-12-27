extends Node
## Spielt nur mit Fingern auf dem Schirm: laufen, umsehen, antippen, halten, schieben, zwei Finger, Kiste, fahren.
## tests/lauf.sh finger schnell 844x390 --touch   Bilder: FEST="--fixed-fps 60" tests/lauf.sh finger 844x390 --touch [--nur-bilder]
var g: Spiel
var f_ := 0
func soll(n: String, b: bool) -> void:
	print(("OK " if b else "FEHLER ") + n)
	f_ += 0 if b else 1
func bild(n: String) -> void:
	if DisplayServer.get_name() == "headless": return
	RenderingServer.render_loop_enabled = true      # braucht --fixed-fps
	for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/fi_%s.png" % n)
	RenderingServer.render_loop_enabled = false
func warte(s: float) -> void:
	var z := g.t + s
	while g.t < z: await get_tree().process_frame
func fertig() -> void:
	await warte(.4)
	while g.jobs.size() or not g.w.fertig(): await get_tree().process_frame
func schau(p: Vector3) -> void:
	var d := (p - g.sp.auge()).normalized()
	g.sp.dreh = atan2(-d.x, -d.z)
	g.sp.neig = asin(d.y)
	g.sp.rotation.y = g.sp.dreh
	g.sp.cam.rotation.x = g.sp.neig
func hin(p: Vector3) -> void:
	g.sp.position = Vector3(p.x, g.w.boden(p.x, p.z) + .1, p.z)
	g.sp.v = Vector3.ZERO
	await warte(.3)
func ab(i: int, p: Vector2) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = p
	e.pressed = true
	get_viewport().push_input(e, true)
func auf(i: int, p := Vector2.ZERO) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = p
	get_viewport().push_input(e, true)
func zieh(i: int, von: Vector2, bis: Vector2, dauer := .25) -> void:
	var n := maxi(2, int(dauer * 60))
	var alt := von
	for k in n:
		var p := von.lerp(bis, (k + 1.0) / n)
		var e := InputEventScreenDrag.new()
		e.index = i
		e.position = p
		e.relative = p - alt
		alt = p
		get_viewport().push_input(e, true)
		await get_tree().process_frame
func tipp(p: Vector2) -> void:
	ab(1, p)
	await warte(.08)
	auf(1, p)
	await warte(.3)
func knopf(n: String, dauer := .08) -> void:
	await warte(.1)
	if not g.hud._kn.has(n):
		soll("Knopf %s fehlt, da sind %s" % [n, g.hud._kn.keys()], false)
		return
	var p: Vector2 = (g.hud._kn[n] as Rect2).get_center()
	ab(1, p)
	await warte(dauer)
	auf(1, p)
	await warte(.12)
func gruppe(f: String) -> int:
	for i in Former.WAFFEN.size(): if f in Former.WAFFEN[i][2]: return i
	return -1
func werkzeug(f: String, weg := true) -> void:      # wie ein Spieler: Gruppe antippen, Form antippen
	if g.hud.pult.offen != gruppe(f): await knopf("fa%d" % gruppe(f))
	await knopf("kw" + f if f != "moebel" else "km0")
	g.hud.pult.offen = -1
	if g.fo.fest and weg: await knopf("sau")
func auf_schirm(p: Vector3) -> Vector2: return g.sp.cam.unproject_position(p)
func griff(n: String) -> Vector2:
	for e: Array in g.hd.griffe_da(): if e[0] == n: return e[1]
	return Vector2(-1, -1)
func boden(x: float, z: float) -> Vector3: return Vector3(x, g.w.boden(x, z), z)
func _ready() -> void:
	RenderingServer.render_loop_enabled = false
	var a := OS.get_cmdline_user_args()
	get_window().size = Vector2i(844, 390)
	for x in a: if x.split("x").size() == 2 and x.split("x")[0].is_valid_int(): get_window().size = Vector2i(int(x.split("x")[0]), int(x.split("x")[1]))
	g = load("res://scenes/main.tscn").instantiate()
	add_child(g)
	for i in 30: await get_tree().process_frame
	await bild("titel")
	g.los()
	var s := g.hud.size
	await warte(1.2)
	g.nacht_.visible = false      # steht sonst genau vor der Kamera
	s = g.hud.size
	print("Info Schirm %s, Spieler sieht %s Knöpfe" % [s, g.hud._kn.size()])
	soll("Beim Spielen ist die kurze Seite etwa 372 Punkte", absf(minf(s.x, s.y) - 372) < 40 or minf(s.x, s.y) > 600)
	var r := g.sp.cam.project_ray_normal(s / 2)
	soll("Der Strahl durch die Mitte ist der Blick", r.angle_to(g.sp.blick()) < .01)
	await bild("start")
	# Laufen und Umsehen zugleich
	var l0 := Vector2(78, s.y - 90)
	var r0 := Vector2(s.x * .62, s.y * .42)
	var p0 := g.sp.position
	var d0 := g.sp.dreh
	ab(0, l0)
	await zieh(0, l0, l0 + Vector2(0, -60), .15)
	await warte(.8)
	soll("Linker Daumen läuft (%.1f m)" % p0.distance_to(g.sp.position), p0.distance_to(g.sp.position) > 1.5)
	ab(1, r0)
	await zieh(1, r0, r0 + Vector2(-120, 0), .5)
	var langsam := absf(wrapf(g.sp.dreh - d0, -PI, PI))
	auf(1)
	d0 = g.sp.dreh
	ab(1, r0)
	await zieh(1, r0, r0 + Vector2(-120, 0), .08)
	await warte(.05)
	auf(1)
	var schnell := absf(wrapf(g.sp.dreh - d0, -PI, PI))
	auf(0)
	await warte(.1)
	soll("Rechts wischen schaut um: langsam %.0f Grad, schnell %.0f Grad" % [rad_to_deg(langsam), rad_to_deg(schnell)], langsam > .3 and schnell > langsam * 1.5)
	soll("Umsehen baut nichts und saugt nichts", g.fo.fest.is_empty() and g.jobs.is_empty() and not g.saugen)
	soll("Losgelassen steht er", g.stick == Vector2.ZERO)
	# Halten saugt genau unter dem Finger
	await hin(Vector3(0, 0, 4))
	schau(boden(-3.5, 4.5) + Vector3(0, .2, 0))
	await warte(.2)
	var z := boden(-3.0, 3.2)
	var p := auf_schirm(z)
	var y0 := g.w.boden(z.x, z.z)
	var roh := g.roh()
	ab(1, p)
	await warte(1.0)
	await bild("halten")
	soll("Finger liegen lassen saugt", g.saugen and g.roh() > roh)
	auf(1, p)
	await warte(.3)
	soll("Dort ist jetzt ein Loch (%.1f m tief)" % (y0 - g.w.boden(z.x, z.z)), y0 - g.w.boden(z.x, z.z) > .4)
	soll("Loslassen hört auf", not g.saugen and g.hd.zeig == null)
	soll("Auftrag eins geschafft: %d" % g.auftrag, g.auftrag >= 1 or g.roh() > 60)
	# Zurück: der Knopf neben Bauen
	await knopf("zurueck")
	await fertig()
	# Kiste
	g.formen_frei = 10
	g.auftrag = 19
	g.nacht_.kennt = true
	g.einst.friedlich = true
	for m in [Welt.BETON, Welt.GUMMI, Welt.KERAMIK, Welt.LEUCHT, Welt.SEIFE]: g.lager[m] = 4000
	g.nacht_.murmeln = 12
	for e: Dictionary in g.de.dinge:
		if absf(e.p.x + 5) < 13 and absf(e.p.z - 4) < 10:
			e.weg = 999.0
			e.k = 0.0
			g.de.setze(e)
	# Reihe unten: Gruppe antippen klappt auf, Form antippen stellt sie sofort hin
	await hin(Vector3(1.5, 0, 4))
	schau(Vector3(-6.5, 7.4, 4))
	for x in g.leute:      # eine Kuppel rastet sonst auf einem Bewohner ein
		x.heim = Vector2(20, -15)
		x.position = Vector3(20, 8, -15)
	await knopf("fa1")
	soll("Gruppe Haus klappt auf", g.hud.pult.offen == 1 and g.hud._kn.has("kwhaus") and g.stand == "spiel")
	await bild("auswahl1")
	await knopf("kwhaus")
	soll("Rundhaus antippen: es steht sofort da", g.fo.form() == "haus" and not g.fo.fest.is_empty())
	await warte(.8)
	await bild("live1")
	var wo: Vector3 = g.fo.fest.get("a", Vector3.ZERO)
	await knopf("kwzelt")
	soll("Zelt antippen: wechselt am selben Platz", g.fo.form() == "zelt" and g.fo.fest.get("a", Vector3.ONE * 99).distance_to(wo) < .5)
	await knopf("kwturm")
	await warte(.3)
	await bild("live2")
	await knopf("fa3")
	await knopf("kwbogenwand")
	soll("Andere Gruppe: Bogenwand am selben Platz", g.fo.form() == "bogenwand" and g.fo.fest.has("b") and ((g.fo.fest.a + g.fo.fest.b) * .5).distance_to(wo) < 1.5)
	await warte(.3)
	await bild("live3")
	var pa: Vector3 = g.fo.fest.a
	await knopf("kwzinnen")
	soll("Zinnenmauer übernimmt die Enden", g.fo.form() == "zinnen" and g.fo.fest.a.distance_to(pa) < .01)
	await knopf("stoffe")
	await bild("stoffe")
	await knopf("kt%d" % Welt.KERAMIK)
	soll("Stoff wechselt live, das Teil bleibt stehen", g.mat == Welt.KERAMIK and g.fo.form() == "zinnen" and not g.fo.fest.is_empty())
	await knopf("masse")
	await bild("masse")
	soll("Maße klappen auf", g.hud._kn.has("fe+h"))
	await knopf("masse")
	soll("Noch mal antippen klappt zu", g.hud.pult.offen == -1)
	await knopf("sau")
	# In einem Zug: Finger auf die Gruppe, hochschieben, loslassen
	await knopf("fa6")
	await bild("moebel")
	await knopf("fa6")
	var fw: Vector2 = (g.hud._kn.fa4 as Rect2).get_center()
	ab(1, fw)
	await warte(.1)
	var tr: Vector2 = (g.hud._kn.get("kwtreppe", Rect2()) as Rect2).get_center()
	await zieh(1, fw, tr, .2)
	auf(1, tr)
	await warte(.1)
	soll("Hochschieben und loslassen: Treppe steht da", g.fo.form() == "treppe" and not g.fo.fest.is_empty())
	await bild("treppe")
	await knopf("sau")
	var alle := []
	for i in Former.WAFFEN.size(): for f: String in Former.WAFFEN[i][2]:
		if f == "stempel": continue      # erscheint erst nach dem ersten Kopieren
		await werkzeug(f)
		if g.fo.form() != f: alle.append(f)
	soll("Alle Funktionen mit zweimal Tippen erreichbar %s" % [alle], alle.is_empty())
	g.mat = Welt.KERAMIK
	# Antippen stellt eine Kuppel hin
	await werkzeug("kuppel_tuer")
	await hin(Vector3(1.5, 0, 4))
	schau(Vector3(-6.5, 7.2, 4))
	await warte(.3)
	await bild("bereit")
	z = boden(-4.0, 2.6)
	await tipp(auf_schirm(z))
	soll("Antippen: die Kuppel steht dort zur Einstellung", not g.fo.fest.is_empty() and Vector2(g.fo.fest.a.x - z.x, g.fo.fest.a.z - z.z).length() < .6)
	if g.fo.fest.is_empty():
		get_tree().quit()
		return
	await bild("steht")
	# mit einem Finger schieben
	await warte(.6)
	var ziel := boden(-6.0, 5.0)
	var m := griff("m")
	ab(1, m)
	await zieh(1, m, auf_schirm(ziel + Vector3(0, .25, 0)), .4)
	await bild("schieben")
	auf(1)
	await warte(.1)
	soll("Schieben: Kuppel folgt dem Finger (Abstand %.2f m)" % Vector2(g.fo.fest.a.x - ziel.x, g.fo.fest.a.z - ziel.z).length(), Vector2(g.fo.fest.a.x - ziel.x, g.fo.fest.a.z - ziel.z).length() < .7)
	# mit zwei Fingern größer und drehen
	var gr: float = g.fo.fest.r
	var dr: float = g.fo.fest.d
	var mi := s * Vector2(.55, .45)
	ab(1, mi + Vector2(-50, 0))
	ab(2, mi + Vector2(50, 0))
	for k in 24:
		var w := k / 23.0
		var v := Vector2(50 + 30 * w, 0).rotated(w * .6)
		for i in 2:
			var e := InputEventScreenDrag.new()
			e.index = i + 1
			e.position = mi + v * (-1 if i == 0 else 1)
			get_viewport().push_input(e, true)
		await get_tree().process_frame
	await bild("zwei")
	auf(1)
	auf(2)
	await warte(.1)
	soll("Zwei Finger: größer (%.1f auf %.1f m)" % [gr, g.fo.fest.r], g.fo.fest.r > gr * 1.3)
	soll("Zwei Finger: gedreht (%.0f Grad)" % rad_to_deg(wrapf(g.fo.fest.d - dr, -PI, PI)), absf(wrapf(g.fo.fest.d - dr, -PI, PI)) > .4)
	# Griffe: breiter, höher, drehen mit einem Finger
	soll("Griffe für Breite, Höhe und Drehen: %s" % [g.hd.griffe_da().map(func(e: Array) -> String: return e[0])], griff("g").x > 0 and griff("h").x > 0 and griff("d").x > 0)
	var gg := griff("g")
	var r1: float = g.fo.fest.r
	ab(1, gg)
	await zieh(1, gg, gg + Vector2(-40, 0), .25)
	auf(1)
	await warte(.1)
	soll("Griff rechts: schmaler (%.1f auf %.1f)" % [r1, g.fo.fest.r], g.fo.fest.r < r1 - .3)
	gg = griff("h")
	r1 = g.fo.fest.h
	ab(1, gg)
	await zieh(1, gg, gg + Vector2(0, 24), .25)
	auf(1)
	await warte(.1)
	soll("Griff oben: niedriger (%.1f auf %.1f)" % [r1, g.fo.fest.h], g.fo.fest.h < r1 - .05)
	gg = griff("d")
	r1 = g.fo.fest.d
	await tipp(gg)
	soll("Griff links antippen: dreht um 45 Grad (%.0f)" % rad_to_deg(wrapf(g.fo.fest.d - r1, -PI, PI)), absf(absf(wrapf(g.fo.fest.d - r1, -PI, PI)) - PI / 4) < .02)
	await knopf("masse")
	var h0: float = g.fo.fest.h
	await knopf("fe+h")
	soll("Plus bei Höhe wirkt", g.fo.fest.h > h0)
	h0 = g.fo.fest.h
	await knopf("fe-h", .9)
	soll("Gedrückt halten wiederholt (%.1f auf %.1f)" % [h0, g.fo.fest.h], g.fo.fest.h < h0 - .25)
	await knopf("masse")
	g.fo.stell("h", 4)
	# danebenschauen verschiebt nicht
	var alt: Vector3 = g.fo.fest.a
	ab(1, Vector2(s.x * .84, s.y * .2))
	await zieh(1, Vector2(s.x * .84, s.y * .2), Vector2(s.x * .8, s.y * .2), .2)
	auf(1)
	soll("Neben dem Stück wischen schaut nur um", g.fo.fest.a == alt)
	schau(alt + Vector3(0, .6, 0))
	await warte(.1)
	var preis: int = g.fo.plan.get("k", 0)
	var da: int = g.lager[g.mat]
	await knopf("spr")
	await fertig()
	soll("Fertig baut es für genau %d" % preis, g.fo.fest.is_empty() and da - g.lager[g.mat] == preis and g.w.strahl(alt + Vector3(0, 9, 0), Vector3.DOWN, 7.0) != null)
	await bild("gebaut")
	# Wand: Enden ziehen
	await werkzeug("wand")
	await hin(Vector3(0, 0, 9))
	schau(Vector3(-6, 6.6, 10.5))
	await warte(.3)
	await tipp(auf_schirm(boden(-5.5, 10)))
	soll("Wand steht mit vier Griffen", g.fo.fest.has("b") and g.hd.griffe_da().size() == 4)
	await bild("wand")
	var ga := griff("b")
	var fa: Vector3 = g.fo.fest.a
	ab(1, ga)
	await zieh(1, ga, ga + Vector2(70, 24) * (1 if ga.x > griff("a").x else -1), .3)
	auf(1)
	await warte(.1)
	await bild("wand2")
	soll("Ein Ende ziehen lässt das andere stehen", g.fo.fest.a.distance_to(fa) < .01 and g.fo.fest.a.distance_to(g.fo.fest.b) > 3.3)
	await knopf("sau")
	soll("Weg verwirft", g.fo.fest.is_empty() and g.jobs.is_empty())
	# Tür in die Kuppelwand
	await werkzeug("fenster")
	await hin(Vector3(0, 0, 5))
	schau(alt + Vector3(0, 1.6, 0))
	await warte(.3)
	await tipp(s / 2)
	soll("Fenster sitzt an der Wand", g.fo.fest.has("n"))
	await bild("fenster")
	if g.fo.fest: await knopf("spr")
	await fertig()
	# Kneten mit liegendem Finger, Aufnehmen und Versetzen
	await werkzeug("heben")
	z = boden(-3.4, 8.5)
	schau(z)
	await warte(.2)
	y0 = z.y
	ab(1, auf_schirm(z) + Vector2(20, 0))
	await warte(1.2)
	auf(1)
	await warte(.3)
	soll("Kneter: Finger liegen lassen hebt den Boden (%.1f m)" % (g.w.boden(z.x, z.z) - y0), g.w.boden(z.x, z.z) - y0 > .2)
	await werkzeug("versetzen")
	await hin(Vector3(0, 0, 4))
	schau(alt + Vector3(0, 1.2, 0))
	await warte(.4)
	await tipp(s / 2)
	await warte(1.2)
	soll("Antippen nimmt das Bauwerk auf: " + g.hud._sag, not g.fo.last.is_empty())
	soll("Aufgenommen steht es gleich zum Schieben da", not g.fo.fest.is_empty())
	schau(Vector3(-4, 6.4, -3))
	await warte(.2)
	await tipp(s / 2)
	soll("Neuer Platz steht zur Einstellung", not g.fo.fest.is_empty())
	await bild("versetzen")
	await knopf("spr")
	await fertig()
	soll("Abgesetzt", g.fo.last.is_empty())
	await werkzeug("kopieren")
	schau(g.fo._halt_.get("a", alt) + Vector3(0, 1.0, 0))
	await warte(.4)
	await tipp(s / 2)
	await warte(1.4)
	soll("Kopieren: die Kopie steht gleich zum Hinstellen da (%s)" % g.hud._sag, g.fo.form() == "stempel" and not g.fo.fest.is_empty())
	await warte(1.0)
	soll("Der Blick schwenkt zur Kopie", g.fo.fest.is_empty() or g.sp.blick().dot((g.fo.fest.a - g.sp.auge()).normalized()) > .6)
	await bild("kopie")
	if g.fo.fest: await knopf("sau")
	# Bauen-Knopf halten und ziehen
	await werkzeug("ring")
	await hin(Vector3(-2, 0, -4))
	schau(Vector3(-8, 6, -4))
	await warte(.3)
	var b: Vector2 = (g.hud._kn.spr as Rect2).get_center()
	d0 = g.sp.dreh
	ab(1, b)
	await zieh(1, b, b + Vector2(-110, -10), .3)
	await warte(.4)
	soll("Knopf halten und wegziehen dreht weiter (%.0f Grad)" % rad_to_deg(absf(wrapf(g.sp.dreh - d0, -PI, PI))), absf(wrapf(g.sp.dreh - d0, -PI, PI)) > .5)
	auf(1, b)
	await warte(.1)
	soll("Knopf loslassen: Ring steht zur Einstellung", not g.fo.fest.is_empty())
	await knopf("sau")
	# Kanten: Zielhilfe und Finger drauf
	g.einst.friedlich = false
	await werkzeug("strang")
	await hin(Vector3(0, 0, 4))
	schau(Vector3(-6, 7.4, 8))
	var k1 := g.nacht_.setze(0, boden(-5, 7))
	await warte(.3)
	var le := k1.leben
	ab(1, auf_schirm(k1.mitte()) + Vector2(30, -20))
	await warte(.8)
	await bild("kante")
	soll("Finger neben die Kante gelegt trifft trotzdem", not is_instance_valid(k1) or k1.leben < le)
	auf(1)
	if is_instance_valid(k1): g.nacht_.kanten.erase(k1); k1.queue_free()
	# Fahren
	g.auftrag = 19
	g.nacht_.visible = true
	await hin(g.de.mischer.position + Vector3(2.8, 0, 2.2))
	schau(g.de.mischer.position + Vector3(0, 1.5, 0))
	await warte(.3)
	await bild("mischer")
	await knopf("steig")
	await warte(.3)
	soll("Eingestiegen, Pedale da", g.sp.faehrt != null and g.hud._kn.has("gas"))
	b = (g.hud._kn.get("gas", Rect2()) as Rect2).get_center()
	var q0: Vector3 = g.de.mischer.position
	var gi: float = g.de.mischer.gier
	ab(2, b)
	ab(0, l0)
	await zieh(0, l0, l0 + Vector2(40, 0), .1)
	await warte(1.6)
	await bild("fahren")
	auf(2)
	auf(0)
	soll("Gas und Lenken (%.1f m, %.0f Grad)" % [q0.distance_to(g.de.mischer.position), rad_to_deg(absf(wrapf(g.de.mischer.gier - gi, -PI, PI)))], q0.distance_to(g.de.mischer.position) > 1.5 and absf(wrapf(g.de.mischer.gier - gi, -PI, PI)) > .2)
	await knopf("steig")
	# Über eine Stufe hüpfen, ohne etwas zu drücken
	await hin(Vector3(0, 0, 4))
	var st := boden(-3, 4)
	var A := (st + Vector3(0, -1.0, -3) - Welt.O) / Welt.V
	var B := (st + Vector3(0, -1.0, 3) - Welt.O) / Welt.V
	g.w.auftrag("wand", A, B, 1.3, 5.4, Welt.BETON, int(A.y) - 5, int(A.y) + 14)
	await fertig()
	var oben := g.w.boden(-3, 4)
	schau(Vector3(-3, g.sp.auge().y, 4))
	ab(0, l0)
	await zieh(0, l0, l0 + Vector2(0, -60), .1)
	var ho := 0.0
	for i in 60:
		await warte(.03)
		ho = maxf(ho, g.sp.position.y)
	auf(0)
	soll("Mauer von %.1f m von selbst übersprungen" % (oben - st.y), ho > oben - .1 and g.sp.position.x < -3.5)
	# Geschichte nur mit Tippen: Dach für Rita, dann eine Tür
	g.w.laden("res://assets/welt/insel.bin")
	g.w.alles()
	await fertig()
	g.auftrag = 3
	g.werkzeug("kuppel")
	var ri := g.au.rita
	ri.heim = Vector2(4.6, 4.0)
	ri.position = boden(4.6, 4.0)
	ri.wunsch = {}
	g.lager[Welt.BETON] = 4000
	g.mat = Welt.BETON
	await hin(Vector3(-1.0, 0, 5.0))
	schau(ri.position + Vector3(0, .4, 0))
	await warte(.3)
	await tipp(auf_schirm(ri.position + Vector3(0, 1.0, 0)))
	soll("Auf Rita getippt: die Kuppel sitzt über ihr", not g.fo.fest.is_empty() and Vector2(g.fo.fest.a.x - ri.position.x, g.fo.fest.a.z - ri.position.z).length() < .4)
	await bild("rita")
	if g.fo.fest: await knopf("spr")
	await fertig()
	await warte(1.0)
	soll("Rita hat ein Dach, Auftrag %d" % g.auftrag, g.auftrag == 4)
	await warte(.6)
	schau(ri.position + Vector3(0, .5, 0))
	await warte(.3)
	await tipp(s / 2)
	soll("Tür sitzt an der Kuppel", g.fo.form() == "tuer" and g.fo.fest.has("n"))
	await bild("ritatuer")
	if g.fo.fest: await knopf("spr")
	await fertig()
	await warte(1.0)
	soll("Rita kommt raus, Auftrag %d" % g.auftrag, g.auftrag != 4)
	# Optionen und Einführung
	await knopf("buch")
	g.hud.buch_tab = 2
	await warte(.1)
	await bild("optionen")
	await knopf("e_lern")
	soll("Einführung offen", g.stand == "lern")
	await warte(.6)
	await bild("lern")
	await knopf("los")
	soll("Weiter geht es", g.stand == "spiel")
	print("Info %d Fehler" % f_)
	get_tree().quit()
