extends Node
## Baut an vielen Stellen eine Kuppel mit Tür um einen Bewohner und prüft, ob sie als Haus gilt.  tests/lauf.sh haus schnell
var g: Spiel
func warte(s: float) -> void: var z := g.t + s; while g.t < z: await get_tree().process_frame
func schau(p: Vector3) -> void: var d := (p - g.sp.auge()).normalized(); g.sp.dreh = atan2(-d.x, -d.z); g.sp.neig = asin(d.y); g.sp.rotation.y = g.sp.dreh; g.sp.cam.rotation.x = g.sp.neig
func _ready() -> void:
	g = load("res://scenes/main.tscn").instantiate(); add_child(g); for i in 40: await get_tree().process_frame
	g.los(); g.auftrag = 19; g.formen_frei = 9; g.einst.friedlich = true; g.au.nachbarn(); await warte(1.0); var k: Kiesel = g.leute.filter(func(x: Kiesel) -> bool: return x.name_ == "Kiri")[0]; var r := RandomNumberGenerator.new(); r.seed = 5; var gut := 0; var n := 0
	for i in 60:
		var q := Vector2(r.randf_range(-15, 14), r.randf_range(-13, 13)); var y := g.w.boden(q.x, q.y); if y < 5.5 or g.w.normale(Vector3(q.x, y, q.y)).y < .8 or g.nacht_.nah(Vector3(q.x, y, q.y), 5) or Welt.GEB[g.w.stoff(Vector3(q.x, y - .1, q.y))]: continue
		var a := r.randf() * TAU; var s := Vector3(q.x + cos(a) * 5.4, 0, q.y + sin(a) * 5.4); s.y = g.w.boden(s.x, s.z) + .1; if s.y < 5.4: continue
		k.weg.clear(); k.tut = {}; k.hat_haus = false; k.position = Vector3(q.x, y, q.y); k.heim = q; g.sp.position = s; g.sp.v = Vector3.ZERO; g.lager = {Welt.GLAS: 900}; g.mat = Welt.GLAS; g.form = 1; g.fo.wahl.kuppel = 1; g.fo.groesse.kuppel = 2.6; await warte(.3); g.sp.position = s; schau(k.position + Vector3(0, .2, 0)); await warte(.1)
		var c: Vector3 = g.fo.plan.tf.origin if g.fo.plan.has("tf") else Vector3.ZERO; if c.distance_to(k.position) > .3: continue      # Sicht versperrt, der Spieler würde es sehen
		g.spruehen = true; await warte(.2); g.spruehen = false; await warte(1.6); var h := g.haus(k.position); n += 1; gut += 1 if h.gut else 0
		if not h.gut: print("Info nicht gut: Kiri %s, Mitte %s, Spieler %s, %s, Hang %.2f, Text %s" % [k.position.snappedf(.1), c.snappedf(.1), g.sp.position.snappedf(.1), h, g.w.normale(k.position).y, g.fo.text])
		g.zurueck(); await warte(.4)
	print("%s %d von %d Häusern gelten" % ["OK" if gut >= n * .93 else "FEHLER", gut, n]); get_tree().quit()
