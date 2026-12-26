extends Node
## Gestellte Nachtszene mit echten Kanten und Mauern, zum Ansehen.  FEST="--fixed-fps 60" tests/lauf.sh szene 1280x720 [--touch]
var g: Spiel
func bild(t: String) -> void:
	RenderingServer.render_loop_enabled = true; for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/sz_%s.png" % t); RenderingServer.render_loop_enabled = false      # nur mit --fixed-fps
func warte(s: float) -> void: var z := g.t + s; while g.t < z: await get_tree().process_frame
func schau(p: Vector3) -> void: var d := (p - g.sp.auge()).normalized(); g.sp.dreh = atan2(-d.x, -d.z); g.sp.neig = asin(d.y); g.sp.rotation.y = g.sp.dreh; g.sp.cam.rotation.x = g.sp.neig
func _ready() -> void:
	RenderingServer.render_loop_enabled = false; get_window().size = Vector2i(1280, 720); for x in OS.get_cmdline_user_args(): if x.split("x").size() == 2 and x.split("x")[0].is_valid_int(): get_window().size = Vector2i(int(x.split("x")[0]), int(x.split("x")[1]))
	seed(3); g = load("res://scenes/main.tscn").instantiate(); add_child(g); for i in 40: await get_tree().process_frame
	var n := g.nacht_; g.los(); g.einst.musik = false; g.auftrag = 19; g.formen_frei = 9; n.kennt = true; n.stufe = 2; n._form(); n.richtung = 2.75; n.naechte = 3; n.satt = 11; n.murmeln = 6; var r := Vector3(cos(n.richtung), 0, sin(n.richtung)); var q := Vector3(-r.z, 0, r.x)
	for e: Dictionary in g.de.dinge: if (e.p - n.ort).dot(r) > -2 and e.p.distance_to(n.ort) < 17 and absf((e.p - n.ort).dot(q)) < 8: e.weg = 999.0; e.k = 0.0; g.de.setze(e)
	g.lager = {Welt.GUMMI: 1200, Welt.HONIG: 1300, Welt.LEUCHT: 900, Welt.BETON: 700}
	for i in 3:      # drei Mauerstücke aus verschiedenen Stoffen, mit dem echten Werkzeug geplant
		var A := n.ort + r * 5.6 + q * (-6.0 + i * 4.0); var B := A + q * 4.0; g.mat = [Welt.GUMMI, Welt.HONIG, Welt.LEUCHT][i]; A.y = g.w.boden(A.x, A.z); B.y = g.w.boden(B.x, B.z); var y := minf(A.y, B.y) - .5; g.jobs.append(g._job("wand", Vector3(A.x, y, A.z), Vector3(B.x, y, B.z), Former.DICK, 2.4))
	await warte(2.5); g.tageszeit = Nacht.TAG - .1; g.nacht = 1; await warte(.5); n._welle = 3
	for e: Array in [[0, 7.6, -.6], [1, 9.4, 3.2], [0, 8.0, 4.4], [2, 11.6, -.2], [0, 10.4, -3.8], [1, 7.4, -4.4]]: var p: Vector3 = n.ort + r * e[1] + q * e[2]; p.y = maxf(g.w.boden(p.x, p.z), Welt.WASSER - .3); var k := n.setze(e[0], p); k.tempo = .9
	var s := n.ort - r * 3.4 + q * 2.6; g.sp.position = Vector3(s.x, g.w.boden(s.x, s.z) + 1.4, s.z); g.mat = Welt.GUMMI; g.werkzeug("wand"); schau(n.ort + r * 9 + q * 1.0 + Vector3(0, .6, 0)); await warte(.3); g.sp.position.y += 1.6; schau(n.ort + r * 9 + q * .6); await bild("nacht1")
	await warte(2.6); g.sp.position = n.ort + r * 2.6 + q * 1.0 + Vector3(0, 2.2, 0); schau(n.ort + r * 9 - q * .4 + Vector3(0, .6, 0)); await warte(.05); await bild("nacht2"); await warte(5.0); g.sp.position = n.ort + r * 3.2 - q * 2.4 + Vector3(0, .6, 0)
	var b: Kante = null; for k in n.kanten: if b == null or k.position.distance_to(g.sp.position) < b.position.distance_to(g.sp.position): b = k
	if b: schau(b.mitte()); g.spruehen = true; await warte(.25); if is_instance_valid(b) and b.leben > 0: schau(b.mitte())
	await bild("nacht3"); g.spruehen = false; get_tree().quit()
