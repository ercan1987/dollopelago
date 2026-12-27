class_name Spiel
extends Node3D
## Dollopelago. Aufsaugen, mischen, formen. Hier: Ablauf, Pistole, Formen, Aufträge, Licht, Eingabe
const ALLES_FREI := true           # zum Testen: alle Aufsätze der Pistole von Anfang an. false: der Reihe nach wie in der Geschichte
const ZUTAT := [["sand", "Sand"], ["lehm", "Lehm"], ["stein", "Stein"], ["pilz", "Leuchtpilz"], ["saft", "Blubberbeere"], ["glut", "Glutstein"], ["honig", "Honig"], ["watte", "Watte"]]
const REZEPT := {"sand+stein": Welt.BETON, "glut+sand": Welt.GLAS, "lehm+saft": Welt.GUMMI, "pilz+stein": Welt.LEUCHT, "glut+lehm": Welt.KERAMIK, "saft+sand": Welt.SEIFE, "lehm+pilz": Welt.MOOS, "honig+lehm": Welt.HONIG, "glut+honig": Welt.TURBO, "saft+watte": Welt.WOLKE, "pilz+watte": Welt.REGEN, "glut+saft": -1}
const KANN := {Welt.BETON: "Fest und glatt. Der Klassiker.", Welt.GLAS: "Durchsichtig. Gut für Fenster.", Welt.GUMMI: "Spring drauf. Je tiefer der Fall, desto höher!", Welt.LEUCHT: "Leuchtet im Dunkeln.", Welt.KERAMIK: "Glänzt wie frisch glasiert.", Welt.SEIFE: "Rutschig! Bau eine Rutsche.", Welt.MOOS: "Weich, grün und gemütlich.", Welt.HONIG: "Klebt! Damit kletterst du Wände hoch.", Welt.TURBO: "Macht Füße und Räder schnell.", Welt.WOLKE: "Macht dich federleicht.", Welt.REGEN: "Alle Farben auf einmal."}
const JE := 800                   # Menge je Mischung
const ROH := 80                   # Rohstoff je Mischung
static var frisch := false
static var test_link := ""
static var werk := false           # Werkstatt: frische Insel, Stoff ohne Ende, nichts wird gespeichert
var w := Welt.new()
var sp := Spieler.new()
var de := Deko.new()
var hud := Hud.new()
var tcam := Camera3D.new()
var sonne := DirectionalLight3D.new()
var himmel := MeshInstance3D.new()
var meer := MeshInstance3D.new()
var lampen: Array[OmniLight3D] = []
var fo := Former.new()             # Bauwerkzeug mit Vorschau
var nacht_ := Nacht.new()          # Kanten, Urklecks, Murmeln
var info := {}
var stand := "titel"              # titel, spiel, misch
var t := 0.0
var lager := {}                   # Material -> Menge
var taschen := {"pilz": 0, "saft": 0, "glut": 0, "honig": 0, "watte": 0}
var mat := Welt.LEHM
var form := 0                     # Gruppe der Werkzeuge, die Funktion darin steht in fo.wahl
var formen_frei := 1
var entdeckt := {}
var wahl: Array[String] = []
var misch_t := -1.0
var ergebnis := 0                 # 0 nichts, -1 Knall, -2 Matsch, sonst Material
var ergebnis_t := 0.0
var spruehen := false
var saugen := false
var jobs: Array = []
var gebaut := 0
var ziel: Variant = null
var _biss := 0.0
var _teil := {"p": PackedVector3Array(), "v": PackedVector3Array(), "t": PackedFloat32Array(), "s": PackedInt32Array()}
var _tm := MultiMeshInstance3D.new()
var leute: Array[Kiesel] = []
var au := Auftraege.new()
var auftrag: int:                 # Kurzform für den laufenden Auftrag
	get: return au.nr
	set(v): au.nr = v
var _pr := 0.0
var gegraben := 0.0
var moebel_i := 0
var vorlagen: Array = []          # kopierte Bauten
var vorlage_i := 1                # welche davon eingefügt wird
var eigene: Array[Fahrzeug] = []  # selbst gebaute Flitzer, höchstens drei
var rennen := Rennen.new()
var wetter := Wetter.new()
var wild := Wildnis.new()
var bogen_fest := false
var besuch := ""                  # Name, wenn das hier die Insel von jemand anderem ist
var link_fehler := ""
var einst := {"grafik": 0, "blick": 1, "musik": true, "links": false, "gross": false, "vibra": true, "friedlich": false}
var tageszeit := 0.0
var nacht := 0.0
var nacht_soll := 0.0
var morgen := 0.0
var licht_p: Array[Vector3] = []
var _tief_t: ImageTexture
var sich := 0.0
var stufe := 0
var _lupe := .016
var _lahm := 0.0
var hd := Hand.new()                # Fingersteuerung
var stick := Vector2.ZERO
var stick_o := Vector2.ZERO
var _nah := false
var konfetti := 0.0
var _nah_f: Fahrzeug = null
var _wisch := 0
var _vor := Vector3.ZERO             # Ort im letzten Bild, für die Richtung der Reise

# ---------- Aufträge ----------
var _txt := {}
var txt_t := 0.0
func texte() -> Dictionary:
	if t > txt_t or _txt.is_empty(): _txt = au.text(); txt_t = t + .3
	return _txt
func _meist() -> int:
	var b := Welt.LEHM
	for m in [Welt.SAND, Welt.STEIN]: if lager.get(m, 0) > lager.get(b, 0): b = m
	return b
func roh() -> int: return lager.get(Welt.SAND, 0) + lager.get(Welt.LEHM, 0) + lager.get(Welt.STEIN, 0)
## Ist hier ein Haus? Strahlen nach oben und in zwölf Richtungen
func haus(p: Vector3) -> Dictionary:
	if not Welt.drin(p, 7): return {"dach": false, "zu": 0, "gut": false}
	var a := p + Vector3(0, 1.0, 0); var dach := 0; var zu := 0
	for r: Vector3 in [Vector3(0, 1, 0), Vector3(.3, 1, .2), Vector3(-.3, 1, -.2)]: if w.strahl(a, r.normalized(), 9.0) != null: dach += 1
	for i in 48:      # ein Hang draußen vor der Tür zählt nicht als Wand
		var h: Variant = w.strahl(a - Vector3(0, .45 * (i % 2), 0), Vector3(sin(TAU * i / 48), .02, cos(TAU * i / 48)), 5.9)
		if h != null and (a.distance_to(h) < 3.2 or Welt.GEB[w.stoff(h)] or w.stoff(h) in [Welt.LEHM, Welt.SAND]): zu += 1
	return {"dach": dach >= 2, "zu": zu, "gut": dach >= 2 and zu >= 30 and zu < 48}
func menge(p: Vector3, r: float, m: int) -> int:
	if not Welt.drin(p, 1): return 0
	var ja := PackedByteArray(); ja.resize(256); ja[m] = 1
	if Welt.EIG[m]: for i in 256: if Welt.EIG[i] & Welt.EIG[m] == Welt.EIG[m]: ja[i] = 1      # Mischungen zählen mit, wenn sie alles können, was gefragt ist
	var c := (p - Welt.O) / Welt.V; var g := int(r / Welt.V); var o := 0; var s := w.S; var k := w.M
	for y in range(maxi(0, int(c.y) - 4), mini(Welt.NY, int(c.y) + g)):
		for z in range(maxi(0, int(c.z) - g), mini(Welt.N, int(c.z) + g)):
			var i := z * Welt.N + y * Welt.NN
			for x in range(maxi(0, int(c.x) - g), mini(Welt.N, int(c.x) + g)): if ja[k[i + x]] and s[i + x] < 128: o += 1
	return o
func feier(p: Vector3) -> void:
	brumm(60)
	konfetti = 2.0; Sfx.play("sieg", -4)
	for x in leute: if x.position.distance_to(p) < 14: x.jubel = 3
	for i in 40: funke(p + Vector3(randf_range(-1.5, 1.5), 2.5, randf_range(-1.5, 1.5)), Vector3(randf_range(-2.5, 2.5), randf_range(2, 6), randf_range(-2.5, 2.5)), [Welt.GUMMI, Welt.LEUCHT, Welt.KERAMIK, Welt.SEIFE][i % 4], 1.8)
# ---------- Aufbau ----------
func mensch(n: String, f: String, hut: String, g: float, p: Vector2) -> Kiesel: var x := Kiesel.new(f, hut, g, de.mat); x.name_ = n; x.position = Vector3(p.x, w.boden(p.x, p.y), p.y); x.heim = p; add_child(x); leute.append(x); return x
## Einmalig: Spielstand aus der Zeit übernehmen, als das Spiel noch „Rohbau Insel“ hieß. Das Original bleibt liegen
static func umzug(von := OS.get_user_data_dir().get_base_dir() + "/Rohbau Insel/") -> void:
	if FileAccess.file_exists("user://umzug"): return
	if not FileAccess.file_exists("user://insel2.dat"):
		for n in ["insel.dat", "insel.cfg", "insel2.dat", "insel2.cfg"]: if FileAccess.file_exists(von + n): DirAccess.copy_absolute(von + n, "user://" + n)
	var f := FileAccess.open("user://umzug", FileAccess.WRITE); if f: f.store_string("fertig")
