extends Node
## Bilder jeder Form wie ein Spieler sie baut: Vorschau, Ziehen, Ergebnis.  FEST="--fixed-fps 60" tests/lauf.sh formen 1280x720 [--touch] [--nur=wand/ring]
var g: Spiel
func bild(n: String) -> void:
	RenderingServer.render_loop_enabled = true; for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/fo_%s.png" % n); RenderingServer.render_loop_enabled = false      # nur mit --fixed-fps
func netz_weg() -> void: g.saugen = false; g.fo.aus(); g.stand = "bild"
func warte(s: float) -> void: var z := g.t + s; while g.t < z: await get_tree().process_frame
func schau(p: Vector3) -> void: var d := (p - g.sp.auge()).normalized(); g.sp.dreh = atan2(-d.x, -d.z); g.sp.neig = asin(d.y); g.sp.rotation.y = g.sp.dreh; g.sp.cam.rotation.x = g.sp.neig
const L := [["strang/mittel", Welt.GUMMI], ["strang/duenn", Welt.TURBO], ["strang/dick", Welt.HONIG], ["wand/gerade", Welt.BETON], ["wand/ring", Welt.LEUCHT], ["kuppel/zu", Welt.KERAMIK], ["kuppel/tuer", Welt.KERAMIK], ["bruecke/bogen", Welt.BETON], ["bruecke/rampe", Welt.GUMMI], ["bruecke/platte", Welt.MOOS], ["turm/", Welt.BETON], ["roehre/", Welt.GUMMI], ["oeffnung/tuer", Welt.BETON], ["oeffnung/fenster", Welt.BETON], ["moebel/", Welt.GUMMI]]
func _ready() -> void:
	var nur := ""; for x: String in OS.get_cmdline_user_args(): if x.begins_with("--nur="): nur = x.substr(6)
	RenderingServer.render_loop_enabled = false; get_window().size = Vector2i(1280, 720); g = load("res://scenes/main.tscn").instantiate(); add_child(g); for i in 60: await get_tree().process_frame
	g.los(); g.formen_frei = 9; g.auftrag = 19; g.nacht_.kennt = true; g.einst.friedlich = true; g.hud.neu_t = 9; for e: Dictionary in g.de.dinge: if absf(e.p.x + 5) < 13 and absf(e.p.z - 4) < 10: e.weg = 999.0; e.k = 0.0; g.de.setze(e)
	g.nacht_.visible = "--klecks" in OS.get_cmdline_user_args()
	for e: Array in L:
		var f: String = e[0].get_slice("/", 0); var v: String = e[0].get_slice("/", 1); if nur != "" and not (e[0] as String).begins_with(nur): continue
		g.lager = {e[1]: 9000}; g.mat = e[1]; g.form = Spiel.FORMEN.find_custom(func(x: Array) -> bool: return x[0] == f); g.fo.aus(); if v: g.fo.wahl[f] = Former.ARTEN[f].find_custom(func(x: Array) -> bool: return x[0] == v)
		g.sp.position = Vector3(0, g.w.boden(0, 4) + .1, 4); g.sp.v = Vector3.ZERO; await warte(.4); var a := Vector3(-6, 6.7, 1); var b := Vector3(-6.5, 6.7, 7)
		if f in ["roehre"] or f == "bruecke" and v != "platte": b = Vector3(-12, 7, 5)
		if f in ["kuppel", "turm"] or v in ["platte", "ring"]: a = Vector3(-6.5, 6.7, 4); b = a + Vector3(0, 0, 3.4)
		if f == "turm": b = a + Vector3(0, 7, 0)
		if f == "oeffnung": g.jobs.append(g._job("kuppel", Vector3(-6.5, g.w.boden(-6.5, 4), 4), Vector3.ZERO, .37, 2.8)); await warte(1.5); a = Vector3(-4.1, 7.6, 4.2); b = a; if v == "fenster": a = Vector3(-4.6, 7.9, 5.8); b = a
		schau(a); await warte(.2); await bild(e[0].replace("/", "_") + "_0"); var da: int = g.lager[g.mat]; g.spruehen = true; await warte(.05)
		for i in 40: var k := i / 39.0; schau(a.lerp(b, k) + Vector3(0, sin(i * 1.1) * .10, cos(i * .8) * .08)); await warte(.035)
		var ko: int = g.fo.plan.get("k", 0); await bild(e[0].replace("/", "_") + "_1"); g.spruehen = false; await warte(2.0); print("Info %-18s %s   Kosten geschätzt %d, echt %d" % [e[0], g.fo.text, ko, da - g.lager[g.mat]])
		var m := (a + b) * .5; g.sp.position = Vector3(1.5, g.w.boden(1.5, 8) + .1, 8); await warte(.3); schau(m + Vector3(0, .8, 0)); g.fo.aus(); await warte(.1); g.spruehen = false; netz_weg(); await bild(e[0].replace("/", "_") + "_2")
		if f != "oeffnung": g.zurueck()
		g.stand = "spiel"; await warte(1.0)
	get_tree().quit()
