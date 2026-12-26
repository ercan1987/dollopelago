extends Node
## Misst, was die endlose Welt an Rechenzeit kostet, Schritt für Schritt (auch im Browser: Hauptszene auf diesen Test stellen)
var W: Dictionary = {}
func m(n: String, f: Callable) -> void:
	var t := Time.get_ticks_usec(); f.call(); t = Time.get_ticks_usec() - t
	if not W.has(n): W[n] = []
	W[n].append(t / 1000.0)
func _ready() -> void:
	var g: Spiel = load("res://scenes/main.tscn").instantiate(); add_child(g); for i in 4: await get_tree().process_frame
	g.los(); await get_tree().process_frame; g.set_process(false); var w := g.w
	for I: Archipel.Insel in [w.arch.insel(Vector2i(1, 0)), w.arch.insel(Vector2i(-1, 1)), w.arch.insel(Vector2i(1, -1))]:
		var p := Vector3(I.m.x, 12, I.m.y); var e := w._soll(p); for i in 3: e = w._soll(p)
		for c: Vector2i in w._fehlt(e): var b := w.arch.hole(c); if not w.arch.hat(c): m("Brocken" if absf(-51.2 + c.x * 12.8 + 6.4 - I.m.x) < I.r * .7 and absf(-51.2 + c.y * 12.8 + 6.4 - I.m.y) < I.r * .7 else "Brocken am Rand", func() -> void: w.arch.arbeite(b, 1 << 60))
		m("Fenster wandert", func() -> void: w.wandere(e))
		while w._strom.size():
			var s: Array = w._strom[-1]
			if s[1].is_empty(): m("Säule setzen", func() -> void: w._setze(s[0])); w._strom.pop_back(); continue
			var i: int = s[1].pop_back(); m("Teilnetz", func() -> void: w._block[i] = w._teilnetz(i % Welt.B, i / (Welt.B * Welt.B), (i / Welt.B) % Welt.B); w._kennt[i] = 1)
		w.ecke = e; w._fern_neu = false
		while not I.bereit: m("Pflanzen verteilen", func() -> void: w.arch.dinge(I, 1 << 60))
		m("Insel aufstellen", func() -> void: g.wild._an(I)); g.sp.position = p
		for i in 12: g.de.gras._t = 0; m("Grasfleck", func() -> void: g.de.gras.schritt(.1, p))
		g.wild.fern.erase(I.g); g.wild._bau = {"g": I.g, "ph": 0, "i": 0}; m("Fernsicht je Insel", func() -> void: while g.wild._bau: g.wild._baue_fern(1 << 60))
	for i in 6:      # ein Schritt weiter, wie beim Laufen
		var e: Vector2i = Welt.ecke + ([Vector2i(1, 0), Vector2i(0, 1)][i % 2]) * (1 if i < 3 else -1); for c: Vector2i in w._fehlt(e): w.arch.arbeite(w.arch.hole(c), 1 << 60)
		m("Fenster %s weiter" % ("x" if i % 2 == 0 else "z"), func() -> void: w.wandere(e)); w.rechne(1 << 60)
	for n: String in W:
		var L: Array = W[n]; L.sort(); var su := 0.0; for x: float in L: su += x
		print("Info %-20s %4d mal  Mittel %6.2f  Mitte %6.2f  höchstens %6.2f ms" % [n, L.size(), su / L.size(), L[L.size() / 2], L[-1]])
	print("Fehler: 0"); get_tree().quit()