func _ready() -> void:
	hd.g = self; umzug(); _browser(); add_child(w); add_child(sp); var probe := "--test" in OS.get_cmdline_user_args() and not "--sichern" in OS.get_cmdline_user_args(); var alt: bool = not frisch and not probe and not werk and (FileAccess.file_exists("user://insel2.dat") or FileAccess.file_exists("user://insel.dat"))
	w.laden("res://assets/welt/insel.bin"); for z in Welt.N: _tiefe(z)
	w.tief.clear(); add_child(de); de.bau(w); au.g = self; add_child(rennen); rennen.bau(self); add_child(wetter); wetter.bau(self); add_child(wild); wild.bau(self)
	au.rita = mensch("Rita", "ff8a5c", "helm", 1.0, Vector2(4.6, 4.0)); au.ole = mensch("Ole", "5f8fd0", "suedwester", 1.1, Vector2(20, -15.6)); au.asch = mensch("Frau Asch", "d85a6a", "brille", 1.05, Vector2(-27.5, -15.0)); au.bruno = mensch("Bruno", "ffc53d", "imker", 1.2, Vector2(22.5, 20.5)); au.nuri = mensch("Nuri", "c9b8f5", "zopf", .8, Vector2(35, -32)); au.rita.redet = 99
	sp.bau(w, de.mat); sp.position = Vector3(7.0, w.boden(7.0, 11.8) + .1, 11.8); sp.dreh = .28
	if info.get("insel", "") != "" and not frisch and not werk: if _besuche(): alt = false      # kaputter Link: die eigene Insel laden
	if alt: _lade()
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("fac8b8"); e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; var we := WorldEnvironment.new(); we.environment = e; add_child(we)
	var k := SphereMesh.new(); k.radius = 240; k.height = 480; k.radial_segments = 24; k.rings = 16; himmel.mesh = k; himmel.material_override = _sm("himmel"); himmel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; himmel.sorting_offset = -200; add_child(himmel)
	var pl := PlaneMesh.new(); pl.size = Vector2(620, 620); meer.mesh = pl; meer.material_override = _sm("wasser"); meer.position.y = Welt.WASSER; meer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(meer)
	for z: int in w.tief: _tiefe(z)
	w.tief.clear(); _tief_t = ImageTexture.create_from_image(w.tiefe); (meer.material_override as ShaderMaterial).set_shader_parameter("grund", _tief_t)
	sonne.rotation_degrees = Vector3(-46, 40, 0); sonne.light_color = Color("fff0d6"); sonne.shadow_enabled = true; sonne.directional_shadow_max_distance = 45; sonne.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sonne.shadow_bias = .08; sonne.shadow_normal_bias = 2.0; add_child(sonne)
	for i in 4: var o := OmniLight3D.new(); o.omni_range = 9; o.distance_fade_enabled = true; o.distance_fade_begin = 30; o.distance_fade_length = 10; o.light_color = Color("ffdf8a"); o.light_energy = 0; o.visible = false; add_child(o); lampen.append(o)
	add_child(nacht_); nacht_.bau(self); add_child(fo); fo.bau(self); if besuch == "": nacht_.waehle()
	nacht_.richte()
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var sm := SphereMesh.new(); sm.radius = .06; sm.height = .12; sm.radial_segments = 7; sm.rings = 4; mm.mesh = sm; mm.instance_count = 170; mm.visible_instance_count = 0; _tm.multimesh = mm
	var pm := StandardMaterial3D.new(); pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; pm.vertex_color_use_as_albedo = true; pm.vertex_color_is_srgb = true; _tm.material_override = pm; _tm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _tm.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5); add_child(_tm)
	add_child(tcam); tcam.fov = 50; tcam.far = 520; tcam.make_current(); var cl := CanvasLayer.new(); add_child(cl); hud.g = self; cl.add_child(hud); get_window().size_changed.connect(_fit); _fit(); hud.alt = alt
	if werk: _werkstatt()
	if frisch or werk: los()
func _sm(n: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % n); return m
func _tiefe(z: int) -> void:
	for x in Welt.N:
		var y := 14
		while y > 3 and w.S[x + z * Welt.N + y * Welt.NN] > 127: y -= 1
		var i := x + z * Welt.N + y * Welt.NN; var a: int = w.S[i]; var b: int = w.S[i + Welt.NN]; var h := (y + (clampf((128.0 - a) / maxf(1, b - a), 0, 1) if b > 127 else 1.0)) * Welt.V; w.tiefe.set_pixel(x, z, Color(clampf((h - 1.5) / 4.0, 0, 1), 0, 0))
func _browser() -> void:
	if OS.has_feature("web"):
		var j: Variant = JavaScriptBridge.eval("window.dollop ? JSON.stringify(window.dollop.info()) : ''", true)
		if j is String and j != "": var d: Variant = JSON.parse_string(j); if d is Dictionary: info = d
	if test_link != "": info.insel = test_link
	if "--touch" in OS.get_cmdline_user_args(): info = {"coarse": true, "dpr": 1.0}
func hand() -> bool: return info.get("coarse", false)
var _tafel := true
func _fit() -> void:
	_browser(); var f := get_window(); var px := Vector2(f.size); var css := px / float(info.get("dpr", 1.0)); var m := minf(css.x, css.y); var k := clampf(430.0 / m, .55, 1.4) if m < 620 else clampf(760.0 / m, .6, 1.2)
	_tafel = stand in ["titel", "misch", "buch"]; if hand() and not _tafel: k *= (372.0 / 430.0) if m < 620 else (620.0 / 760.0)      # beim Spielen ist alles größer: 1 Punkt ist etwa 1 Punkt des Handys
	f.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS; f.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND; f.content_scale_size = Vector2i(css * k); hud.safe_k = k
	get_viewport().scaling_3d_scale = clampf(sqrt((1.4 if hand() else 2.6) / (px.x * px.y / 1e6)) * [1.0, 1.0, .8, .62][mini(3, stufe)], .35, 1.0); sonne.shadow_enabled = stufe < 1 and not hand(); get_viewport().msaa_3d = Viewport.MSAA_2X if stufe < 2 else Viewport.MSAA_DISABLED
	get_viewport().mesh_lod_threshold = [2.0, 2.5, 4.0, 6.0][mini(3, stufe)] * (1.5 if hand() else 1.0)
	de.gras.teil = [1.0, .8, .5, .25][mini(3, stufe)] * (.7 if hand() else 1.0)
	sp.cam.fov = (72 if not hand() else 62) if px.x > px.y else 88      # breite Handys sehen auch so weit genug, dafür ist alles größer
## Am Handy bleibt ein Stück vor dem Bauen stehen, damit man es zurechtschieben kann. Beim ersten Mal kommt die kurze Einführung
func _los_hand() -> void:
	sp.selbst = hand() and einst.get("selbst", true); if not hand(): return
	sp.klein = .8; sp.geraet.scale = Vector3.ONE * .8
	fo.fein = einst.get("stellen", true)
	if stand == "spiel" and int(einst.get("lern", 0)) < 2 and (not "--test" in OS.get_cmdline_user_args() or "--lern" in OS.get_cmdline_user_args()): stand = "lern"
func los() -> void: stand = "spiel"; sp.cam.make_current(); au.rita.redet = 3; Sfx.song("insel" if einst.musik else ""); Sfx.loop("meer", true, -24); hud.neu_t = 0; _los_hand(); if not hand(): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func neu() -> void:
	for n in ["insel.dat", "insel.cfg", "insel2.dat", "insel2.cfg", "welt.dat"]: DirAccess.remove_absolute("user://" + n)
	frisch = true; get_tree().reload_current_scene()

# ---------- Insel teilen ----------
func beschreibung() -> Dictionary:
	var L := []; var D := []
	for x in leute: if x.wild == null: L.append([x.position, x.hat_haus])
	for m: Dictionary in de.moebel: if absf(m.p.x) < 51 and absf(m.p.z) < 51: D.append([Moebel.ARTEN.find_custom(func(a: Array) -> bool: return a[0] == m.art), m.m, m.p, m.d])
	return {"pos": sp.position if absf(sp.position.x) < 51 and absf(sp.position.z) < 51 else Vector3(7, w.arch.insel(Vector2i.ZERO).hoehe(0, 0) + 8, 11.8), "dreh": sp.dreh, "moebel": D, "licht": licht_p, "leute": L, "wagen": eigene.map(func(f: Fahrzeug) -> Array: return [f.bau, f.position, f.gier]), "rennen": rennen.best if rennen.hier() else {}, "bogen": bogen_fest, "kalt": de.lava_kalt > .5}
func teile() -> void:
	if not w.fertig() or jobs.size(): return
	var s := Teilen.packen(w, beschreibung()); if OS.has_feature("web"): JavaScriptBridge.eval("window.dollop.teile('%s')" % s)
func heim() -> void: if OS.has_feature("web"): JavaScriptBridge.eval("window.dollop.heim()")
func _besuche() -> bool:
	var d: Variant = Teilen.auspacken(w, info.insel); var c := ConfigFile.new(); if c.load("user://insel2.cfg") == OK: einst.merge(c.get_value("s", "einst", {}), true)
	if d is String: link_fehler = d; w.laden("res://assets/welt/insel.bin"); w._offen.clear(); w._geaendert.clear(); return false
	besuch = str(info.get("name", "")).strip_edges().left(20); if besuch == "": besuch = "einem Freund"
	au.nachbarn(); auftrag = Auftraege.FREI; formen_frei = 9; lager = {Welt.LEHM: 200, Welt.BETON: 600, Welt.GUMMI: 500, Welt.WOLKE: 400}; mat = Welt.GUMMI; w.rechne(100000000); sp.position = d.pos + Vector3(0, .2, 0); sp.dreh = d.dreh; licht_p.assign(d.licht); de.antenne.visible = false; bogen_fest = d.bogen; de.lava_kalt = 1.0 if d.kalt else 0.0
	if w.abstand(sp.position + Vector3(0, 1, 0)) < 0: sp.position.y = w.boden(sp.position.x, sp.position.z) + .1
	for i in mini(leute.size(), d.leute.size()): var x := leute[i]; x.position = d.leute[i][0]; x.hat_haus = d.leute[i][1]; x.weg = []; x.heim = Vector2(x.position.x, x.position.z)
	for e: Array in d.wagen: flitzer_neu(e[0], e[1], e[2])
	for e: Array in d.moebel: _stelle(Moebel.ARTEN[mini(e[0], Moebel.ARTEN.size() - 1)][0], clampi(e[1], 1, Welt.FARBE.size() - 1), e[2], e[3])
	if d.rennen: rennen.best = d.rennen; rennen.best.k = rennen.kennung(rennen.tore()); rennen.best.wer = besuch
	return true

