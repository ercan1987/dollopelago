extends Node
## Prüft auf vielen Bildschirmgrößen, ob sich Knöpfe überdecken. tests/lauf.sh knoepfe [--touch] 390x700 360x640 ...
var g: Spiel
func warte(n: int) -> void: for i in n: await get_tree().process_frame
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); g = load("res://scenes/main.tscn").instantiate(); add_child(g); await warte(8); g.los(); await warte(20); var fehler := 0; if DisplayServer.get_name() != "headless": RenderingServer.render_loop_enabled = false
	g.formen_frei = 9; g.auftrag = 13; g.tageszeit = 200; g.nacht_.kennt = true; g.nacht_.satt = 3; g.w.rueck.append({"t": {}, "lager": {}}); for m in 14: g.lager[m] = 200
	for x in a:
		var t := x.split("x"); if t.size() != 2 or not t[0].is_valid_int(): continue
		get_window().size = Vector2i(int(t[0]), int(t[1]))
		for fall in ["spruehen", "wand", "nacht", "moebel", "mischer", "vorlage", "leiste", "fein", "fein2", "gross", "links", "buch", "karte", "optionen", "kiste", "auswahl", "auswahl2", "stoffe", "masse", "lern", "fahren"]:
			if fall in ["auswahl", "auswahl2", "masse", "lern"] and not g.hand() or fall == "kiste" and g.hand(): continue
			g.einst.gross = fall == "gross"; g.einst.links = fall == "links"; g.stand = "buch" if fall in ["buch", "karte", "optionen"] else "kiste" if fall == "kiste" else "lern" if fall == "lern" else "spiel"; g.hud.pult.auf_t = 0.0 if fall in ["wand", "nacht", "mischer"] else 99.0; g.sp.faehrt = g.de.mischer if fall == "fahren" else null; g.hud.buch_tab = 1 if fall == "buch" else 2 if fall == "optionen" else 0
			g.nacht_.laeuft = fall == "nacht"; g.nacht_.murmeln = 128; g.fo.aus(); g.werkzeug({"wand": "wand", "moebel": "moebel", "vorlage": "stempel", "leiste": "kuppel_tuer", "fein": "bogenwand", "fein2": "haus", "masse": "bogenwand"}.get(fall, "strang")); g.hud.funk_t = 0.0 if fall in ["leiste", "vorlage"] else 99.0; if fall.begins_with("fein") or fall == "masse": g.fo.fest = {"a": g.sp.position + Vector3(-5, 0, 0), "b": g.sp.position + Vector3(-5, 0, 4), "v": 0.0, "w": .6, "h": 2.2, "r": 2.8, "d": 0.0, "y": g.sp.position.y, "rast": false}
			g.hud.pult.offen = {"auswahl": 5, "auswahl2": 6, "stoffe": Pult.STOFFE, "masse": Pult.MASSE}.get(fall, -1); g.hud.stoff_t = 0.0 if fall == "stoffe" else 9.0
			g.sp.position = g.de.mischer.position + (Vector3(2.8, 0, 2.2) if fall == "mischer" else Vector3(9, 1, 4)); await warte(40)
			g.au.rita.position = g.sp.position + Basis(Vector3.UP, g.sp.dreh) * Vector3(-1.2, 0, -4); g.au.rita.sag("Früher war hier alles Beton und Papierkram.")
			g.hud.sage("Was für eine Aussicht! Da oben winkt ja jemand!"); await warte(12); var k: Dictionary = g.hud._kn; var l := k.keys().filter(func(n: String) -> bool: return not n in ["zu", "kasten"] or fall in ["buch", "karte", "optionen"]); var schlecht := []
			for i in l.size():
				for j in range(i + 1, l.size()):
					var p: Rect2 = k[l[i]]; var q: Rect2 = k[l[j]]; var s := p.intersection(q).get_area() / minf(p.get_area(), q.get_area())
					if s > .3: schlecht.append("%s/%s %.0f%%" % [l[i], l[j], s * 100])
				if not Rect2(Vector2.ZERO, g.hud.size).grow(4).encloses(k[l[i]].grow(-6)): schlecht.append("%s ragt raus" % l[i])
			if schlecht.size(): fehler += 1
			print(("FEHLER " if schlecht.size() else "OK "), x, " ", fall, " ", l.size(), " Knöpfe ", schlecht)
			if DisplayServer.get_name() != "headless":
				RenderingServer.render_loop_enabled = true; for i in 3: await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("/tmp/in_k_%s_%s.png" % [x, fall]); RenderingServer.render_loop_enabled = false      # nur mit --fixed-fps
	print("Fehler: ", fehler); get_tree().quit()