# ---------- Speichern ----------
func _sichere() -> void:
	if ("--test" in OS.get_cmdline_user_args() and not "--sichern" in OS.get_cmdline_user_args()) or jobs.size() or besuch != "" or werk or fo.last: return
	w.stand_sichern("user://insel2.dat", "user://welt.dat"); var c := ConfigFile.new(); var L := []; var D := []; var W := []
	for x in leute: if x.wild == null: L.append([x.name_, x.position, x.hat_haus])
	for m: Dictionary in de.moebel: D.append([m.art, m.m, m.p, m.d])
	for e: Dictionary in de.dinge: if e.art == "baum" and e.weg > 0: W.append(e.p)
	for a: Array in [["lager", lager], ["taschen", taschen], ["mat", mat], ["form", form], ["frei", formen_frei], ["entdeckt", entdeckt], ["auftrag", auftrag], ["pos", sp.position], ["dreh", sp.dreh], ["leute", L], ["licht", licht_p], ["nacht", nacht_soll], ["gebaut", gebaut], ["moebel", D], ["erfolge", au.stand], ["ord", 1], ["wege", au.wege], ["blasen", de.geplatzt], ["vorlagen", vorlagen.map(_pack)], ["besucht", au.besucht], ["eigene", eigene.map(func(f: Fahrzeug) -> Array: return [_pack(f.bau), f.position, f.gier])], ["rennen", [rennen.best, rennen.siege]], ["wagen", au.stoffe], ["gegraben", gegraben], ["einst", einst], ["wild", wild.sichern()], ["nacht_", nacht_.sichern()], ["enden", fo.enden], ["wahl", fo.wahl], ["waffen", 2], ["mass", fo.mass], ["fein", fo.fein], ["mischer", [de.mischer.position, de.mischer.gier]], ["kahn", [de.kahn.position, de.kahn.gier]], ["baeume", W]]: c.set_value("s", a[0], a[1])
	c.save("user://insel2.cfg")
func _pack(v: Dictionary) -> Dictionary: var o := v.duplicate(); o.erase("netz"); o.s = v.s.compress(FileAccess.COMPRESSION_ZSTD); o.m = v.m.compress(FileAccess.COMPRESSION_ZSTD); o.l = v.s.size(); return o
func _aus(v: Dictionary) -> Dictionary: v.s = v.s.decompress(v.l, FileAccess.COMPRESSION_ZSTD); v.m = v.m.decompress(v.l, FileAccess.COMPRESSION_ZSTD); return v
## Spielstände der ersten, kleineren Insel übernehmen: deren Mitte liegt genau in der neuen Welt
func _uebernimm() -> bool:
	var f := FileAccess.open_compressed("user://insel.dat", FileAccess.READ, FileAccess.COMPRESSION_ZSTD); if not f: return false
	var n := 128 * 128 * 64; var a := f.get_buffer(n); var b := f.get_buffer(n); if b.size() != n: return false
	for y in range(9, 62):
		for z in 128:
			var i := z * 128 + y * 16384; var j := 64 + (z + 64) * Welt.N + y * Welt.NN
			if a.slice(i, i + 128) == w.S.slice(j, j + 128) and b.slice(i, i + 128) == w.M.slice(j, j + 128): continue
			for x in 128:
				var wx := x * .4 - 25.6; var wz := z * .4 - 25.6
				if Vector2(wx - 32, wz - 28).length() < 20.5 or Vector2(wx + 33, wz + 27).length() < 19.5 or Vector2(wx - 35, wz + 33).length() < 14.5: continue      # hier liegen jetzt neue Inseln
				if a[i + x] > 170 and w.S[j + x] > 170: continue
				if a[i + x] != w.S[j + x] or (a[i + x] < 128 and b[i + x] != w.M[j + x]): w.S[j + x] = a[i + x]; w.M[j + x] = b[i + x]; w._melde(Vector3i(x + 64, y, z + 64), Vector3i(x + 64, y, z + 64)); w._offen[(x + 64) / 8 + (z + 64) / 8 * Welt.B + y / 8 * Welt.B * Welt.B] = true
	return true
func _lade() -> void:
	var c := ConfigFile.new(); var neu2 := FileAccess.file_exists("user://insel2.dat")
	if c.load("user://insel2.cfg" if neu2 else "user://insel.cfg") != OK or not (w.stand_laden("user://insel2.dat") if neu2 else _uebernimm()): return
	w.rechne(100000000); w.weite_laden("user://welt.dat"); nacht_.g = self; nacht_.w = w; nacht_.laden(c.get_value("s", "nacht_", {})); w.sofort(c.get_value("s", "pos", sp.position), true); lager = c.get_value("s", "lager", {}); taschen.merge(c.get_value("s", "taschen", {}), true); mat = c.get_value("s", "mat", mat); form = c.get_value("s", "form", 0); formen_frei = c.get_value("s", "frei", 1); entdeckt = c.get_value("s", "entdeckt", {}); auftrag = c.get_value("s", "auftrag", 0); sp.position = c.get_value("s", "pos", sp.position) + Vector3(0, .2, 0); sp.dreh = c.get_value("s", "dreh", 0.0); licht_p.assign(c.get_value("s", "licht", [])); nacht_soll = c.get_value("s", "nacht", 0.0); nacht = nacht_soll; gebaut = c.get_value("s", "gebaut", 0); gegraben = c.get_value("s", "gegraben", 0.0); au.stand = c.get_value("s", "erfolge", {}); au.besucht = c.get_value("s", "besucht", {}); einst.merge(c.get_value("s", "einst", {}), true)
	if c.get_value("s", "ord", 0) == 0: auftrag = {9: 11, 10: 11, 12: 13}.get(auftrag, auftrag); if auftrag > 12: formen_frei = maxi(formen_frei, 6)      # Reihenfolge seit dem 25.12.2026 neu
	wild.laden(c.get_value("s", "wild", {})); au.wege = c.get_value("s", "wege", {}); de.geplatzt = c.get_value("s", "blasen", 0)
	fo.enden.assign(c.get_value("s", "enden", []))
	var wa: int = c.get_value("s", "waffen", 0); if wa >= 1: fo.mass = c.get_value("s", "mass", {}); fo.fein = c.get_value("s", "fein", false)
	if wa == 2: fo.wahl = c.get_value("s", "wahl", {})
	else: form = 0      # vor dem 27.12.2026 waren die Werkzeuge anders sortiert
	for v: Dictionary in c.get_value("s", "vorlagen", []): vorlagen.append(_aus(v))
	for e: Array in c.get_value("s", "eigene", []): flitzer_neu(_aus(e[0]), e[1], e[2])
	var re: Array = c.get_value("s", "rennen", [{}, 0]); rennen.best = re[0]; rennen.siege = re[1]; au.stoffe = c.get_value("s", "wagen", {})
	if au.vorbei(8): formen_frei = 9
	if au.vorbei(7): de.antenne.visible = false
	if auftrag == 8: au.boot_t = 0; de.boot.visible = true
	if au.vorbei(8): de.boot.visible = true; de.boot.position = Vector3(5, Welt.WASSER, 17.6); de.boot.rotation.y = PI + .3; au.nachbarn()
	if au.vorbei(14): de.lava_kalt = 1
	if au.vorbei(17): bogen_fest = true
	for e: Array in c.get_value("s", "leute", []): for x in leute: if x.name_ == e[0]: x.position = e[1]; x.hat_haus = e[2]; x.weg = []; x.heim = Vector2(e[1].x, e[1].z)
	for e: Array in c.get_value("s", "moebel", []): _stelle(e[0], e[1], e[2], e[3])
	for p: Vector3 in c.get_value("s", "baeume", []): for e: Dictionary in de.dinge: if e.art == "baum" and e.p.distance_to(p) < .5: e.weg = 200; e.k = 0; de.setze(e)
	for f: Array in [[de.mischer, "mischer"], [de.kahn, "kahn"]]: var q: Array = c.get_value("s", f[1], []); if q: f[0].position = q[0]; f[0].gier = q[1]; f[0].rotation.y = q[1]

# ---------- Mischer ----------
const STOFF := 300                # so viel fertiger Stoff geht in eine Mischung
const ZGRUND := {"pilz": Welt.LEUCHT, "saft": Welt.GUMMI, "glut": Welt.TURBO, "honig": Welt.HONIG, "watte": Welt.WOLKE, "sand": Welt.GLAS, "lehm": Welt.KERAMIK, "stein": Welt.BETON}
var misch_ort := Vector3.ZERO
func kann_text(m: int) -> String:
	if KANN.has(m): return KANN[m]
	var s := Welt.was(m); return s.left(1).to_upper() + s.substr(1) + "."
func gefunden() -> int: return entdeckt.keys().filter(func(m: int) -> bool: return m > 0).size()
func menge_von(z: String) -> int: return lager.get(int(z.substr(1)), 0) / STOFF if z[0] == "m" and z[1] < "a" else lager.get({"sand": Welt.SAND, "lehm": Welt.LEHM, "stein": Welt.STEIN}[z], 0) / ROH if z in ["sand", "lehm", "stein"] else taschen[z]
func mische_auf() -> void:
	if stand != "spiel": return
	misch_ort = de.mischer.position + Vector3(0, 2.6, 0); if not sp.faehrt and sp.position.distance_to(de.mischer.position) > 4.6: for m: Dictionary in de.moebel: if m.art == "topf" and m.p.distance_to(sp.position) < 3.4: misch_ort = m.p + Vector3(0, 1.0, 0)
	stand = "misch"; wahl.clear(); ergebnis = 0; hd.los(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; Sfx.play("tuer")
func mische_zu() -> void: if misch_t < 0: stand = "spiel"; if not hand(): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func zutat(z: String) -> void:
	if misch_t >= 0: return
	if z in wahl: wahl.erase(z); Sfx.play("klick"); return
	if menge_von(z) < 1: hud.sage("Davon hast du zu wenig"); Sfx.play("nein", -6); return
	if wahl.size() < 2: wahl.append(z); Sfx.play("plopp", -4); ergebnis = 0
	if wahl.size() == 2: misch_t = 0; Sfx.play("misch", -2)
func _mische(dt: float) -> void:
	de.trommel.rotate_object_local(Vector3.UP, dt * (9.0 if misch_t >= 0 else .5)); de.trommel.scale = Vector3.ONE * (1 + (sin(t * 45) * .02 if misch_t >= 0 else 0.0)); ergebnis_t += dt
	if misch_t < 0: return
	misch_t += dt
	if misch_t < 1.5: return
	misch_t = -1; ergebnis_t = 0; var s := wahl.duplicate(); s.sort(); var e: int = REZEPT.get("+".join(s), -2)
	if wahl.any(func(z: String) -> bool: return not ZGRUND.has(z)):      # fertige Stoffe verkneten: der neue kann alles, was drinsteckt
		var L: Array = wahl.map(func(z: String) -> int: return ZGRUND[z] if ZGRUND.has(z) else int(z.substr(1))); e = Welt.knete(L[0], L[1])
		if e == -2 or e in L: ergebnis = -4 if e == -2 else -3; wahl.clear(); Sfx.play("nein", -4); return
	ergebnis = e
	for z in wahl:
		if z in ["sand", "lehm", "stein"]: lager[{"sand": Welt.SAND, "lehm": Welt.LEHM, "stein": Welt.STEIN}[z]] -= ROH
		elif ZGRUND.has(z): taschen[z] -= 1
		else: lager[int(z.substr(1))] -= STOFF
	wahl.clear(); misch_nr += 1; w.rueck.clear(); var p := misch_ort
	if e == -2:
		Sfx.play("matsch")
		lager[Welt.LEHM] = lager.get(Welt.LEHM, 0) + ROH
		for i in 25: funke(p, Vector3(randf_range(-3, 3), randf_range(2, 6), randf_range(-3, 3)), Welt.LEHM, 1.2)
	elif e == -1:
		Sfx.play("bumm"); entdeckt[-1] = true; stand = "spiel"; if not hand(): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		sp.faehrt = null; var r := sp.position - misch_ort; r.y = 0; sp.v = r.normalized() * 9 + Vector3(0, 13, 0); hud.blitz = .8; hud.sage("KAWUMM! Das merken wir uns."); for i in 60: funke(p, Vector3(randf_range(-6, 6), randf_range(2, 10), randf_range(-6, 6)), Welt.GUMMI if i % 2 else Welt.LEUCHT, 1.5)
	else: Sfx.play("sieg" if not entdeckt.has(e) else "auftrag", -4); neu_entdeckt(e); lade(e, JE); mat = e; for i in 25: funke(p, Vector3(randf_range(-3, 3), randf_range(3, 7), randf_range(-3, 3)), e, 1.3)

# ---------- Pistole ----------
func funke(p: Vector3, v: Vector3, m: int, d := .5) -> void:
	if _teil.p.size() >= 170: return
	_teil.p.append(p); _teil.v.append(v); _teil.t.append(d); _teil.s.append(m)
func _funken(dt: float) -> void:
	var n: int = _teil.p.size(); var j := 0; var mm := _tm.multimesh
	for i in n:
		var l: float = _teil.t[i] - dt
		if l <= 0: continue
		var v: Vector3 = _teil.v[i]; if _teil.s[i] < 1000: v.y -= 11 * dt
		var p: Vector3 = _teil.p[i] + v * dt; var m: int = _teil.s[i] % 1000; _teil.p[j] = p; _teil.v[j] = v; _teil.t[j] = l; _teil.s[j] = _teil.s[i]
		mm.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3.ONE * minf(1, l * 5)), p)); var f := Welt.PAL[m]; mm.set_instance_color(j, Color(f.x, f.y, f.z)); j += 1
	mm.visible_instance_count = j; for k: String in ["p", "v", "t", "s"]: _teil[k].resize(j)

## In die Luft gezielt: der Boden unter der Stelle, auf die man schaut
func _unten(a: Vector3, r: Vector3) -> Variant:
	for l: float in [7.0, 5.0, 3.5]: var b: Variant = w.strahl(a + r * l, Vector3.DOWN, 6.0); if b != null and b.y > Welt.WASSER - .6 and w.strahl(a, r, l) == null: return b
	return null
func _pistole(dt: float) -> void:
	var a := sp.auge(); var r := hd.strahl(sp.blick()); ziel = w.strahl(a, r, 14.0 if hd.zeig == null else 18.0)
	if ziel != null and nacht_.davor(a, r, a.distance_to(ziel)): ziel = nacht_.ort if hd.zeig != null and fo.form() in ["ring", "kuppel", "kuppel_tuer"] else null      # angetippt heißt gemeint
	_biss -= dt; var mu := sp.muendung.global_position
	sp.aufsatz(fo.kopf() if viele() else 0, spruehen, dt)
	if saugen and (fo.fest or fo.last): saugen = false; fo.verwirf()
	Sfx.loop("saug", saugen, -13); Sfx.loop("spruehen", spruehen and lager.get(mat, 0) > 0 and fo.art() == Former.MALEN, -13); Sfx.loop("kneten", spruehen and fo.art() == Former.PINSEL and fo.ok, -14)
	(sp.kugel.material_override as ShaderMaterial).set_shader_parameter("farbe", Color(Welt.FARBE[mat])); sp.kugel.scale = sp.kugel.scale.lerp(Vector3.ONE * (.62 + .36 * minf(1, lager.get(mat, 0) / 400.0)), minf(1, dt * 6))
	var wasch := (1 if spruehen else 0) + (2 if saugen else 0)
	if wasch and wasch != _wisch and fo.last.is_empty(): w.rueck_neu(lager)      # jede Aktion lässt sich zurücknehmen
	_wisch = wasch; _sicht -= dt
	nacht_.visier = null
	if saugen: fo.aus(); _saug(dt, a, r, mu); return
	if fo.start == null and fo.fest.is_empty() and nacht_.kanten.size():      # auf Kanten zielen heißt schießen, egal welche Form gewählt ist
		if spruehen and nacht_.spruehe(dt, a, r, mu): fo.aus(); ring(Vector3.ZERO, 0, Color.WHITE, 0); return
		nacht_.visier = nacht_.im_visier(a, r, 13.0); if nacht_.visier and not spruehen: fo.aus(); ring(Vector3.ZERO, 0, Color.WHITE, 0); return
	if _sicht < 0: _sicht = .12; gegen = _greif(a, r)
	if sp.faehrt and not spruehen and fo.start == null and fo.last.is_empty(): fo.aus(); ring(Vector3.ZERO, 0, Color.WHITE, 0); return
	fo.schritt(dt, a, r)
var _sicht := 0.0
var gegen := {}                   # was man gerade einsaugen könnte
var _ring_an := false
## Ring auf dem Boden, dort wo gebaut oder gesaugt wird. r < 0: senkrecht durchgezogener Kreis
func ring(p: Vector3, r: float, c: Color, stark: float) -> void:
	if stark <= 0 and not _ring_an: return
	_ring_an = stark > 0
	for m: ShaderMaterial in [w.fest, w.glas, de.gras.mat]: m.set_shader_parameter("ziel", Vector4(p.x, p.y, p.z, r)); m.set_shader_parameter("zielf", Vector4(c.r, c.g, c.b, stark))
## Kuppel über einem Bewohner automatisch auf ihn ausrichten
func _mitte(p: Vector3, weit := 2.6) -> Vector3:
	for x in leute: if Vector2(x.position.x - p.x, x.position.z - p.z).length() < weit: return x.position
	return p
## Die Brücke beginnt immer vor den Füßen
func _fuss(r: Vector3) -> Vector3: return Vector3(sp.position.x, maxf(sp.position.y, Welt.WASSER + .1) - .12, sp.position.z) + Vector3(r.x, 0, r.z).normalized() * 1.0
func _job(f: String, a: Vector3, b: Vector3, r: float, h: float) -> Dictionary:
	var A := (a - Welt.O) / Welt.V; var B := (b - Welt.O) / Welt.V; var k := Welt.rahmen(f, A, B, r / Welt.V, h / Welt.V); return {"f": f, "a": A, "b": B, "r": r / Welt.V, "h": h / Welt.V, "m": mat, "y": floori(k.position.y), "y1": ceili(k.end.y), "p": (a + b) * .5}
# ---------- Vorlagen: Gebautes kopieren und noch mal hinstellen ----------
func _kopiere(mitte: Vector3, rad: float, ding: Variant = null) -> void:
	if ding: mitte = Welt.O + Vector3(ding.ort) * Welt.V; rad = minf(10.0, Vector2(ding.g, ding.h).length() * Welt.V * .5 + .6)
	var wer: Variant = null
	for x in leute: if x.hat_haus and x.position.distance_to(mitte) < rad: wer = Vector3(x.heim.x, x.position.y, x.heim.y); break
	var v: Variant = null
	if wer != null and ding: mitte = wer + Vector3(0, 1.4, 0); rad = minf(rad, 4.6)      # vom Haus eines Bewohners nur das Haus, nicht alles, was daran hängt
	if wer != null or not ding: v = w.kopiere(mitte, rad, wer)
	if v == null and ding: v = ding.duplicate(); v.erase("zellen")
	if v == null: hud.sage("Hier steht nichts Gebautes"); Sfx.play("nein", -6); return
	vorlagen.append(v); if vorlagen.size() > 8: vorlagen.pop_front()
	vorlage_i = vorlagen.size(); fo.waehle("stempel"); Sfx.play("auftrag", -4); hud.sage("Kopiert! Jetzt woanders hinstellen"); brumm(30)
	if hand(): var se: Vector3 = sp.cam.global_basis.x * (v.g * Welt.V + .8); hd.stell_hin({"a": Vector3(mitte.x + se.x, fo._grund(mitte.x + se.x, mitte.z + se.z, mitte.y), mitte.z + se.z)}); hd.schwenk = mitte + se      # die Kopie steht gleich daneben
	for i in 20: funke(mitte + Vector3(randf_range(-2, 2), randf_range(0, 3), randf_range(-2, 2)), Vector3(0, 2, 0), Welt.LEUCHT, .8)
func _viertel() -> int: return posmod(roundi(sp.dreh / (PI / 2)), 4)
func _stempel(p: Vector3, viertel := _viertel()) -> void:
	vorlage_i = clampi(vorlage_i, 1, vorlagen.size()); var v: Dictionary = vorlagen[vorlage_i - 1]; var tausch := {}; var kosten := {}
	for m: int in v.n:
		var zu := mat if m == v.haupt else m; var k := ceili(v.n[m] * .6)
		if zu != mat and lager.get(zu, 0) - kosten.get(zu, 0) < k: zu = mat
		tausch[m] = zu; kosten[zu] = kosten.get(zu, 0) + k
	for m: int in kosten: if lager.get(m, 0) < kosten[m] and not werk: hud.sage("Dafür fehlen noch %d %s" % [kosten[m] - lager.get(m, 0), Welt.NAME[m]]); Sfx.play("nein", -6); return
	var q := p; var n := w.stemple(v, q, viertel, tausch)
	if n < 10: hud.sage("Hier ist kein Platz"); Sfx.play("nein", -6); return
	for m: int in kosten: if not werk: lager[m] -= kosten[m]
	gebaut += n; de.maehe(q, v.g * Welt.V * .5); au.neuer_bau("stempel", mat, q, n); Sfx.play("kuppel", -2, 1.1); sp.ruck = .5; brumm(40)
	for i in 30: var a := randf() * TAU; funke(q + Vector3(cos(a), .2, sin(a)) * v.g * Welt.V * .5, Vector3(cos(a), 2.5, sin(a)), mat, .8)
# ---------- Fahrzeuge ----------
func wagen() -> Array[Fahrzeug]: var L: Array[Fahrzeug] = [de.mischer, de.kahn]; L.append_array(eigene); return L
func _raeder_dran(mitte: Vector3, rad: float, ding: Variant = null) -> void:
	if ding: mitte = Welt.O + Vector3(ding.ort) * Welt.V; rad = ding.g * Welt.V * .5
	for x in leute: if x.hat_haus and Vector2(x.heim.x - mitte.x, x.heim.y - mitte.z).length() < rad + 1.5: hud.sage("Das ist das Haus von %s!" % x.name_); Sfx.play("nein", -6); return
	var v: Variant = ding.duplicate() if ding else w.kopiere(mitte, rad, null, 6)
	if v == null: hud.sage("Sprüh erst einen Klecks, dann kommen Räder dran"); Sfx.play("nein", -6); return
	v.erase("zellen"); v.erase("netz"); w.rueck.clear(); w.entferne(v); w.rueck.clear(); var f := flitzer_neu(v, Welt.O + Vector3(v.ort) * Welt.V, wrapf(sp.dreh + PI, -PI, PI)); f.vy = 5; f.position.y += .4; f.luft = true; licht_p = licht_p.filter(func(q: Vector3) -> bool: return q.distance_to(mitte) > rad + 1.2)
	Sfx.play("sieg", -5, 1.2); Sfx.play("hupe", -6, 1.4); brumm(60); hud.sage("%s! %s" % [f.fahrname(), Fahrzeug.EIGEN.get(v.haupt, Fahrzeug.EIGEN[Welt.BETON])[2]]); au.wagen_da(v.haupt)
	for i in 40: var a := randf() * TAU; funke(mitte + Vector3(cos(a), .3, sin(a)) * 1.5, Vector3(cos(a) * 3, randf_range(2, 6), sin(a) * 3), [v.haupt, Welt.LEUCHT][i % 2], 1.0)
func flitzer_neu(v: Dictionary, p: Vector3, d: float) -> Fahrzeug:
	var f := Fahrzeug.flitzer(w, v, d, de.mat); f.position = p; add_child(f); eigene.append(f)
	if eigene.size() > 3: var alt: Fahrzeug = eigene[0] if eigene[0] != sp.faehrt else eigene[1]; zerlege(alt)
	return f
func zerlege(f: Fahrzeug) -> void:
	for m: int in f.bau.n: lager[m] = lager.get(m, 0) + int(f.bau.n[m] * .6)
	for i in 24: funke(f.position + Vector3(randf_range(-1, 1), randf_range(.3, 1.6), randf_range(-1, 1)), Vector3(randf_range(-3, 3), randf_range(1, 5), randf_range(-3, 3)), f.bau.haupt, .9)
	eigene.erase(f); f.queue_free()
## Kurzes Brummen am Handy
func neu_entdeckt(m: int) -> void: entdeckt[m] = true; au.erfolg("stoffe", entdeckt.size())
func brumm(ms: int) -> void: if hand() and einst.vibra: Input.vibrate_handheld(ms)
# ---------- Möbel ----------
func _md() -> float: return snappedf(sp.dreh, PI / 8)
func _moebel_ab(p: Vector3, d := _md()) -> void:
	if (lager.get(mat, 0) < 20 and not werk) or sp.auge().distance_to(p) > 9.5: return
	if not werk: lager[mat] -= 20
	_stelle(Moebel.ARTEN[moebel_i][0], mat, p, d); Sfx.play("plopp", -2, .8); for i in 14: funke(p + Vector3(0, .5, 0), Vector3(randf_range(-2, 2), randf_range(1, 4), randf_range(-2, 2)), mat, .7)
func _stelle(art: String, m: int, p: Vector3, d: float) -> void:
	if not _mmat.has(m): var q := de.mat.duplicate() as ShaderMaterial; q.set_shader_parameter("farbe", Color(Welt.FARBE[m])); _mmat[m] = q
	var n := MeshInstance3D.new(); n.mesh = Moebel.bau(art); n.material_override = _mmat[m]; n.position = p; n.rotation.y = d; n.visibility_range_end = 45; add_child(n); de.moebel.append({"n": n, "art": art, "m": m, "p": p, "d": d}); if art == "lampe": licht_p.append(p + Vector3(0, 1.3, 0))
var _mmat := {}
## Die Pfeile neben der Beschriftung: nächstes Möbel, nächste Kopie, sonst die Größe
func moebel_wechsel(d := 1) -> void:
	Sfx.play("klick"); fo._key = ""; hud.funk_t = 0.0
	match fo.form():
		"stempel": vorlage_i = wrapi(vorlage_i - 1 + d, 0, maxi(1, vorlagen.size())) + 1
		"moebel": moebel_i = wrapi(moebel_i + d, 0, Moebel.ARTEN.size())
		_: if fo.hauptmasz() != "": fo.stell(fo.hauptmasz(), d)
func zurueck() -> void:
	if jobs.size() or saugen or spruehen: return
	if fo.fest or fo.last: fo.verwirf(); return
	var r := w.rueck_nimm()
	if r.is_empty(): hud.sage("Nichts zum Zurücknehmen"); return
	lager = r.lager.duplicate() if misch_nr == r.get("misch", misch_nr) else lager; Sfx.play("plopp", -4, .7); hud.sage("Zurückgenommen"); licht_p = licht_p.filter(func(q: Vector3) -> bool: return w.abstand(q - Vector3(0, .8, 0)) < .6 or de.moebel.any(func(m: Dictionary) -> bool: return m.art == "lampe" and m.p.distance_to(q) < 1.6))
var misch_nr := 0
var _letzter_turm := {}
func _baue() -> void:
	var t0 := Time.get_ticks_usec(); var us := 3000
	while jobs.size():
		var j: Dictionary = jobs[0]
		if j.get("warte", 0.0) > 0: j.warte -= maxf(.004, get_process_delta_time()); break      # der Klecks fliegt noch
		if j.get("weg", false):
			var o := w.abtrag(j.f, j.a, j.b, j.r, j.h, j.y, j.y); nimm(o); for m: int in o: gegraben += o[m] * 2
			if not j.has("maehen"): j.maehen = true; _raeume(j)
			j.y += 1; if j.y > j.y1: jobs.pop_front()
			if Time.get_ticks_usec() - t0 > us: break
			continue
		if j.f == "loch": fo._schnitt(j); jobs.pop_front(); break
		if j.has("pflanzen"):      # Pflanzen in der Röhre weichen
			for d: Dictionary in de.dinge: if d.weg <= 0 and Geometry3D.get_closest_point_to_segment(d.p, j.pflanzen[0], j.pflanzen[1]).distance_to(d.p) < 1.7: d.weg = 200.0; d.k = 0.0; de.setze(d)
			for i in 9: de.maehe((j.pflanzen[0] as Vector3).lerp(j.pflanzen[1], i / 8.0), 1.6)
			j.erase("pflanzen")
		var n := w.auftrag(j.f, j.a, j.b, j.r, j.h, j.m, j.y, j.y); gebaut += n; if not werk and not j.has("bezahlt"): lager[j.m] = maxi(0, lager.get(j.m, 0) - ceili(n * .6))
		if j.f == "kuppel" and n > 0: for i in 3: var a := randf() * TAU; var q := sqrt(maxf(0, j.h * j.h - pow(j.y - j.a.y, 2))) * Welt.V; funke(Welt.O + j.a * Welt.V + Vector3(cos(a) * q, (j.y - j.a.y) * Welt.V, sin(a) * q), Vector3(cos(a), 1.5, sin(a)), j.m, .5)
		if n > 0 and Welt.kann(j.m, Welt.LEUCHT) and not licht_p.any(func(q: Vector3) -> bool: return q.distance_to(j.p) < 2.5): licht_p.append(j.p + Vector3(0, .8, 0))
		if j.y == int(j.a.y): de.maehe(j.p, j.h * Welt.V if j.f in ["kuppel", "platte"] else (j.b.x - j.a.x) * Welt.V if j.f in ["haus", "zelt", "kegel"] else 2.8 if j.f in ["turm", "wendel"] else 1.4 if j.f == "roehre" else 1.0)
		j.y += 1; if lager[j.m] <= 0 and n > 0 and j.f == "strang": j.y = 999; hud.sage(str(Welt.NAME[j.m]) + " ist leer")
		j.n = j.get("n", 0) + n
		if j.y > j.y1: jobs.pop_front(); if j.n > 0: au.neuer_bau(j.f, j.m, j.p, j.n)
		if j.y <= j.y1 and j.f in SCHICHT: break      # eine Schicht je Bild: man sieht sie wachsen
		if Time.get_ticks_usec() - t0 > us: break

const SCHICHT := ["kuppel", "turm", "ring", "wand", "bogenwand", "zinnen", "tor", "haus", "zelt", "kegel", "schale", "hut", "wendel", "treppe"]
## Was in einem Schnitt steht, muss weg: Pflanzen, Gras, Lampenlicht
func _raeume(j: Dictionary) -> void:
	for d: Dictionary in de.dinge: if d.weg <= 0 and d.p.distance_to(j.p) < 12 and Welt.form(j.f, (d.p - Welt.O) / Welt.V, j.a, j.b, j.r, j.h) < 1.0: d.weg = 200.0; d.k = 0.0; de.setze(d)
	var a := Welt.O + (j.a as Vector3) * Welt.V; var b := Welt.O + (j.b as Vector3) * Welt.V; for i in 7: de.maehe(a.lerp(b, i / 6.0), maxf(j.r, j.h if j.f != "zylinder" else 0.0) * Welt.V)
	licht_p = licht_p.filter(func(q: Vector3) -> bool: return Welt.form(j.f, (q - Vector3(0, .8, 0) - Welt.O) / Welt.V, j.a, j.b, j.r, j.h) > 0)
## Was liegt im Fadenkreuz? Pflanzen, Tiere, Möbel, Wagen
func _greif(a: Vector3, r: Vector3) -> Dictionary:
	var best := {}; var bd := 99.0; var gf := 1.0 if not hand() else 1.35 if hd.zeig == null else 1.7      # mit dem Daumen trifft man ungenauer
	for e: Dictionary in de.dinge:
		if e.weg > 0 or absf(e.a.x - a.x) > 8 or absf(e.a.z - a.z) > 8: continue
		var baum: bool = e.art == "baum"; var c: Vector3 = e.a + Vector3(0, .3 if not baum else 2.2 * e.s, 0); var l := (c - a).dot(r); if l < 0 or l > 6.5: continue
		var q := (a + r * l).distance_to(c); if q < (.6 if not baum else 1.0) * gf and l < bd and (ziel == null or a.distance_to(ziel) > l - 1.2): bd = l; best = e
	for e: Dictionary in de.schafe:
		if e.wolle < .9: continue
		var c: Vector3 = e.n.position + Vector3(0, .6, 0); var l := (c - a).dot(r); if l > 0 and l < 6 and (a + r * l).distance_to(c) < .75 * gf and l < bd + 2.0: bd = l; best = e      # Tiere vor Pflanzen
	for e: Dictionary in de.moebel:
		var c: Vector3 = e.p + Vector3(0, .5, 0); var l := (c - a).dot(r); if l > 0 and l < 5.5 and (a + r * l).distance_to(c) < .5 * gf and l < bd: bd = l; best = e
	for f in eigene:
		var c: Vector3 = f.position + Vector3(0, f.hoch * .45, 0); var l := (c - a).dot(r); if l > 0 and l < 7 and (a + r * l).distance_to(c) < maxf(f.lang, f.breit) * .8 and l < bd: bd = l; best = f.get_meta("e", {"wagen": f, "n": f}); f.set_meta("e", best)
	return best
func gegenname() -> String:
	if gegen.is_empty(): return ""
	if gegen.has("wagen"): return gegen.wagen.fahrname()
	if gegen.has("wolle"): return "Schaf"
	if gegen.has("n"): return Moebel.ARTEN[Moebel.ARTEN.find_custom(func(e: Array) -> bool: return e[0] == gegen.art)][1]
	return "Beerenbaum" if gegen.art == "baum" else ZUTAT.filter(func(e: Array) -> bool: return e[0] == gegen.art)[0][1]
func _saug(dt: float, a: Vector3, r: Vector3, mu: Vector3) -> void:
	sp.ruck = maxf(sp.ruck, .1 + sin(t * 50) * .06); var best := _greif(a, r); gegen = best
	if nacht_.saug(dt, a, r, mu): ring(Vector3.ZERO, 0, Color.WHITE, 0); return
	if best: ring(Vector3.ZERO, 0, Color.WHITE, 0)
	elif ziel != null: ring(ziel - r * .3, _maul(), Color("ff7a5c"), 1.0 if a.distance_to(ziel) <= 7.5 else .35)
	if best:
		best.zug = best.get("zug", 0.0) + dt * (1.1 if best.get("art", "") == "baum" else .8 if best.has("wagen") else 1.8)
		if best.has("wagen"): best.n.rotation.z = sin(t * 40) * .08
		elif best.has("wolle"): best.n.get_child(1).scale = Vector3.ONE * (1 - best.zug * .8); best.n.rotation.z = sin(t * 40) * .1
		elif best.has("n"): best.n.rotation.z = sin(t * 38) * .12
		else: best.a = best.a + (mu - best.a).normalized() * dt * 3 * best.zug; best.wach = true; de.setze(best, sin(t * 38) * .12)
		if best.zug >= 1:
			brumm(20)
			best.zug = 0; Sfx.play("plopp")
			if best.has("wagen"): zerlege(best.wagen); hud.sage("Zerlegt. Das Material ist wieder da")
			elif best.has("wolle"): best.wolle = 0.0; best.n.rotation.z = 0; taschen.watte += 1; hud.plus("watte"); Sfx.play("maeh", -4); au.erfolg("schaf", au.stand.get("schaf", 0) + 1)
			elif best.has("n"): lager[best.m] = lager.get(best.m, 0) + 20; best.n.queue_free(); de.moebel.erase(best); licht_p = licht_p.filter(func(q: Vector3) -> bool: return best.art != "lampe" or q.distance_to(best.p) > 1.6)
			elif best.art == "baum":
				taschen.saft += 1; best.weg = 200.0; best.k = 0.0; de.setze(best); hud.sage("Blubberbeeren aus dem Baum!")
				for i in 14: funke(best.p + Vector3(randf() - .5, 2.4 + randf(), randf() - .5), Vector3(randf_range(-2, 2), 2, randf_range(-2, 2)), Welt.GUMMI, .8)
			else: taschen[best.art] += 1; best.weg = 45.0; best.k = 0.0; de.setze(best); hud.plus(best.art)
		return
	if ziel == null or a.distance_to(ziel) > 7.5: return
	if nacht_.nah(ziel, nacht_.radius() + 1.0): return      # dem Urklecks auch nicht
	# Niemandem den Boden unter den Füßen wegziehen
	for x in leute: if Vector2(ziel.x - x.position.x, ziel.z - x.position.z).length() < 1.7 and ziel.y < x.position.y + .35: return
	for i in 2: var q: Vector3 = ziel + Vector3(randf() - .5, randf() * .4, randf() - .5); funke(q, (mu - q) * 3.0, 1000 + maxi(1, w.stoff(ziel - r * -.2)), .32)
	if _biss <= 0:
		brumm(8); _biss = .1; var o := w.saug(ziel - r * .3, _maul()); de.maehe(ziel, 1.3); nimm(o); for m: int in o: gegraben += o[m] * 2
		au.erfolg("grab", gegraben)
		if mat < 4 and (lager.get(mat, 0) < 40 or auftrag == 0): mat = _meist()
		licht_p = licht_p.filter(func(q: Vector3) -> bool: return q.distance_to(ziel) > 1.6 or w.abstand(q - Vector3(0, .8, 0)) < .3 or de.moebel.any(func(m: Dictionary) -> bool: return m.art == "lampe" and m.p.distance_to(q) < 1.6))

## Aufgesaugtes in den Tank. Gebautes gibt zurück, was es gekostet hat, Natur doppelt
var _krume := {}
func nimm(o: Dictionary) -> void:
	for m: int in o: var k: int = Welt.ROHVON.get(m, m); var x: float = _krume.get(k, 0.0) + o[m] * (.6 if Welt.GEB[m] else 2.0); lade(k, int(x)); _krume[k] = x - int(x)
func tank() -> int: return nacht_.tank()
## Füllt einen Stoff nach, höchstens bis der Tank voll ist
func lade(m: int, n: int) -> void:
	var da: int = lager.get(m, 0); if n <= 0 or werk: lager[m] = da; return
	if da >= tank(): if t > _voll_t: _voll_t = t + 4; hud.sage("Tank voll. Füttere den Urklecks, dann wird er größer"); return
	lager[m] = mini(maxi(da, tank()), da + n)
var _voll_t := 0.0
func _maul() -> float: return .95 + .12 * (nacht_.stufe - 1)

# ---------- Ablauf ----------
func _process(dt: float) -> void:
	dt = minf(dt, .05); t += dt; _lupe = lerpf(_lupe, dt, .05)
	if hand() and _tafel != (stand in ["titel", "misch", "buch"]): _fit()
	if stand == "titel":
		wild.schritt(dt, 3500)
		var a := t * .07 + .5; tcam.position = Vector3(cos(a) * 38, 19 + sin(t * .2), sin(a) * 38); tcam.look_at(Vector3(0, 6.2, 0)); himmel.position = tcam.position
	else:
		if stand == "spiel":
			var k := Vector2(Input.get_axis("ui_left", "ui_right"), 0) * 0.0
			if not hand(): k = Vector2(int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A)), int(Input.is_physical_key_pressed(KEY_W)) - int(Input.is_physical_key_pressed(KEY_S)))
			if hand(): hd.schritt(dt)
			if k == Vector2.ZERO: k = stick if hd.tritt == 0 else Vector2(stick.x, hd.tritt)
			sp.will = k; _pistole(dt)
		else: sp.will = Vector2.ZERO; Sfx.loop("saug", false); Sfx.loop("spruehen", false)
		sp.links = -1.0 if einst.links else 1.0; sp.benutzt = spruehen or saugen; sp.schritt(dt); himmel.position = sp.position; _umfeld(dt); _platz(dt); _pr += dt
		if _pr > .5: _pr = 0; au.pruefe()
		rennen.schritt(dt); wetter.schritt(dt); au.schritt(dt); if stand == "spiel": nacht_.schritt(dt)
		sich += dt; if sich > 20 and jobs.is_empty(): sich = 0; _sichere()
		if t > 5 and einst.grafik == 0 and not "--test" in OS.get_cmdline_user_args():
			_lahm = _lahm + dt if _lupe > 1 / 40.0 else maxf(0, _lahm - dt)
			if _lahm > 2.5 and stufe < 3: stufe += 1; _lahm = 0; _fit()
	var tb := Time.get_ticks_usec(); _baue(); if stand != "titel" and jobs.is_empty(): _reise(dt)
	w.rechne(maxi(1500, 4500 - (Time.get_ticks_usec() - tb)));      # zusammen höchstens etwa 4,5 ms je Bild
	_mische(dt); _funken(dt); konfetti -= dt
	if info.get("werte", false) and Engine.get_process_frames() % 20 == 0: JavaScriptBridge.eval("window.dollopWerte=" + werte())
	var ich := sp.position if stand != "titel" else Vector3(0, 14, 0); de.schritt(dt, ich, nacht); for x in leute: x.schritt(dt, w, ich)
	_licht(dt)
	if w.tief.size() and w.fertig():
		for z: int in w.tief.keys().slice(0, 4): _tiefe(z); w.tief.erase(z)
		if w.tief.is_empty(): _tief_t.update(w.tiefe)
## Das Fenster der Welt läuft mit. Rechenzeit teilt es sich mit dem Bauen
func _reise(dt: float) -> void:
	var v := (sp.position - _vor) / maxf(dt, .001); _vor = sp.position; if v.length() > 60: v = Vector3.ZERO
	if _reiseziel != null: if hud.vorhang < 1.7: _reise_an()
	w.stroeme(sp.position, v, 2600); if w.tief_neu: w.tief_neu = false; _tief_t.update(w.tiefe); (meer.material_override as ShaderMaterial).set_shader_parameter("ecke", Vector2(Welt.O.x, Welt.O.z))
	meer.position.x = sp.position.x; meer.position.z = sp.position.z; de.gras.schritt(dt, sp.position); de.gras.mat.set_shader_parameter("du", sp.position)
	wild.schritt(dt, 1500)
## Fahne auf einer Insel: dorthin kann man über die Karte zurück
func fahne(q: Vector2i) -> Variant:
	for m: Dictionary in de.moebel: if m.art == "fahne" and Archipel.feld(m.p.x, m.p.z) == q: return m.p
	return null
var _reiseziel: Variant = null
func reise_zu(q: Vector2i) -> void:
	var z: Variant = Vector3(7, 0, 11.8) if q == Vector2i.ZERO else fahne(q); if z == null: return
	_ablegen(); buch_zu(); hud.vorhang = 2.0; _reiseziel = z; Sfx.play("tut", -6)
func _reise_an() -> void:
	var z: Vector3 = _reiseziel; _reiseziel = null; if sp.faehrt: sp.faehrt = null
	while jobs.size(): _baue()
	w.sofort(z, true); var b: Variant = w.strahl(Vector3(z.x, 24, z.z) if z.y == 0 else z + Vector3(1.2, 2.0, 1.2), Vector3.DOWN, 24.0); sp.position = (b if b != null else z + Vector3(0, 1, 0)) + Vector3(0, .15, 0); sp.v = Vector3.ZERO; _vor = sp.position; hud.vorhang = 1.2
## Beerenblasen: platt fahren oder dagegen hüpfen
func _platz(dt: float) -> void:
	if not Welt.drin(Vector3.ZERO, 20): return
	var f := sp.faehrt != null and sp.faehrt != de.kahn
	for p in de.blasen_schritt(dt, t, (au.nr == 10 or au.vorbei(10)) and not nacht_.laeuft, sp.position + Vector3(0, -.6, 0) + (sp.faehrt.vorn() if f else Vector3(0, 1.4, 0)), 3.0 if f else 1.7):
		if nacht_.friedlich(): nacht_.streu(p, 1)      # ohne Nächte kommen die Murmeln aus den Blasen
		taschen.saft += 1; hud.sage(["Platsch! Eine Beere!", "Und noch eine!", "Blubb!", "Volltreffer!"][de.geplatzt % 4]); Sfx.play("plopp", 0, .7 + de.geplatzt % 5 * .12); Sfx.play("matsch", -8, 1.5); sp.ruck = .4; brumm(35); au.erfolg("blasen", de.geplatzt)
		for i in 34: funke(p, Vector3(randf_range(-5, 5), randf_range(1, 7), randf_range(-5, 5)), Welt.GUMMI, 1.1)
## Fahrzeuge in der Nähe, Lava, Stupser, höchster Bau
func _umfeld(dt: float) -> void:
	_nah = (sp.position.distance_to(de.mischer.position) < 4.6 if not sp.faehrt else sp.faehrt == de.mischer); _nah_f = null
	if not _nah and not sp.faehrt: _nah = de.moebel.any(func(m: Dictionary) -> bool: return m.art == "topf" and m.p.distance_to(sp.position) < 3.4)
	for f in wagen(): if f.art == "flitzer" or (f == de.kahn and au.vorbei(6)) or (f == de.mischer and au.vorbei(9)): if sp.position.distance_to(f.position) < (4.2 if f == de.mischer else 3.6 if f == de.kahn else 1.8 + maxf(f.lang, f.breit)) and (_nah_f == null or f.position.distance_to(sp.position) < _nah_f.position.distance_to(sp.position)): _nah_f = f
	if sp.faehrt == null and de.heiss(sp.position): sp.v.y = 12; sp.steht = false; sp.v.x *= -.6; sp.v.z *= -.6; sp.ruck = 1; hud.blitz = .25; hud.sage("Heiß! Heiß! Heiß!"); Sfx.play("zisch")
	var fz := sp.faehrt if sp.faehrt else de.mischer
	if absf(fz.tempo) > 1.5 and fz.art != "kahn": for x in leute: var d := x.position - fz.position; d.y = 0; if d.length() < .5 + fz.lang and x.platz.is_empty(): x.stups = d.normalized() * (3 + absf(fz.tempo) * .6); x.jubel = .5; x.satz = ["He!", "Hoppla!", "Bremse links!"][randi() % 3]; x.satz_t = 1.6
	if sp.faehrt and sp.faehrt.art == "flitzer" and Welt.kann(sp.faehrt.bau.haupt, Welt.REGEN) and absf(sp.faehrt.tempo) > 3: funke(sp.faehrt.position - sp.faehrt.vorn() * sp.faehrt.lang + Vector3(randf_range(-.6, .6), .5, randf_range(-.6, .6)), Vector3(0, 1.5, 0), [Welt.GUMMI, Welt.LEUCHT, Welt.KERAMIK, Welt.TURBO, Welt.MOOS][randi() % 5], 1.2)
	for f in wagen(): if f != sp.faehrt and (absf(f.tempo) > .05 or f.luft or (f.position.distance_to(sp.position) < 14 and (f == de.kahn or Engine.get_process_frames() % 8 == 0))): f.schritt(dt, 0, 0)      # stehende Wagen nur ab und zu prüfen
	Sfx.loop("motor", sp.faehrt != null, -20 + minf(8, absf(sp.faehrt.tempo) * .6) if sp.faehrt else -20)
	if au.vorbei(14): de.lava_kalt = move_toward(de.lava_kalt, 1, dt * .3)
	de.lava_mat.set_shader_parameter("kalt", de.lava_kalt)
	if sp.steht and Welt.GEB[w.stoff(sp.position - Vector3(0, .1, 0))]: au.erfolg("turm", sp.position.y - Welt.WASSER)
func steig() -> void:
	if sp.faehrt:
		var f := sp.faehrt; var q := Vector3(cos(f.gier), 0, -sin(f.gier)); sp.faehrt = null; var best := f.position + Vector3(0, 2.6, 0)
		for d: Vector3 in [q * (f.breit + 1.3), -q * (f.breit + 1.3), f.vorn() * (f.lang + 1.3), -f.vorn() * (f.lang + 1.3)]: var b: Variant = w.strahl(f.position + d + Vector3(0, 2.2, 0), Vector3.DOWN, 5.0); if b != null and b.y > Welt.WASSER - .3 and w.abstand(b + Vector3(0, 1.0, 0)) > .3: best = b + Vector3(0, .1, 0); break
		sp.position = best; sp.v = Vector3.ZERO; Sfx.play("tuer")
	elif _nah_f: hd.los(); sp.faehrt = _nah_f; sp.dreh = wrapf(_nah_f.gier + PI, -PI, PI); sp.neig = -.12; Sfx.play("tuer"); Sfx.play("hupe", -6); hud.sage("Links lenken, rechts Gas und Bremse" if hand() else "WASD fahren, Leertaste %s, F aussteigen" % ("springen" if sp.faehrt.art == "flitzer" else "hupen"))
func hopp() -> void:
	if sp.faehrt and sp.faehrt.art == "flitzer":
		if sp.faehrt.huepf(): Sfx.play("boing" if sp.faehrt.P.sprung > 8 else "hopp", -5)
	elif sp.faehrt:
		Sfx.play("hupe" if sp.faehrt == de.mischer else "tut", -4)
		for x in leute: if x.position.distance_to(sp.position) < 10: x.jubel = .8
	else: sp.sprung = true
func stelle_ein(n: String) -> void:
	Sfx.play("klick")
	match n:
		"grafik": einst.grafik = (einst.grafik + 1) % 3; stufe = [0, 0, 2][einst.grafik]; _fit()
		"blick": einst.blick = (einst.blick + 1) % 3
		"links", "gross", "vibra", "friedlich": einst[n] = not einst[n]; brumm(30)
		"stellen", "selbst": einst[n] = not einst.get(n, true); _los_hand()
		"musik": einst.musik = not einst.musik; Sfx.song("insel" if einst.musik else "")
	sich = maxf(sich, 17)
func werte() -> String:
	var kn := {}; for n: String in hud._kn: var q: Vector2 = (hud._kn[n] as Rect2).get_center() / hud.size; kn[n] = [q.x, q.y]
	var gr := []; for e: Array in hd.griffe_da(): if e[0] == "m": gr = [e[1].x / hud.size.x, e[1].y / hud.size.y]
	return JSON.stringify({"knoepfe": kn, "griff": gr, "pos": [sp.position.x, sp.position.z], "dreh": sp.dreh, "bild": _lupe * 1000, "netz": w.ms, "stufe": stufe, "auftrag": auftrag, "stand": stand, "hand": fo.form(), "masse": fo.mass, "fest": fo.fest.size(), "werk": werk, "gebaut": gebaut, "rufe": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "cpu": Performance.get_monitor(Performance.TIME_PROCESS) * 1000})
func _licht(dt: float) -> void:
	if morgen > 0:
		morgen -= dt
		if morgen <= 0: nacht_soll = 0; tageszeit = Nacht.TAG - 80 if auftrag == 25 else 0.0
	elif au.vorbei(5) and au.fest < 0 and stand != "titel":
		if stand == "spiel": nacht_soll = 1.0 if nacht_.uhr(dt) else 0.0
	nacht = move_toward(nacht, nacht_soll, dt * .22); var so := lerpf(.17, .05, nacht) * (1 - wetter.regen * .55) * (1.0 if sonne.shadow_enabled else 6.0); var du := Color("fac8b8").lerp(Color("c9c4cf"), wetter.regen * .8).lerp(Color("55406e"), nacht); sonne.light_color = Color("fff0d6").lerp(Color("a8b8ff"), nacht)
	if absf(wetter.regen - _rz) > .002: _rz = wetter.regen; (himmel.material_override as ShaderMaterial).set_shader_parameter("regen", _rz); _nz = -1
	if absf(nacht - _nz) < .002 and so == _soz and _mmat.size() + eigene.size() == _mz: _lampen(); return      # nichts geändert: Karte in Ruhe lassen
	_nz = nacht; _soz = so; _mz = _mmat.size() + eigene.size()
	for m: ShaderMaterial in _mmat.values() + Welt._lose + [w.fest, w.glas, de.mat, de.pmat, de.gras.mat, wild._mat, sp.kugel.material_override, himmel.material_override, meer.material_override]: m.set_shader_parameter("nacht", nacht); m.set_shader_parameter("sonne", so); m.set_shader_parameter("dunst", du)
	_lampen()
var _nz := -1.0
var _rz := -1.0
var _soz := -1.0
var _mz := -1
func _lampen() -> void:
	if nacht < .05:
		if lampen[0].visible: for o in lampen: o.visible = false
		return
	var p := sp.position; var L := licht_p.duplicate(); if nacht_.visible: L.append(nacht_.ort + Vector3(0, nacht_.radius() * 2 + 1.2, 0))
	L.sort_custom(func(a: Vector3, c: Vector3) -> bool: return a.distance_squared_to(p) < c.distance_squared_to(p))
	for i in 4: var o := lampen[i]; o.visible = i < L.size() and nacht > .05; if o.visible: o.position = L[i]; o.light_energy = nacht * 1.6

# ---------- Eingabe ----------
func _notification(n: int) -> void: if n == NOTIFICATION_APPLICATION_FOCUS_OUT: hd.los()
## Sieben Gruppen. Noch mal dieselbe Taste nimmt die nächste Form darin. Steht gerade ein Stück zur Einstellung, wechselt es live
func form_da(i: int) -> bool: return ALLES_FREI or werk or i < formen_frei
func viele() -> bool: return form_da(1)
func form_wahl(i: int) -> void:
	if not form_da(i): return
	if form == i: variante(1); return
	hol(fo.funk_in(i)); _gewaehlt()
## Nächste Form in der Gruppe, beim Möbel das nächste Möbelstück
func variante(d: int) -> void:
	hud._sag_t = minf(hud._sag_t, .15); if fo.form() == "moebel": moebel_wechsel(d); return
	var L := fo.arten(); hol(L[wrapi(L.find(fo.form()) + d, 0, L.size())]); Sfx.play("klick", -4)
## Wechselt das Werkzeug. Was gerade zur Einstellung steht, wird gegen das neue Teil getauscht
func hol(id: String, neu := false) -> bool:
	var alt := fo.fest; var af := fo.form(); werkzeug(id)
	return hd.stell_hin(alt, af) if alt or neu else false
func _ablegen() -> void: if fo.last: fo.verwirf()
func _gewaehlt() -> void: Sfx.play("klick"); hud.funk_t = 0.0; hud.sage("%s: %s" % [fo.name_(), fo.info_()])
## Nimmt ein bestimmtes Werkzeug in die Hand
func werkzeug(id: String) -> void: _ablegen(); fo.waehle(id); hud.funk_t = 0.0
func fein() -> void:
	fo.fein = not fo.fein; if fo.fest: fo.verwirf()
	Sfx.play("klick"); hud.sage("Feinbau an: nach dem Loslassen noch einstellen" if fo.fein else "Feinbau aus: Loslassen baut sofort")
## Werkstatt: alles ausprobieren, ohne Geschichte und ohne Nächte
func _werkstatt() -> void:
	var c := ConfigFile.new(); if c.load("user://insel2.cfg") == OK: einst.merge(c.get_value("s", "einst", {}), true)
	auftrag = Auftraege.FREI; formen_frei = 10; for m in [Welt.SAND, Welt.LEHM, Welt.STEIN] + REZEPT.values().filter(func(e: int) -> bool: return e > 0): lager[m] = 9999
	mat = Welt.BETON; de.antenne.visible = false; bogen_fest = true; de.lava_kalt = 1.0; nacht_.stufe = 4; nacht_.kennt = true; nacht_.richte()
func kanten_rufen() -> void:
	buch_zu(); Sfx.play("horn", -6)
	for i in 3: var d := Former._vek(sp.dreh + PI + (i - 1) * .5) * 9; var p := sp.position + d; p.y = w.boden(p.x, p.z, sp.position.y + 8); nacht_.setze(i % 2, p + Vector3(0, 5, 0)).tut = Kante.FLIEGT
func werkstatt(an: bool) -> void: werk = an; frisch = false; get_tree().reload_current_scene()
func buch_auf() -> void: stand = "buch"; hd.los(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; Sfx.play("tuer")
func buch_zu() -> void:
	stand = "spiel"; Sfx.play("klick")
	if not hand(): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
## Am Rechner: alle Werkzeuge und Stoffe auf einen Blick, mit freier Maus
func wahl_auf() -> void: stand = "kiste"; hd.los(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; Sfx.play("tuer", -6)
func wahl_zu() -> void: buch_zu()
func mat_wahl(d: int) -> void:
	var L := vorrat(); if L.is_empty(): return
	mat = L[wrapi(L.find(mat) + d, 0, L.size())]; hud.stoff_t = 0.0; fo._key = ""; Sfx.play("klick", -6)
func vorrat() -> Array: var L := lager.keys().filter(func(m: int) -> bool: return lager[m] > 0 or m == mat); L.sort(); return L
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed: hd.runter(e.index, e.position)
		else: hd.hoch(e.index)
	elif e is InputEventScreenDrag: hd.ziehe(e.index, e.position, e.relative)
	elif hand(): return
	elif e is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or "--test" in OS.get_cmdline_user_args(): if stand == "spiel": sp.schaue(e.screen_relative * .0024 * [.7, 1.0, 1.4][einst.blick])
	elif e is InputEventMouseButton:
		if stand == "spiel" and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or "--test" in OS.get_cmdline_user_args()):
			match e.button_index:
				MOUSE_BUTTON_LEFT: spruehen = e.pressed
				MOUSE_BUTTON_RIGHT: saugen = e.pressed
				MOUSE_BUTTON_WHEEL_UP: if e.pressed: _rad(1, e.shift_pressed)
				MOUSE_BUTTON_WHEEL_DOWN: if e.pressed: _rad(-1, e.shift_pressed)
				MOUSE_BUTTON_WHEEL_RIGHT: if e.pressed: _rad(1, true)      # Umschalt und Rad kommt im Browser als waagerechtes Rad an
				MOUSE_BUTTON_WHEEL_LEFT: if e.pressed: _rad(-1, true)
		elif e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			if not hud.tippe(e.position) and stand == "spiel": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventKey and e.pressed and stand == "spiel" and _feintaste(e): return
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_SPACE: hopp()
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7: if stand == "spiel": form_wahl(e.physical_keycode - KEY_1)
			KEY_Q:
				if stand == "spiel": wahl_auf()
				elif stand == "kiste": wahl_zu()
			KEY_T: if stand == "spiel": mat_wahl(-1 if e.shift_pressed else 1)
			KEY_C: if stand == "spiel": fein()
			KEY_X: if stand == "spiel": moebel_wechsel(-1 if e.shift_pressed else 1)
			KEY_E:
				if stand == "misch": mische_zu()
				elif _nah: mische_auf()
			KEY_ESCAPE, KEY_TAB:
				if stand == "misch": mische_zu()
				elif stand == "kiste": wahl_zu()
				elif stand == "buch": buch_zu()
				elif stand == "spiel": buch_auf()
			KEY_F: if stand == "spiel": steig()
			KEY_Z, KEY_Y: if stand == "spiel": zurueck()
			KEY_M: Sfx.toggle()
## Mausrad: die nächste Form, beim Drücken und im Feinbau die Maße, mit Umschalt immer die Größe
func _rad(d: int, um: bool) -> void:
	var L := fo.regler().filter(func(k: String) -> bool: return k in ["l", "r", "h", "w"])
	if L.is_empty() and fo.fest: fo.stell("d", d); return
	if L.is_empty() or not (fo.fest or fo.start != null or um): variante(-d); return
	if fo.fest: fo.stell(L[1] if um and L.size() > 1 else L[0], d)
	elif fo.start != null: fo.stell("h" if "h" in L and not fo.form() in Former.HOCHZIEH else "r" if "r" in L else L[-1], d)
	else: fo.stell("r" if "r" in L else L[-1], d)
## Pfeile schieben, mit Umschalt heben und drehen. R dreht immer
func _feintaste(e: InputEventKey) -> bool:
	if e.physical_keycode == KEY_R: fo.stell("d", -1 if e.shift_pressed else 1); return true
	if fo.fest.is_empty(): return false
	var L := fo.regler(); var k: Array = {KEY_LEFT: ["d" if e.shift_pressed or not "x" in L else "x", -1], KEY_RIGHT: ["d" if e.shift_pressed or not "x" in L else "x", 1], KEY_UP: ["v" if e.shift_pressed or not "z" in L else "z", 1], KEY_DOWN: ["v" if e.shift_pressed or not "z" in L else "z", -1], KEY_PAGEUP: ["v", 1], KEY_PAGEDOWN: ["v", -1], KEY_X: ["w", -1 if e.shift_pressed else 1], KEY_ENTER: ["ja", 0]}.get(e.physical_keycode, [])
	if k.is_empty(): return false
	if k[0] == "ja": spruehen = true
	elif k[0] in L: fo.stell(k[0], k[1])
	return true
