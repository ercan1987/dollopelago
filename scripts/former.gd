class_name Former
extends Node3D
## Die Werkzeugwaffe: sieben Gruppen mit 41 Funktionen. Zeigt immer die echte Form an der echten Stelle, bevor etwas entsteht.
## Zielen ergibt eine Haltung (Ort, Größe, Richtung), daraus rechnet _planen Vorschau, Kosten und Bauaufträge. Der Feinbau ändert nur die Haltung
enum {MALEN, PUNKT, LINIE, FUSS, LOCH, BOHR, PINSEL, DING, MOEBEL}
## Sieben feste Gruppen, am Handy die Reihe unten, am Rechner die Tasten 1 bis 7. Die erste muss mit dem Strang anfangen
const WAFFEN := [
	["kneten", "Kneten", ["strang", "heben", "senken", "ebnen", "glaetten", "graben", "tunnel"]],
	["haus", "Haus", ["kuppel_tuer", "kuppel", "haus", "zelt", "turm", "wendel"]],
	["formen", "Formen", ["saeule", "pilz", "kegel", "kugel", "schale", "platte"]],
	["wand", "Wand", ["wand", "bogenwand", "ring", "zinnen", "tor", "zaun"]],
	["weg", "Weg", ["bruecke", "treppe", "rampe", "weg", "roehre", "rutsche"]],
	["aendern", "Ändern", ["tuer", "fenster", "loch", "kappen", "faerben", "versetzen", "kopieren", "stempel", "fahrzeug"]],
	["moebel", "Möbel", ["moebel"]]]
## Welchen Kopf die Pistole dabei trägt (Spieler._kopfnetz)
const KOPF := {"strang": 0, "weg": 0, "zaun": 0, "wand": 2, "bogenwand": 2, "ring": 2, "zinnen": 2, "tor": 2, "bruecke": 3, "rampe": 3, "treppe": 3, "platte": 3, "turm": 4, "wendel": 4, "saeule": 4, "pilz": 4, "kegel": 4, "roehre": 5, "rutsche": 5, "tunnel": 5, "graben": 5, "tuer": 6, "fenster": 6, "loch": 6, "kappen": 6, "glaetten": 7, "ebnen": 7, "heben": 7, "senken": 7, "faerben": 7, "versetzen": 8, "kopieren": 8, "stempel": 8, "fahrzeug": 8, "moebel": 9}
const FUNK := {
	"strang": ["Strang", "Halten und frei in die Luft malen", MALEN], "weg": ["Straße", "Halten und eine glatte Straße ziehen", MALEN], "zaun": ["Zaun", "Halten und eine niedrige Mauer ziehen", MALEN],
	"kuppel": ["Kuppel", "Drücken, ziehen, loslassen", PUNKT], "kuppel_tuer": ["Iglu", "Drücken, ziehen, loslassen", PUNKT], "haus": ["Rundhaus", "Mit Dach, Tür und zwei Fenstern", PUNKT], "zelt": ["Zelt", "Spitzes Dach bis zum Boden, mit Eingang", PUNKT], "schale": ["Schale", "Halbe Kugel, oben offen", PUNKT], "kugel": ["Kugel", "Voll und rund", PUNKT],
	"wand": ["Wand", "Von hier bis dort ziehen, Enden rasten ein", LINIE], "bogenwand": ["Bogenwand", "Von hier bis dort ziehen, sie wölbt sich nach außen", LINIE], "ring": ["Ringmauer", "Mitte antippen und nach außen ziehen", PUNKT], "zinnen": ["Zinnenmauer", "Wie die Wand, mit runden Zinnen", LINIE], "tor": ["Torbogen", "Von Pfeiler zu Pfeiler ziehen", LINIE],
	"bruecke": ["Brücke", "Von deinen Füßen bis zum Ziel", FUSS], "rampe": ["Rampe", "Gerade von deinen Füßen bis zum Ziel", FUSS], "treppe": ["Treppe", "Stufen von deinen Füßen bis zum Ziel", FUSS], "platte": ["Platte", "Runder Boden, auch hoch in der Luft", PUNKT],
	"turm": ["Turm", "Drücken und nach oben schauen", PUNKT], "wendel": ["Wendeltreppe", "Drücken und nach oben schauen", PUNKT], "saeule": ["Säule", "Drücken und nach oben schauen", PUNKT], "pilz": ["Pilz", "Dach auf einem Stiel", PUNKT], "kegel": ["Kegel", "Spitzer Berg, gut als Dach", PUNKT],
	"roehre": ["Röhre", "Von deinen Füßen bis zum Ziel, auch durch Berge", FUSS], "rutsche": ["Rutsche", "Halbe Röhre bis zum Ziel. Aus Seife geht es ab", FUSS], "tunnel": ["Tunnel", "Bohrt sich durch den Berg", BOHR], "graben": ["Graben", "Von hier bis dort ausheben", LINIE],
	"tuer": ["Tür", "Schneidet einen Durchgang in jede Wand", LOCH], "fenster": ["Fenster", "Schneidet ein rundes Fenster", LOCH], "loch": ["Loch", "Beißt eine Kugel heraus", LOCH], "kappen": ["Kappen", "Schneidet alles über dem Ring ab", LOCH],
	"glaetten": ["Glätten", "Macht Beulen weich", PINSEL], "ebnen": ["Ebnen", "Macht alles so hoch wie die erste Stelle", PINSEL], "heben": ["Heben", "Zieht den Boden hoch", PINSEL], "senken": ["Senken", "Drückt den Boden ein", PINSEL], "faerben": ["Umfärben", "Macht Gebautes und Boden zum gewählten Stoff", PINSEL],
	"versetzen": ["Versetzen", "Bauwerk aufnehmen und woanders hinstellen", DING], "kopieren": ["Kopieren", "Bauwerk antippen oder einen Kreis ziehen", DING], "stempel": ["Einfügen", "Stellt eine Kopie hin", DING], "fahrzeug": ["Räder", "Macht aus Gebautem ein Fahrzeug", DING],
	"moebel": ["Möbel", "Stellt Möbel aus dem gewählten Stoff auf", MOEBEL]}
## Maße: Grundwert, kleinster, größter, Schritt. r: Radius oder halbe Breite, h: Höhe, w: Wölbung
const MASS := {
	"strang": {"r": [.5, .35, 1.25, .1]}, "weg": {"r": [1.1, .6, 2.6, .2]}, "zaun": {"h": [1.1, .6, 3.0, .2]},
	"kuppel": {"r": [2.6, 1.8, 6.0, .2], "h": [1.0, .5, 1.8, .1]}, "kuppel_tuer": {"r": [2.6, 1.8, 6.0, .2], "h": [1.0, .6, 1.8, .1]}, "haus": {"r": [2.8, 2.0, 5.4, .2], "h": [2.4, 1.8, 6.0, .2]}, "zelt": {"r": [2.8, 1.8, 5.4, .2], "h": [4.0, 2.4, 9.0, .2]}, "schale": {"r": [2.0, 1.0, 5.0, .2]}, "kugel": {"r": [1.2, .5, 3.6, .1]},
	"wand": {"h": [2.2, .8, 8.0, .2]}, "bogenwand": {"h": [2.2, .8, 8.0, .2], "w": [.6, .2, 1.7, .1]}, "ring": {"r": [4.2, 2.4, 9.0, .2], "h": [2.2, .8, 8.0, .2]}, "zinnen": {"h": [2.6, 1.2, 8.0, .2]}, "tor": {"h": [3.2, 1.8, 9.0, .2]},
	"bruecke": {"r": [.95, .6, 2.6, .1]}, "rampe": {"r": [.95, .6, 2.6, .1]}, "treppe": {"r": [1.0, .6, 2.6, .1]}, "platte": {"r": [2.0, 1.2, 6.0, .2]},
	"turm": {"h": [6.0, 2.6, 11.4, .4]}, "wendel": {"h": [5.0, 2.4, 11.4, .4]}, "saeule": {"h": [3.0, .8, 11.4, .2], "r": [.5, .4, 1.6, .1]}, "pilz": {"r": [2.4, 1.2, 5.0, .2], "h": [2.8, 1.2, 9.0, .2]}, "kegel": {"r": [2.0, .8, 5.0, .2], "h": [3.4, 1.0, 9.0, .2]},
	"roehre": {"r": [1.6, 1.2, 2.8, .1]}, "rutsche": {"r": [1.1, .8, 2.2, .1]}, "tunnel": {"r": [1.4, 1.1, 3.0, .1]}, "graben": {"r": [.9, .5, 2.6, .1]},
	"tuer": {"r": [.85, .55, 2.2, .1], "h": [2.1, 1.4, 5.0, .1]}, "fenster": {"r": [.65, .35, 2.0, .1]}, "loch": {"r": [1.0, .4, 3.4, .1]}, "kappen": {"r": [3.0, 1.0, 7.0, .2]},
	"glaetten": {"r": [1.6, .8, 3.6, .2]}, "ebnen": {"r": [1.8, .8, 3.6, .2]}, "heben": {"r": [1.6, .8, 3.6, .2]}, "senken": {"r": [1.6, .8, 3.6, .2]}, "faerben": {"r": [1.0, .5, 3.6, .1]}}
const HOCHZIEH := ["turm", "wendel", "saeule"]             # Ziehen ändert die Höhe, sonst die Breite
const MITTIG := ["kuppel", "kuppel_tuer", "haus", "zelt", "turm"]      # fangen Bewohner ein
const RICHTUNG := ["kuppel_tuer", "haus", "zelt", "turm", "wendel"]    # haben eine Tür oder einen Anfang
const JE := 9.4                   # Menge je Kubikmeter
const DICK := .45                 # halbe Wandstärke
const ROT := Color("ff4d3d")
const WEG := Color("ff9a7a")      # hier verschwindet etwas
const HELL := Color("fff6ec")
const GELB := Color("ffc53d")
var g: Spiel
var w: Welt
var netz := MeshInstance3D.new()
var rahm := MeshInstance3D.new()
var mat := ShaderMaterial.new()
var rmat := ShaderMaterial.new()
var wahl := {}                    # Gruppe -> Nummer der Funktion
var mass := {}                    # Funktion -> eingestellte Maße
var dreh := 0.0                   # von Hand dazugedreht
var enden: Array[Vector3] = []    # Wandenden, an denen die nächste Wand einrastet
var plan := {}                    # was beim Loslassen entsteht
var start: Variant = null
var text := ""                    # steht unter dem Fadenkreuz
var ok := true
var fein := false                 # Feinbau: nach dem Loslassen bleibt die Vorschau stehen und lässt sich einstellen
var fest := {}                    # die festgesetzte Haltung
var last := {}                    # was der Greifer gerade trägt
var _halt_ := {}                  # Haltung im letzten Bild
var _zog := false
var _erst := Vector3.ZERO
var _erst_r := Vector3.ZERO
var _neig := 0.0
var _key := ""
var _netze := {}
var _ruhe := 0.0
var _ruhe_r := Vector3.ZERO
var _gesetzt := 0
var _da := 1.0                    # beim Laufen tritt die Vorschau zurück, im Stehen ist sie ganz da
var _los_ := true                 # Taste war seit dem letzten Bau oben

func bau(spiel: Spiel) -> void:
	g = spiel; w = g.w
	for e: Array in [[netz, mat], [rahm, rmat]]: e[1].shader = load("res://shaders/geist.gdshader"); e[0].material_override = e[1]; e[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; e[0].visible = false; e[0].custom_aabb = AABB(Vector3.ONE * -40, Vector3.ONE * 80); add_child(e[0])
	rmat.set_shader_parameter("farbe", HELL); mat.render_priority = 1; rmat.render_priority = 2
	var k := Bau.new(); k.box(Vector3.ZERO, Vector3(.9, .9, .9), Color.WHITE, .36, 4); _netze.wand = k.mesh()
	var P := [[1.0, -.25]]; for i in 13: P.append([cos(i * PI / 24), sin(i * PI / 24)])
	_netze.kuppel = _dreh(P); _netze.turm = _dreh([[2.7, -.4], [2.7, .4]]); _netze.roehre = _dreh([[1.0, -.5], [1.0, .5]]); _netze.platte = _dreh([[0, -.76], [.93, -.76], [.98, -.6], [1.0, -.38], [.98, -.16], [.93, 0], [0, 0]])
	k = Bau.new(); k.ball(Vector3.ZERO, Vector3.ONE, Color.WHITE, 18); _netze.ball = k.mesh()
	_netze.bruecke = _balken(); _netze.ring = _ringnetz()
	for i in 3: var b := MeshInstance3D.new(); b.mesh = _netze.ball; b.material_override = g.sp.kugel.material_override; b.scale = Vector3.ONE * .16; b.visible = false; b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(b); _blasen.append({"n": b, "t": 1.0, "d": 1.0, "a": Vector3.ZERO, "b": Vector3.ZERO})

# ---------- Vorschaunetze ----------
static func _aus_streifen(v: PackedVector3Array, n: PackedVector3Array, u: PackedVector2Array, breite: int) -> ArrayMesh:
	var ix := PackedInt32Array()
	for j in v.size() / breite - 1: for i in breite - 1: var a := j * breite + i; ix.append_array([a, a + 1, a + breite, a + 1, a + breite + 1, a + breite])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = v; A[Mesh.ARRAY_NORMAL] = n; A[Mesh.ARRAY_TEX_UV] = u; A[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m
## Brücke: runder Querschnitt, der Länge nach unterteilt, damit sie sich im Shader biegen kann. Breite 1 m, der Rest über dehn
static func _balken() -> ArrayMesh:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array()
	for j in 17:
		for i in 25: var a := TAU * i / 24; var c := Vector2(cos(a), sin(a)); var q := Vector2(signf(c.x) * .05 + c.x * .38, c.y * .38 - .08); v.append(Vector3(q.x, q.y, j / 16.0 - .5)); n.append(Vector3(c.x, c.y, 0)); u.append(Vector2.ZERO)
	return _aus_streifen(v, n, u, 25)
static func _ringnetz() -> ArrayMesh:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array()
	for j in 49:
		var b := TAU * j / 48; var d := Vector2(cos(b), sin(b))
		for i in 13: var a := TAU * i / 12; v.append(Vector3(d.x * cos(a) * .45, sin(a) * .45, d.y * cos(a) * .45)); n.append(Vector3(d.x * cos(a), sin(a), d.y * cos(a))); u.append(d)
	return _aus_streifen(v, n, u, 13)
static func _rahmen(halb: float, hoch: float, rund: bool) -> ArrayMesh:
	var P: Array[Vector2] = []
	if rund:
		for i in 29: P.append(Vector2(cos(TAU * i / 28), sin(TAU * i / 28)) * halb)
	else:
		P = [Vector2(-halb, 0), Vector2(halb, 0)]
		for i in 15: P.append(Vector2(cos(PI * i / 14) * halb, hoch - halb + sin(PI * i / 14) * halb))
		P.append(Vector2(-halb, 0))
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array()
	for p in P: for q: Array in [[1.0, -.5], [1.1, -.5], [1.1, .5], [1.0, .5], [1.0, -.5]]: var o := Vector2(p.x * q[0], (p.y - hoch * .5) * q[0] + hoch * .5 if not rund else p.y * q[0]); v.append(Vector3(o.x, o.y, q[1])); n.append(Vector3(p.x, p.y, 0).normalized()); u.append(Vector2.ZERO)
	return _aus_streifen(v, n, u, 5)
static func _dreh(P: Array, seg := 36) -> ArrayMesh: var k := Bau.new(); k.lathe(Vector3.ZERO, P, Color.WHITE, seg); return k.mesh()
## Zieht einen Querschnitt an einer Linie entlang. seit: feste Querrichtung, sonst waagerecht quer zur Linie
static func _zug(P: PackedVector3Array, Q: PackedVector2Array, seit := Vector3.ZERO) -> ArrayMesh:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var m := Q.size()
	for j in P.size():
		var t := (P[mini(j + 1, P.size() - 1)] - P[maxi(j - 1, 0)]).normalized(); var x := seit if seit != Vector3.ZERO else Vector3.UP.cross(t).normalized(); var o := t.cross(x)
		for i in m: var e := Q[(i + 1) % (m - 1)] - Q[(i - 1 + m - 1) % (m - 1)]; var q := Vector2(e.y, -e.x).normalized(); v.append(P[j] + x * Q[i].x + o * Q[i].y); n.append(x * q.x + o * q.y); u.append(Vector2.ZERO)
	return _aus_streifen(v, n, u, m)
static func _kreis(r: float, von := 0.0, bis := TAU, m := 17) -> PackedVector2Array:
	var o := PackedVector2Array(); for i in m: var a := lerpf(von, bis, i / (m - 1.0)); o.append(Vector2(cos(a), sin(a)) * r)
	return o
## Netz zu einem Schlüssel, einmal gebaut und dann wiederverwendet
func _nz(k: String, mach: Callable) -> Mesh:
	if not _netze.has(k):
		if _netze.size() > 90: for a: String in _netze.keys(): if ":" in a: _netze.erase(a)
		_netze[k] = mach.call()
	return _netze[k]

# ---------- Auswahl ----------
func waffe() -> Array: return WAFFEN[g.form]
func kopf() -> int: return KOPF.get(form(), 1)
func arten() -> Array: return WAFFEN[g.form][2]
func form() -> String: var L := arten(); return L[wahl.get(g.form, 0) % L.size()]
func funk_in(i: int) -> String: return WAFFEN[i][2][wahl.get(i, 0) % WAFFEN[i][2].size()]
func art() -> int: return FUNK[form()][2]
func name_() -> String: return FUNK[form()][0]
func info_() -> String: return FUNK[form()][1] if not g.hand() else info_hand()
## Dasselbe für die Finger
const HANDINFO := {"strang": "Sprühen halten und umschauen", "stempel": "Tipp an, wo die Kopie stehen soll", "loch": "Tipp an, was weg soll", "kappen": "Tipp an, ab wo es weg soll", "graben": "Tipp an, wo gegraben wird, dann zieh an den Enden", "versetzen": "Tipp dein Bauwerk an", "kopieren": "Tipp dein Bauwerk an", "fahrzeug": "Tipp dein Bauwerk an, dann rollt es"}
func info_hand(f := form()) -> String:
	if HANDINFO.has(f): return HANDINFO[f]
	return {MALEN: "Ziehen halten und umschauen", PUNKT: "Tipp an, wo es stehen soll", LINIE: "Tipp an, wo es stehen soll, dann zieh an den Enden", FUSS: "Tipp an, bis wohin es gehen soll", LOCH: "Tipp auf eine Wand", BOHR: "Tipp auf einen Berg", PINSEL: "Finger drauflegen und wischen", MOEBEL: "Tipp an, wo es stehen soll"}[FUNK[f][2]]
## Stellt den Aufsatz und die Funktion ein. Rückgabe: gibt es sie?
func waehle(id: String) -> bool:
	for i in WAFFEN.size():
		var j: int = WAFFEN[i][2].find(id)
		if j >= 0: aus(); g.form = i; wahl[i] = j; dreh = 0.0; return true
	return false
func aus() -> void: netz.visible = false; rahm.visible = false; text = ""; start = null; plan = {}; fest = {}; _key = ""; _zog = false
func masz(f: String, k: String) -> float: return mass.get(f, {}).get(k, MASS[f][k][0])
func _setz(f: String, k: String, x: float) -> float:
	var M: Array = MASS[f][k]; x = clampf(snappedf(x, .05), M[1], M[2]); if not mass.has(f): mass[f] = {}
	mass[f][k] = x; return x
## Welche Regler es für diese Funktion gibt, die wichtigsten zuerst
func regler() -> Array:
	var f := form(); var M: Dictionary = MASS.get(f, {}); var L := []
	match art():
		PUNKT:
			if f in HOCHZIEH: L.append("h")
			if M.has("r"): L.append("r")
			if M.has("h") and not f in HOCHZIEH: L.append("h")
			L.append("v"); if f in RICHTUNG: L.append("d")
			L.append_array(["x", "z"])
		LINIE: L = ["l"]; L.append_array(M.keys()); if not M.has("w"): L.append("v")
		FUSS, BOHR: L = ["l", "r", "v", "d"]
		LOCH: L = ["r"]; if M.has("h"): L.append("h")
		DING, MOEBEL: L = ["d", "v"]
		MALEN, PINSEL: L = M.keys()
	match art():
		LINIE: L.append_array(["d", "x", "z"])
		LOCH: L.append_array(["v", "x"]); if f in ["loch", "kappen"]: L.append("z")
		DING, MOEBEL: L.append_array(["x", "z"])
	return L
## Maß, das man ohne Feinbau neben der Beschriftung ändern kann
func hauptmasz() -> String:
	for k: String in regler(): if k == "r" or k == "h": return k
	return ""
func vorgabe() -> String: var k := hauptmasz(); return "" if k == "" else _m(masz(form(), k) * (2 if k == "r" else 1))
const REGLER := {"r": "Breite", "h": "Höhe", "l": "Länge", "w": "Bauch", "v": "Ebene", "d": "Drehen", "x": "Seite", "z": "Tiefe"}
## Ein Regler um eine Stufe. Im Feinbau ändert er das festgesetzte Stück, sonst die Vorgabe für das nächste
func stell(k: String, d: int) -> void:
	var f := form(); var p := fest; var M: Dictionary = MASS.get(f, {})
	if M.has(k):
		var x := _setz(f, k, (p[k] if p.has(k) else masz(f, k)) + d * M[k][3])
		if p: p[k] = x
	elif k == "d":
		var st := PI / 2 if art() == DING else PI / 8 if art() == MOEBEL else PI / 12
		if p.is_empty(): dreh = wrapf(dreh + d * st, -PI, PI)
		elif p.has("b"): var m: Vector3 = p.a if art() in [FUSS, BOHR] else (p.a + p.b) * .5; p.b = m + (p.b - m).rotated(Vector3.UP, d * st); p.a = m + (p.a - m).rotated(Vector3.UP, d * st)
		else: p.d = wrapf(p.get("d", 0.0) + d * st, -PI, PI)
	elif p.is_empty(): return
	else:
		match k:
			"v": p.v = clampf(p.get("v", 0.0) + d * .2, -4, 12)
			"l":
				var e: Vector3 = p.b - p.a; var l := e.length(); var n := clampf(l + d * .4, 1.2, 15.0); var q := e / l * (n - l)
				if art() in [FUSS, BOHR]: p.b += q
				else: p.a -= q * .5; p.b += q * .5
			"x", "z":
				var r := g.sp.blick(); r = Vector3(r.x, 0, r.z).normalized(); if k == "x": r = r.cross(Vector3.UP)
				if art() == LOCH and f != "kappen" and f != "loch": var n: Vector3 = p.n; r = Vector3(-n.z, 0, n.x) * (1.0 if Vector3(-n.z, 0, n.x).dot(r) > 0 else -1.0)
				for e: String in ["a", "b"]:
					if not p.has(e): continue
					var q: Vector3 = p[e] + r * d * .2; if art() in [PUNKT, LINIE, DING, MOEBEL]: q.y = _grund(q.x, q.z, q.y - .6)
					p[e] = q
	_key = ""; Sfx.play("klick", -12, 1.0 + d * .12)

# ---------- Zielen ----------
## Wo der Blick die waagerechte Ebene durch y trifft, höchstens 16 m weit
func _ebene(a: Vector3, r: Vector3, y: float) -> Vector3:
	var l := 16.0; if r.y < -.02 and a.y > y: l = minf(l, (y - a.y) / r.y)
	var q := a + r * l; q.y = y; return q
## Erst ab drei Grad gilt es als Ziehen, ein zittriger Tipp bleibt ein Tipp
func _gezogen(q: Vector3, r: Vector3, ab := .55) -> void: if q.distance_to(_erst) > ab and r.dot(_erst_r) < .9987: _zog = true
## Solange man nicht zieht, gilt die letzte Größe. Danach folgt der Rand dem Fadenkreuz
func _ziehr(f: String, a: Vector3, r: Vector3) -> float:
	if start == null: return masz(f, "r")
	var q := _ebene(a, r, start.y); _gezogen(q, r)
	if _zog and _versetzt: _setz(f, "r", snappedf(_r0 + Vector2(q.x - a.x, q.z - a.z).length() - Vector2(_erst.x - a.x, _erst.z - a.z).length(), .2))
	elif _zog: _setz(f, "r", snappedf(Vector2(q.x - start.x, q.z - start.z).length(), .2))
	return masz(f, "r")
func _ziehh(f: String, a: Vector3, r: Vector3) -> float:
	if start == null: return masz(f, "h")
	if absf(g.sp.neig - _neig) > .06: _zog = true
	if _zog: _setz(f, "h", snappedf(a.y + r.y / maxf(.15, Vector2(r.x, r.z).length()) * maxf(1.6, Vector2(start.x - a.x, start.z - a.z).length()) - start.y, .2))
	return masz(f, "h")
func _grund(x: float, z: float, y: float) -> float: var h: Variant = w.strahl(Vector3(x, y + 1.8, z), Vector3.DOWN, 8.0); return h.y if h != null else maxf(y - 5.0, Welt.WASSER - 2.0)
func _magnet(p: Vector3, weit := 1.15) -> Variant:
	var o: Variant = null; for e in enden: if e.distance_to(p) < weit and w.abstand(e + Vector3(0, .6, 0)) < .35 and (o == null or e.distance_to(p) < o.distance_to(p)): o = e
	return o
static func _raste(d: Vector3) -> Vector3: return _vek(snappedf(atan2(d.x, d.z), PI / 12))
static func _vek(d: float) -> Vector3: return Vector3(sin(d), 0, cos(d))
func _menge() -> int: return g.lager.get(g.mat, 0) if not Spiel.werk else 99999

# ---------- Jedes Bild ----------
func schritt(dt: float, a: Vector3, r: Vector3) -> void:
	var f := form(); var ar := art(); var halt := g.spruehen; _da = lerpf(_da, .3 if not halt and fest.is_empty() and last.is_empty() and Vector2(g.sp.v.x, g.sp.v.z).length() > 1.2 else 1.0, 1 - exp(-dt * 7)); ok = true; text = ""; netz.visible = false; rahm.visible = false; g.ring(Vector3.ZERO, 0, Color.WHITE, 0)
	if fest: _feinbau(f); return
	if not halt: _los_ = true
	if not halt and start != null:
		if fein and plan.has("jobs") and _halt_: fest = _halt_.duplicate(); _fest_da()
		else: _los(f)
		start = null; _zog = false; _key = ""; _ruhe = 1.6; _ruhe_r = r; return
	if halt or _ruhe_r.dot(r) < .9965: _ruhe = 0.0      # frisch Gebautes erst einmal zeigen, die nächste Vorschau kommt mit der nächsten Bewegung
	_ruhe -= dt; if _ruhe > 0: return
	if g.hand() and fein and not halt and last.is_empty() and not ar in [MALEN, PINSEL] and (ar != DING or f == "stempel"): plan = {}; _halt_ = {}; return      # am Handy zeigt erst der Finger, wo es hinkommt
	match ar:
		MALEN:
			if f == "strang": _strang(dt, a, r, halt)
			else: _band(f, dt, a, r, halt)
		PINSEL: _kneten(f, dt, a, r, halt)
		_: _setzen(f, ar, a, r, halt)
func _setzen(f: String, ar: int, a: Vector3, r: Vector3, halt: bool) -> void:
	if f == "stempel" and g.vorlagen.is_empty(): text = "Kopiere zuerst ein Bauwerk"; ok = false; return
	var z: Variant = g.ziel if g.ziel != null else g._unten(a, r)
	if z == null and halt and g.hand() and g.hd.zeig == null and not ar in [LOCH, BOHR]: z = g.hd.voraus()      # in den Himmel geschaut: einfach vor die Füße
	var sofort := ar == MOEBEL or f == "stempel" or f == "versetzen"
	if halt and sofort and not _los_: halt = false
	if halt and start == null and not sofort:
		if ar == FUSS: start = g._fuss(r)
		elif z == null or ar in [LOCH, BOHR] and g.ziel == null: ok = false; text = ("Ziel auf den Boden" if not ar in [LOCH, BOHR] else "Ziel auf eine Wand oder den Boden") if not g.hand() else "Zu weit weg oder Himmel: tipp auf den Boden"; return
		else:
			start = _fang(f, z); _gefangen = start != z; _versetzt = false
			if ar == PUNKT and not _gefangen and _halt_.has("a") and plan.has("jobs") and _halt_.a.distance_to(z) > .3: start = _halt_.a; _versetzt = true      # genau dort, wo die Vorschau stand
			if ar == PUNKT and MASS[f].has("r"): _r0 = masz(f, "r")
		_erst = _ebene(a, r, start.y); _erst_r = r; _neig = g.sp.neig; _zog = false; g.sp.ruck = .3; Sfx.play("plopp", -14, 1.6)
	if halt: g.sp.ruck = maxf(g.sp.ruck, .1 + sin(g.t * 40) * .03)
	var p := _ziele(f, ar, z, a, r)
	if p.is_empty() or p.has("nein"): text = p.get("nein", "" if z != null or ar == MOEBEL else "Weiter unten zielen" if not g.hand() else ""); ok = z != null and not p.has("nein"); plan = {}; _halt_ = {}; return
	var k := _planen(f, p); _halt_ = p; plan = k; ok = k.get("ok", true); text = k.get("t", ""); _zeige(k, halt)
	if halt and sofort:
		_los_ = false; g.sp.ruck = .3
		if fein and (f != "versetzen" or last): fest = p.duplicate(); _fest_da()
		else: _los(f)
func _fang(f: String, z: Vector3) -> Vector3:
	if f in MITTIG: z = g._mitte(z)
	if f == "turm": z.y = maxf(z.y, Welt.WASSER + .25)
	if f in ["ring", "kuppel", "kuppel_tuer"] and g.nacht_.nah(z, 3.2 if f == "ring" else 1.8): return g.nacht_.ort
	return z
func _zeige(k: Dictionary, halt: bool) -> void:
	var c := Color(Welt.FARBE[g.mat]).lightened(.12) if k.get("ok", true) else ROT; if k.has("farbe") and ok: c = k.farbe
	if k.has("netz"):
		netz.visible = true; netz.mesh = _netze[k.netz] if k.netz is String else k.netz; netz.global_transform = k.tf; mat.set_shader_parameter("farbe", c); mat.set_shader_parameter("stark", (1.0 if halt else .9) * _da)
		for n: String in ["dehn", "ring", "bogen", "dick"]: mat.set_shader_parameter(n, k.get(n, Vector3.ZERO if n == "dehn" else 0.0))
	if k.has("tuer"): rahm.visible = true; rahm.mesh = _nz("t:%.2f:%.2f" % [k.tuerm[0], k.tuerm[1]], _rahmen.bind(k.tuerm[0], k.tuerm[1], k.tuerm[1] <= 0)); rahm.global_transform = k.tuer
	if k.has("kreis"): g.ring(k.kreis[0], k.kreis[1], c, (.9 if halt else .75) * _da)

# ---------- Feinbau ----------
func _fest_da() -> void: g.brumm(25); Sfx.play("plopp", -8, .7); g.hud.fein_t = 0.0; _los_ = false
func _feinbau(f: String) -> void:
	if not g.spruehen: _los_ = true
	var k := _planen(f, fest); plan = k; ok = k.get("ok", true); text = k.get("t", ""); _zeige(k, true)
	if not g.spruehen or not _los_: return
	g.spruehen = false; g.sp.ruck = .3; _halt_ = fest
	if ok: fest = {}; _ruhe = 1.6; _ruhe_r = g.sp.blick()
	_los(f)
## Rechte Taste oder „Weg“: nichts bauen
func verwirf() -> void: aus(); _ruhe = .5; Sfx.play("klick", -4, .7); if last: _zuruecklegen()

## Loslassen: genau das bauen, was zu sehen war
func _los(f: String) -> void:
	if plan.is_empty(): return
	if not plan.get("ok", true): g.hud.sage(plan.get("grund", plan.t)); Sfx.play("nein", -6); return
	match f:
		"kopieren": g._kopiere(_halt_.a, _halt_.r, plan.get("ding"))
		"fahrzeug": g._raeder_dran(_halt_.a, _halt_.r, plan.get("ding"))
		"stempel": g._stempel(plan.p, plan.viertel)
		"versetzen": _greife() if last.is_empty() else _lege()
		"moebel": g._moebel_ab(_halt_.a + Vector3(0, _halt_.get("v", 0.0), 0), _halt_.d)
		_:
			if not plan.has("jobs"): return
			var m: Vector3 = plan.get("mitte", _halt_.a); var warte := _schuss(m); var J: Array = plan.jobs; J[0].warte = warte; g.jobs.append_array(J); g.brumm(30)
			if plan.get("k", 0) > 0:      # bezahlt wird genau der Preis, der dastand
				if not Spiel.werk: g.lager[g.mat] = maxi(0, _menge() - int(plan.k))
				for j: Dictionary in J: j.bezahlt = true
			for e: Vector3 in plan.get("enden", []): if _magnet(e, .2) == null: enden.append(e)
			while enden.size() > 80: enden.pop_front()
			_gesetzt += 1
			if _gesetzt == 3 and not fein and not g.hand() and not g.einst.get("tipp_fein", false): g.einst.tipp_fein = true; g.hud.sage("Tipp: Mit C stellst du es vor dem Bauen genau ein")
			if f == "turm": g._letzter_turm = {"m": plan.jobs_m, "t": plan.zur}
	plan = {}
## Ein Klecks fliegt aus der Mündung zur Stelle, dort wächst die Form. Rückgabe: Flugzeit
var _blasen: Array = []
var _bi := 0
func _schuss(ziel: Vector3) -> float:
	var b: Dictionary = _blasen[_bi]; _bi = (_bi + 1) % _blasen.size(); b.a = g.sp.muendung.global_position; b.b = ziel; b.t = 0.0; b.d = clampf(b.a.distance_to(ziel) / 42.0, .1, .34); b.n.visible = true; b.m = g.mat; Sfx.play("schuss", -5, randf_range(.92, 1.08)); g.sp.ruck = .8
	for i in 8: g.funke(b.a, (ziel - b.a).normalized() * randf_range(3, 7) + Vector3(randf() - .5, randf() - .5, randf() - .5) * 2.5, g.mat, .35)
	return b.d
func _process(dt: float) -> void:
	for b: Dictionary in _blasen:
		if not b.n.visible: continue
		b.t += dt; var k := minf(1, b.t / b.d); b.n.global_position = (b.a as Vector3).lerp(b.b, k) + Vector3(0, sin(k * PI) * .5, 0); b.n.scale = Vector3.ONE * lerpf(.12, .34, k)
		if k >= 1:
			b.n.visible = false; Sfx.play("kuppel", -3)
			for i in 12: var a := randf() * TAU; g.funke(b.b, Vector3(cos(a) * 3, randf_range(1, 4), sin(a) * 3), b.m, .5)

# ---------- Haltung aus dem Blick ----------
func _ziele(f: String, ar: int, z: Variant, a: Vector3, r: Vector3) -> Dictionary:
	match ar:
		PUNKT:
			if z == null and start == null: return {}
			var c: Vector3 = start if start != null else _fang(f, z); var p := {"a": c, "v": 0.0, "d": dreh}; var M: Dictionary = MASS[f]
			if f in HOCHZIEH:
				p.h = _ziehh(f, a, r); if M.has("r"): p.r = masz(f, "r")
				while p.h > M.h[1] and kosten(f, p) > _menge(): p.h -= .2; p.mehr = true
			else:
				p.r = _ziehr(f, a, r); if M.has("h"): p.h = masz(f, "h")
				while p.r > M.r[1] and kosten(f, p) > _menge(): p.r -= .2; p.mehr = true
			if not _gefangen if start != null else c == z: p.a = _platz(f, c, p.get("r", 2.7), a, r); p.um = _um; c = p.a
			if f in RICHTUNG: p.d = _ausgang(c, p.get("r", 2.7)) + dreh
			return p
		LINIE: return _linie(f, z, a, r)
		FUSS:
			var s: Vector3 = start if start != null else g._fuss(r); var e := _bis(s, a, r); var l := Vector2(e.x - s.x, e.z - s.z).length()
			if l < 1.5: return {"nein": "Weiter weg zielen"}
			if f == "treppe" and e.y - s.y < 1.0: e.y = s.y + l * .6      # ohne hohes Ziel geht es einfach nach oben
			return {"a": s, "b": e, "r": masz(f, "r"), "v": 0.0}
		BOHR:
			if g.ziel == null and start == null: return {}
			var d := r; if absf(d.y) < .4: d.y = 0.0
			d = d.normalized(); var s: Vector3 = start if start != null else g.ziel; var R := masz(f, "r")
			var b := _grund(s.x - d.x * .9, s.z - d.z * .9, s.y - 1.0) + R * .72 + .05; if s.y - b < 2.2 and s.y - b > -R and d.y > -.5: s.y = b
			var l := 6.0; var i := .6      # bis zur anderen Seite, wenn sie nah genug ist
			while i < 15.0:
				if w.abstand(s + d * i) > .45 and w.abstand(s + d * (i + .8)) > .45: l = i + 1.0; break
				i += .4
			return {"a": s - d * .5, "b": s + d * l, "r": R, "v": 0.0}
		LOCH:
			if g.ziel == null and start == null: return {}
			var p: Vector3 = start if start != null else g.ziel; var n := w.normale(p); var o := {"a": p, "r": _ziehr(f, a, r) if f in ["loch", "kappen"] else masz(f, "r"), "v": 0.0, "n": n}
			if MASS[f].has("h"): o.h = masz(f, "h")
			if f in ["tuer", "fenster"]:
				if absf(n.y) > .85 or Vector2(n.x, n.z).length() < .25: return {"nein": "Ziel auf eine Wand" if not g.hand() else "Tipp auf eine Wand"}
				o.n = Vector3(n.x, 0, n.z).normalized()
			return o
		DING:
			if f == "stempel" or f == "versetzen" and last:
				if z == null: return {}
				var ge: float = (last.g if last else g.vorlagen[clampi(g.vorlage_i, 1, g.vorlagen.size()) - 1].g) * Welt.V * .5; var ab := Vector2(z.x - a.x, z.z - a.z).length(); var mi: Vector3 = g._mitte(z, 3.6) if f == "stempel" else z
				if mi == z and ab < ge and absf(z.y - g.sp.position.y) < 3: var v := Vector3(r.x, 0, r.z).normalized() * ge; mi = Vector3(a.x + v.x, _grund(a.x + v.x, a.z + v.z, z.y), a.z + v.z)      # vor den Spieler, nicht auf ihn
				return {"a": mi, "d": g._viertel() * PI / 2 + dreh, "v": 0.0}
			if f == "versetzen": return {"a": z, "r": 0.0} if z != null and not _ding(8, 24).is_empty() else {"nein": "Ziel auf etwas Gebautes"}
			if z == null and start == null: return {}
			var c: Vector3 = start if start != null else z; if start != null: _gezogen(_ebene(a, r, start.y), r, .8)
			var R := 2.2; if _zog: var q := _ebene(a, r, c.y); R = clampf(Vector2(q.x - c.x, q.z - c.z).length(), 1.3, 3.4 if f == "fahrzeug" else 6.5)
			return {"a": c, "r": R, "frei": _zog}
		MOEBEL:
			if z == null or a.distance_to(z) > 7.5: return {}
			return {"a": z, "d": g._md() + dreh, "v": 0.0}
	return {}
## Nie in den eigenen Körper bauen: Was den Spieler treffen würde, rückt vor ihn. Hohles direkt vor den Füßen entsteht um ihn herum
var _um := false
var _gefangen := false            # der Anfang sitzt auf einem Bewohner oder dem Urklecks
var _versetzt := false
var _r0 := 1.0
func _platz(f: String, c: Vector3, r: float, a: Vector3, blick: Vector3) -> Vector3:
	_um = false; if f == "platte": return c
	var P := g.sp.position; var R := {"turm": 2.9, "wendel": 2.5, "saeule": r * 1.5 + .2, "kugel": r}.get(f, r + .45) as float; var d := Vector2(c.x - P.x, c.z - P.z).length(); var hohl := f in ["kuppel", "kuppel_tuer", "haus", "zelt", "ring"]
	if absf(c.y - P.y) > 3.0 or d > R + .8: return c
	if hohl and d < R - 1.0:
		_um = true; if start != null and d > .2: return c
		return Vector3(P.x, _grund(P.x, P.z, P.y), P.z)
	var v := (Vector3(blick.x, 0, blick.z) if start == null or d < .3 else Vector3(c.x - P.x, 0, c.z - P.z)).normalized() * (R + .8); return Vector3(P.x + v.x, _grund(P.x + v.x, P.z + v.z, c.y), P.z + v.z)
## Antippen: ein Stück quer zum Blick. Ziehen: von hier bis dort, in 15-Grad-Schritten, mit Magnet an anderen Wandenden
func _linie(f: String, z: Variant, a: Vector3, r: Vector3) -> Dictionary:
	var A := Vector3.ZERO; var B := Vector3.ZERO; var rast := false; var mag := f != "graben" and f != "tor"
	if start != null:
		var q: Vector3 = g.ziel if g.ziel != null else _ebene(a, r, start.y); _gezogen(q, r, .7)
		if _zog:
			var m: Variant = _magnet(start) if mag else null; A = m if m != null else start; m = _magnet(q) if mag else null
			if m != null and m.distance_to(A) > 1.2: B = m; rast = true
			else: var d := q - A; d.y = 0; B = A + _raste(d) * clampf(snappedf(d.length(), .4), 1.6, 14.0)
	if not _zog:
		if z == null and start == null: return {}
		var c: Vector3 = start if start != null else z; var ab := Vector2(c.x - a.x, c.z - a.z).length(); if ab < 1.7 and f != "graben": c += Vector3(r.x, 0, r.z).normalized() * (1.7 - ab)
		var d := _raste(Vector3(r.z, 0, -r.x)).rotated(Vector3.UP, dreh); if f == "graben": d = _raste(Vector3(r.x, 0, r.z)).rotated(Vector3.UP, dreh)
		var hl := 2.4 if f == "bogenwand" else 1.6; A = c - d * hl; B = c + d * hl
		if mag: for e: Array in [[A, 1], [B, 0]]: var m: Variant = _magnet(e[0], 1.3); if m != null: var v: Vector3 = m - e[0]; A += v; B += v; rast = true; break
	var o := {"a": A, "b": B, "v": 0.0, "rast": rast, "y": (start if start != null else z).y}
	for k: String in MASS[f]: o[k] = masz(f, k)
	if f == "bogenwand": var n := Vector3(B.z - A.z, 0, A.x - B.x); if n.dot(r) < 0: o.a = B; o.b = A      # wölbt sich immer vom Spieler weg
	return o
func _bis(s: Vector3, a: Vector3, r: Vector3) -> Vector3:
	var z: Variant = w.strahl(a, r, 20.0); var e: Vector3 = z if z != null else a + r * 9
	if z == null and r.y < 0: var l := (Welt.WASSER + .5 - a.y) / r.y; if l < 20: e = a + r * l
	var h: Variant = _magnet(e); if h != null: e = h
	return s + (e - s).limit_length(15)
## Die Tür zeigt zum Spieler, weicht aber einem Hang aus. Rückgabe: Richtung als Winkel
var _aus_k := ""
var _aus_d := 0.0
func _ausgang(c: Vector3, R: float) -> float:
	var z := _raste(g.sp.position - c); var s := "%s%.1f%s" % [c.snappedf(.1), R, z]; if s == _aus_k: return _aus_d
	var best := z; var bk := 99.0
	for i in 13:
		var d := z.rotated(Vector3.UP, ((i + 1) / 2) * (1 if i % 2 else -1) * PI / 12); var k := ((i + 1) / 2) * .12
		for e: float in [.7, 2.2]: k += absf(_grund(c.x + d.x * (R + e), c.z + d.z * (R + e), c.y + 1.0) - c.y) * (.8 if e < 1 else .5)
		var v := Vector3(c.x, 0, c.z) + d * (R + .8); v.y = maxf(c.y, _grund(v.x, v.z, c.y)) + 1.0; if w.strahl(v, d, 2.4) != null: k += 2.0      # da steht schon etwas
		if k < bk: bk = k; best = d
	_aus_k = s; _aus_d = atan2(best.x, best.z); return _aus_d

# ---------- Pläne: Vorschau, Kosten und Aufträge aus einer Haltung ----------
## Grobe Menge für alles, was sich ohne Gelände ausrechnen lässt
func kosten(f: String, p: Dictionary) -> int:
	var r: float = p.get("r", 1.0); var h: float = p.get("h", 1.0)
	match f:
		"kuppel", "kuppel_tuer": return int((44 * r * r + 14 * r) * pow((1 + 2 * pow(h, 1.6)) / 3, .625))
		"haus": return int(TAU * r * .9 * (h + .4) * JE + 34 * (r + .5) * (r + .5))
		"zelt": return int(PI * r * sqrt(r * r + h * h) * .74 * JE + 12 * r)
		"schale": return int(46 * r * r)
		"kugel": return int(4.19 * pow(r, 3) * JE * .9)
		"platte": return int(14 * r * r)
		"turm": return int(140 * h)
		"wendel": return int(38 * h + 10)
		"saeule": return int(PI * (r + .08) * (r + .08) * h * JE + 44 * r * r + 12)
		"pilz": return int(2.1 * r * r * minf(r * .62, 2.4) * JE + PI * pow(.3 + r * .14, 2) * h * JE)
		"kegel": return int(PI * r * r * h / 3 * JE * 1.2 + 8)
	return 0
func _planen(f: String, p: Dictionary) -> Dictionary:
	var key := "%s%s%d" % [f, p, g.mat]; if key == _key and plan.has("jobs"): return _teuer(_neu(plan), plan.k) if plan.k > 0 else plan
	_key = key; var c: Vector3 = p.a + Vector3(0, p.get("v", 0.0), 0); var r: float = p.get("r", 1.0); var h: float = p.get("h", 1.0); var di := _vek(p.get("d", 0.0)); var ko := kosten(f, p); var o := {"mitte": c}
	match f:
		"kuppel", "kuppel_tuer":
			o.jobs = [g._job("kuppel", c, c + Vector3(0, h * Welt.V if absf(h - 1) > .02 else 0.0, 0), .37, r)]; o.netz = "kuppel"; o.tf = Transform3D(Basis.from_scale(Vector3(r + .37, r * h + .37, r + .37)), c); o.kreis = [c, -(r + .37)]; o.t = "%s breit, %s hoch" % [_m(r * 2), _m(r * h)]
			if f == "kuppel_tuer": _tuer_rein(o, c, di, r, minf(2.1, r * h * .82), 1.35)
		"haus":
			var S := r * 1.2 + .56; var cy := h - sqrt(S * S - (r + .48) * (r + .48)); o.jobs = [g._job("haus", c, c + Vector3(r, 0, 0), DICK, h)]; o.kreis = [c, -(r + .45)]; o.t = "%s breit" % _m(r * 2)
			var P := [[r + .45, -.3], [r + .45, h - .3]]; var w0 := asin(clampf((h - .28 - cy) / (S + .4), -1, 1)); for i in 11: var q := lerpf(w0, PI / 2, i / 10.0); P.append([cos(q) * (S + .4), cy + sin(q) * (S + .4)])
			o.netz = _nz("h:%.1f:%.1f" % [r, h], _dreh.bind(P)); o.tf = Transform3D(Basis.IDENTITY, c); _tuer_rein(o, c, di, r, minf(2.1, h - .2), 1.1)
			if h > 1.9: for s: float in [-1.0, 1.0]: var q := di.rotated(Vector3.UP, s * PI / 2); o.jobs.append(_loch(c + q * r + Vector3(0, minf(1.45, h - .75), 0), -q, .5, 0.0, 1.1))
		"zelt":
			o.jobs = [g._job("zelt", c, c + Vector3(r, 0, 0), .37, h)]; o.kreis = [c, -(r + .3)]; o.t = "%s breit, %s hoch" % [_m(r * 2), _m(h)]; var e := .37 * sqrt(1 + r * r / (h * h)) * h / r; var x := e * r / h
			o.netz = _nz("z:%.1f:%.1f" % [r, h], _dreh.bind([[r + x, 0], [x * .5 + .1, h - .1], [0, h + e * .7]])); o.tf = Transform3D(Basis.IDENTITY, c); var th := minf(2.0, h * .62); _tuer_rein(o, c, di, r - th * r / h * .5, th, th * r / h * .5 + .9, minf(.85, r * .32))
		"schale":
			var m := c + Vector3(0, r + .1, 0); o.jobs = [g._job("schale", m, m, .37, r)]; o.t = "%s breit" % _m(r * 2); o.kreis = [c, -(r + .37)]; var P := []
			for i in 11: var q := lerpf(-PI / 2, 0, i / 10.0); P.append([cos(q) * (r + .37), sin(q) * (r + .37)])
			for i in 11: var q := lerpf(0, -PI / 2, i / 10.0); P.append([cos(q) * (r - .37), sin(q) * (r - .37)])
			o.netz = _nz("s:%.1f" % r, _dreh.bind(P)); o.tf = Transform3D(Basis.IDENTITY, m)
		"kugel": var m := c + Vector3(0, r * .8, 0); o.jobs = [g._job("strang", m, m, r, 0)]; o.netz = "ball"; o.tf = Transform3D(Basis.from_scale(Vector3.ONE * r), m); o.t = "%s breit" % _m(r * 2); o.kreis = [c, -r]
		"platte": c.y += .3; o.jobs = [g._job("platte", c, c, .38, r)]; o.netz = "platte"; o.tf = Transform3D(Basis.from_scale(Vector3(r, 1, r)), c); o.t = "%s breit" % _m(r * 2); if p.get("v", 0.0) < .3: o.kreis = [c, -r]
		"turm":
			var j := g._job("turm", c, c + di * 3, .37, h); j.b.y = j.a.y; var q := c + di * 2.35; o.jobs = [j]; o.jobs_m = c; o.zur = di; o.netz = "turm"; o.dehn = Vector3(0, (h + 1.0) * .5 - .4, 0); o.tf = Transform3D(Basis.IDENTITY, c + Vector3(0, (h + 1.0) * .5, 0)); o.kreis = [c, -2.7]; o.tuerm = [.85, 2.1]; o.tuer = _tuertf(Vector3(q.x, c.y + .1, q.z), di); o.t = "%s hoch" % _m(h)
		"wendel": var j := g._job("wendel", c, c + di * 3, .37, h); j.b.y = j.a.y; o.jobs = [j]; o.netz = _nz("w:%.1f" % h, _wendelnetz.bind(h)); o.tf = Transform3D(Basis(Vector3.UP, atan2(di.x, di.z) - PI / 2), c); o.kreis = [c, -2.3]; o.t = "%s hoch" % _m(h)
		"saeule":
			var u := Vector3.UP; o.jobs = [g._job("strang", c - u * .3, c + u * h, r, 0), g._job("platte", c + u * .3, c + u * .3, .38, r * 1.5 + .2), g._job("platte", c + u * (h + .2), c + u * (h + .2), .38, r * 1.5 + .2)]; var k := r * 1.5 + .2
			o.netz = _nz("a:%.1f:%.1f" % [r, h], _dreh.bind([[k, -.2], [k, .2], [k - .1, .3], [r, .4], [r, h - .5], [k - .1, h - .4], [k, h - .2], [k - .05, h + .15], [0, h + .2]])); o.tf = Transform3D(Basis.IDENTITY, c); o.t = "%s hoch" % _m(h)
		"pilz":
			var s := .3 + r * .14; var u := Vector3(0, h, 0); var hh := minf(r * .62, 2.4); o.jobs = [g._job("strang", c - Vector3(0, .3, 0), c + u, s, 0), g._job("hut", c + u - Vector3(0, .2, 0), c + u - Vector3(-r, .2, 0), .37, hh)]
			var P := [[s, -.2], [s, h - .2], [r, h - .2]]; for i in 9: var q := (i + 1) / 9.0 * PI / 2; P.append([cos(q) * r, h - .2 + sin(q) * hh])
			o.netz = _nz("p:%.1f:%.1f" % [r, h], _dreh.bind(P)); o.tf = Transform3D(Basis.IDENTITY, c); o.t = "%s breit, %s hoch" % [_m(r * 2), _m(h + hh)]; o.kreis = [c, -r]
		"kegel": o.jobs = [g._job("kegel", c, c + Vector3(r, 0, 0), .37, h)]; o.netz = _nz("k:%.1f:%.1f" % [r, h], _dreh.bind([[r + .24, -.3], [r + .24, 0], [.12, h + .1], [0, h + .2]])); o.tf = Transform3D(Basis.IDENTITY, c); o.t = "%s breit, %s hoch" % [_m(r * 2), _m(h)]; o.kreis = [c, -(r + .2)]
		"ring", "bogenwand": return _bogenmauer(f, p)
		"wand", "zinnen": return _mauer(f, p)
		"tor":
			var A: Vector3 = p.a; var B: Vector3 = p.b; var y: float = minf(_grund(A.x, A.z, p.y), _grund(B.x, B.z, p.y)) + p.v; A.y = y; B.y = y; var d := B - A; var l := d.length(); d /= l; var hs := maxf(.4, h - l * .5); var P := PackedVector3Array([Vector3(-l / 2, 0, 0)])
			for i in 17: var q := PI - PI * i / 16; P.append(Vector3(cos(q) * l / 2, hs + sin(q) * l / 2, 0))
			P.append(Vector3(l / 2, 0, 0)); o.mitte = (A + B) * .5; o.jobs = [g._job("tor", A, B, .5, hs + l / 2)]; o.netz = _nz("b:%.1f:%.1f" % [l, h], _zug.bind(P, _kreis(.5, 0, TAU, 13), Vector3.BACK)); o.tf = Transform3D(Basis(d, Vector3.UP, d.cross(Vector3.UP)), (A + B) * .5); o.t = "%s breit, %s hoch" % [_m(l), _m(hs + l / 2)]; ko = int((hs * 2 + PI * l * .5 + 1.4) * .785 * JE)
		"bruecke", "rampe", "treppe":
			var s: Vector3 = p.a; var e: Vector3 = p.b + Vector3(0, .1 + p.v, 0); var d := e - s; var l := Vector2(d.x, d.z).length(); var x := Vector3(d.z, 0, -d.x).normalized(); o.mitte = s.lerp(e, .5); o.kreis = [e, -r]; o.t = _m(l) + (", %s hoch" % _m(d.y) if absf(d.y) > .8 else "")
			if f != "treppe": o.jobs = [g._job(f, s, e, .38, r)]; o.netz = "bruecke"; o.dehn = Vector3(r - .2, 0, 0); o.bogen = .13 * l if f == "bruecke" else 0.0; o.tf = Transform3D(Basis(x, Vector3.UP, d), (s + e) * .5); ko = int(17 * l * (r + .3) / 1.25)
			else:
				var n := maxi(1, roundi(absf(d.y) / Welt.V)); var Q := PackedVector2Array([Vector2(0, -1.0)])      # Umriss von der Seite, dann quer gezogen
				for i in n: for q: float in [i, i + 1]: Q.append(Vector2(l * q / n, d.y * (i + (1 if d.y > 0 else 0)) / n))
				Q.append_array([Vector2(l, d.y - 1.0), Vector2(0, -1.0)]); o.jobs = [g._job("treppe", s, e, .37, r)]; o.netz = _nz("e:%.1f:%.1f:%.1f" % [l, d.y, r], _zug.bind(PackedVector3Array([Vector3(0, 0, -r), Vector3(0, 0, r)]), Q, Vector3.RIGHT)); var v := Vector3(d.x, 0, d.z) / l
				o.tf = Transform3D(Basis(v, Vector3.UP, v.cross(Vector3.UP)), s) * Transform3D(Basis(Vector3.RIGHT, Vector3.UP, Vector3.BACK), Vector3.ZERO); ko = int(l * r * 2 * .95 * JE); if absf(d.y) > l * 1.15: o.t += ", sehr steil"
		"roehre":
			var A: Vector3 = p.a + Vector3(0, r - .35, 0); var B: Vector3 = p.b + Vector3(0, r - .5 + p.v, 0); var d := B - A; var n := d.normalized(); var x := n.cross(Vector3.UP).normalized() if absf(n.y) < .98 else Vector3.RIGHT; var j := g._job("roehre", A, B, .37, r); j.pflanzen = [p.a, p.b]
			o.mitte = (A + B) * .5; o.jobs = [j]; o.netz = "roehre"; o.tf = Transform3D(Basis(x * (r + .37), d, x.cross(n) * (r + .37)), (A + B) * .5); o.t = _m(d.length()); ko = int(52 * d.length() * r / 1.58)
		"rutsche":
			var A: Vector3 = p.a + Vector3(0, r - .1, 0); var B: Vector3 = p.b + Vector3(0, r - .1 + p.v, 0); var l := A.distance_to(B); var Q := _kreis(r + .37, -PI, 0, 13); Q.append_array(_kreis(r - .37, 0, -PI, 13)); Q.append(Q[0]); var j := g._job("rutsche", A, B, .37, r); j.pflanzen = [p.a, p.b]
			o.mitte = (A + B) * .5; o.jobs = [j]; o.netz = _nz("u:%.1f" % r, _zug.bind(PackedVector3Array([Vector3(0, 0, -.5), Vector3(0, 0, .5)]), Q)); var d := (B - A) / l; var x := Vector3.UP.cross(d).normalized(); o.tf = Transform3D(Basis(x, d.cross(x), B - A), (A + B) * .5); o.t = _m(l); ko = int(18 * r * l)
		"tunnel":
			var A: Vector3 = p.a; var B: Vector3 = p.b + Vector3(0, p.v, 0); var l := A.distance_to(B); var Q := _kreis(r, -.8, PI + .8, 21); Q.append(Q[0]); var d := (B - A) / l; var x := Vector3.UP.cross(d).normalized() if absf(d.y) < .98 else Vector3.RIGHT
			o.jobs = [g._job("tunnel", A, B, .37, r)]; o.netz = _nz("n:%.1f" % r, _zug.bind(PackedVector3Array([Vector3(0, 0, -.5), Vector3(0, 0, .5)]), Q)); o.tf = Transform3D(Basis(x, d.cross(x), B - A), (A + B) * .5); o.t = "%s lang" % _m(l); o.farbe = WEG
		"graben":
			var A: Vector3 = p.a; var B: Vector3 = p.b; A.y = _grund(A.x, A.z, p.y) - r * .25 + p.v; B.y = _grund(B.x, B.z, p.y) - r * .25 + p.v; var l := A.distance_to(B); var d := (B - A) / l; var x := Vector3.UP.cross(d).normalized()
			o.mitte = (A + B) * .5; o.jobs = [g._job("strang", A, B, r, 0)]; o.netz = "roehre"; o.tf = Transform3D(Basis(x * r, B - A, x.cross(d) * r), (A + B) * .5); o.t = "%s lang" % _m(l); o.farbe = WEG
		"tuer", "fenster":
			var n: Vector3 = p.n; var q := c
			if f == "tuer" and p.v == 0:      # unten bündig mit dem tieferen Boden, drinnen oder draußen
				var b := _grund(q.x + n.x * .8, q.z + n.z * .8, q.y - 1.0); var i: Variant = w.strahl(q - n * 1.5 + Vector3(0, .3, 0), Vector3.DOWN, 4.0); if i != null and w.abstand(q - n * 1.5 + Vector3(0, .3, 0)) > .1: b = minf(b, i.y + .3)
				q.y = b + .06 if q.y - b < 3.2 else q.y - 1.0
			o.jobs = [_loch(q - n * .35, -n, r, h if f == "tuer" else 0.0, 1.35 if f == "tuer" else 1.2)]; o.tuer = _tuertf(q + n * .06, n); o.tuerm = [r, h if f == "tuer" else 0.0]; o.t = "%s breit" % _m(r * 2); ko = 0
		"loch": o.jobs = [g._job("strang", c, c, r, 0)]; o.netz = "ball"; o.tf = Transform3D(Basis.from_scale(Vector3.ONE * r), c); o.farbe = WEG; o.t = "%s breit" % _m(r * 2)
		"kappen": o.jobs = [g._job("zylinder", c, c, r, 9.0)]; o.netz = _nz("c:%.1f" % r, _dreh.bind([[0, 0], [r, 0], [r, 1.6]])); o.tf = Transform3D(Basis.IDENTITY, c); o.farbe = WEG; o.t = "Alles darüber weg, %s breit" % _m(r * 2)
		"moebel": var A: Array = Moebel.ARTEN[g.moebel_i]; o.t = str(A[1]); o.netz = Moebel.bau(A[0]); o.tf = Transform3D(Basis(Vector3.UP, p.d), c); ko = 20
		"stempel", "versetzen", "kopieren", "fahrzeug": return _dingplan(f, p, c)
	if f in ["tunnel", "graben", "loch", "kappen"]:
		for j: Dictionary in o.jobs: j.weg = true
		o.k = 0; if _trifft(o.jobs[0]): o.ok = false; o.t = "Da steht jemand"
		return o
	if ko <= 0: o.k = 0; return o
	if p.get("um", false): o.t += "   um dich herum"
	if p.get("mehr", false): o.t += "   mehr %s für größer" % Welt.NAME[g.mat]
	return _teuer(o, ko)
func _tuer_rein(o: Dictionary, c: Vector3, d: Vector3, R: float, hoch: float, tief: float, halb := .85) -> void:
	var p := c + d * R; p.y = clampf(_grund(p.x + d.x * .7, p.z + d.z * .7, c.y), c.y - 1.2, c.y + .3) + .06; halb = minf(halb, hoch * .5); o.jobs.append(_loch(p, -d, halb, hoch, tief)); o.tuer = _tuertf(p + d * .1, d); o.tuerm = [halb, hoch]
## Würde der Schnitt einem Bewohner oder dem Urklecks den Boden nehmen?
func _trifft(j: Dictionary) -> bool:
	var P: Array[Vector3] = []; for x in g.leute: P.append(x.position)
	if g.nacht_.visible: P.append(g.nacht_.ort)
	for q in P: if Welt.form(j.f, (q - Vector3(0, .3, 0) - Welt.O) / Welt.V, j.a, j.b, j.r, j.h) * Welt.V < (.8 if q != g.nacht_.ort else g.nacht_.radius()): return true
	return false
## Kosten eintragen und absagen, wenn der Stoff nicht reicht. Halbe Formen gibt es nicht
func _teuer(o: Dictionary, k: int) -> Dictionary:
	o.k = k; o.ok = _menge() >= k; if not o.ok: o.grund = "Dafür fehlen noch %d %s" % [k - _menge(), Welt.NAME[g.mat]]; o.t += "   es fehlen %d" % (k - _menge())
	return o
static func _neu(p: Dictionary) -> Dictionary: var o := p.duplicate(); o.t = (o.t as String).get_slice("   es fehlen", 0); return o
static func _m(x: float) -> String: return ("%.1f m" % x).replace(".", ",")
static func _tuertf(p: Vector3, d: Vector3) -> Transform3D: return Transform3D(Basis(Vector3(d.z, 0, -d.x), Vector3.UP, d), p)
func _loch(p: Vector3, d: Vector3, halb: float, hoch: float, tief: float) -> Dictionary: return {"f": "loch", "p": p, "d": d, "r": halb, "h": hoch, "t": tief}
func _schnitt(j: Dictionary) -> void:
	var o := w.schneide(j.p, j.d, j.r, j.h if j.h > 0 else j.r * 2, j.t, j.h <= 0); g.nimm(o)
	for i in 18: g.funke(j.p + Vector3(randf_range(-.6, .6), randf_range(.2, 1.6), randf_range(-.6, .6)), Vector3(randf_range(-2, 2), randf_range(1, 3), randf_range(-2, 2)), o.keys()[0] if o else g.mat, .7)
## Gerade Wand, mit oder ohne Zinnen: folgt dem Gelände, unten bündig, oben gerade
func _mauer(f: String, p: Dictionary) -> Dictionary:
	var A: Vector3 = p.a; var B: Vector3 = p.b; var l := Vector2(B.x - A.x, B.z - A.z).length(); var n := clampi(ceili(l / .9), 2, 16); var H: Array[float] = []; var ym: float = p.y
	for i in n + 1: var q := A.lerp(B, i / float(n)); H.append(_grund(q.x, q.z, ym)); ym = lerpf(ym, H[-1], .5)
	var ya := H[0]; var yb := H[-1]; if absf(ya - yb) < .7: ya = maxf(ya, yb); yb = ya
	var tief := 0.0; var auf := 0.0; var su := 0.0
	for i in n + 1: var y := lerpf(ya, yb, i / float(n)); tief = maxf(tief, y - H[i]); auf = maxf(auf, H[i] - y); su += y - H[i]
	tief = minf(tief, 6.0); ya += p.v; yb += p.v; if p.v > .3: tief = 0.0; su = 0.0; auf = 0.0      # eine Etage höher: schwebend ansetzen
	var hoch: float = p.h + maxf(0, auf - .5); A.y = ya - tief; B.y = yb - tief; var ges := tief + hoch; var d := B - A; var dn := Vector3(d.x, 0, d.z) / l; var m := (A + B) * .5 + Vector3(0, ges * .5 - .1, 0); var ko := int((l + .8) * DICK * 2 * (hoch + maxf(0, su / (n + 1))) * JE); var o := {"mitte": m, "t": "%s lang, %s hoch" % [_m(l), _m(p.h)] + ("   eingerastet" if p.rast else ""), "jobs": [g._job(f, A, B, DICK, ges)], "enden": [Vector3(A.x, ya, A.z), Vector3(B.x, yb, B.z)]}
	if f == "wand": o.netz = "wand"; o.dehn = Vector3(0, ges * .5 - .35, l * .5)
	else:
		var z := maxi(1, roundi(l / 1.76)); ko += (z + 1) * 6
		o.netz = _nz("i:%.1f:%.1f" % [l, ges], func() -> Mesh:
			var k := Bau.new(); k.box(Vector3.ZERO, Vector3(.9, ges + .2, l + .9), Color.WHITE, .36, 4)
			for i in z + 1: k.ball(Vector3(0, ges * .5 + .3, l * (i / float(z) - .5)), Vector3.ONE * .61, Color.WHITE, 12)
			return k.mesh())
	o.tf = Transform3D(Basis(Vector3(dn.z, 0, -dn.x), Vector3.UP, Vector3(dn.x, (yb - ya) / l, dn.z)), m); return _teuer(o, ko)
## Mauer im Kreis oder Bogen, oben überall gleich hoch
func _bogenmauer(f: String, p: Dictionary) -> Dictionary:
	var c: Vector3 = p.a; var R: float = p.get("r", 1.0); var halb := PI; var ri := 0.0; var y0: float = c.y; var enden_: Array[Vector3] = []
	if f == "bogenwand":
		var A: Vector3 = p.a; var B: Vector3 = p.b; var l := Vector2(B.x - A.x, B.z - A.z).length(); var s: float = p.w * l * .5; R = (l * l * .25 + s * s) / (2 * s); halb = asin(clampf(l * .5 / R, 0, 1)); if s > l * .5: halb = PI - halb
		var n := Vector3(B.z - A.z, 0, A.x - B.x) / l; c = (A + B) * .5 + n * (s - R); ri = atan2(n.z, n.x); y0 = p.y
	var lo := 99.0; var hi := -99.0; var su := 0.0; var m := 16
	for i in m: var a := ri + (TAU * i / m if halb >= PI else lerpf(-halb, halb, i / (m - 1.0))); var h := _grund(c.x + cos(a) * R, c.z + sin(a) * R, y0 + 1.0); lo = minf(lo, h); hi = maxf(hi, h); su += h / m; if halb < PI and i in [0, m - 1]: enden_.append(Vector3(c.x + cos(a) * R, h, c.z + sin(a) * R))
	lo = maxf(lo, hi - 5.0); var top: float = maxf(su + p.h, hi + minf(1.2, p.h)) + p.v; var fu := Vector3(c.x, lo - .4 + p.v, c.z); if p.v > .3: fu.y = su + p.v
	var ges: float = top - fu.y; var ko := int(2 * halb * R * DICK * 2 * (top - su - (p.v if p.v > .3 else 0.0)) * JE); var o := {"mitte": Vector3(c.x + cos(ri) * R, su + 1, c.z + sin(ri) * R) if halb < PI else c, "jobs": []}
	if halb >= PI: o.t = "%s breit, %s hoch" % [_m(R * 2), _m(p.h)]; o.jobs = [g._job("ring", fu, fu + Vector3(R, 0, 0), DICK, ges)]; o.netz = "ring"; o.ring = R; o.dehn = Vector3(0, ges * .5 - .45, 0); o.tf = Transform3D(Basis.IDENTITY, fu + Vector3(0, ges * .5, 0)); o.kreis = [c, -R]
	else:
		var A := (fu - Welt.O) / Welt.V; var b := Vector3(R / Welt.V, halb, ri); var k := Welt.rahmen("bogenwand", A, b, DICK / Welt.V, ges / Welt.V)
		o.t = "%s lang, %s hoch" % [_m(2 * halb * R), _m(p.h)] + ("   eingerastet" if p.rast else ""); o.enden = enden_; o.jobs = [{"f": "bogenwand", "a": A, "b": b, "r": DICK / Welt.V, "h": ges / Welt.V, "m": g.mat, "y": floori(k.position.y), "y1": ceili(k.end.y), "p": o.mitte}]
		o.netz = _nz("o:%.2f:%.2f:%.1f" % [R, halb, ges], func() -> Mesh:
			var P := PackedVector3Array(); for i in 25: var a := lerpf(-halb, halb, i / 24.0); P.append(Vector3(cos(a) * R, 0, sin(a) * R))
			var e: float = ges * .5; return _zug(P, PackedVector2Array([Vector2(.45, -e), Vector2(.45, e - .3), Vector2(.3, e), Vector2(-.3, e), Vector2(-.45, e - .3), Vector2(-.45, -e), Vector2(.45, -e)])))
		o.tf = Transform3D(Basis(Vector3.UP, -ri), fu + Vector3(0, ges * .5, 0))
	return _teuer(o, ko)
static func _wendelnetz(h: float) -> Mesh:
	var k := Bau.new(); k.lathe(Vector3.ZERO, [[.38, -.3], [.38, h + .3], [.2, h + .4], [0, h + .4]], Color.WHITE, 14); var st := Welt.STEIG * Welt.V; var n := ceili(h / st * 20); var b := k.v.size()
	for i in n + 1: var y := h * i / n; var a := y / st * TAU; var d := Vector3(cos(a), 0, sin(a)); for q: Array in [[.38, .36], [2.32, .36], [2.32, -.36], [.38, -.36]]: k._add(d * q[0] + Vector3(0, y + q[1], 0), Vector3(0, signf(q[1]), 0) + d * .3, Color.WHITE)
	for i in n: for j in 4: var a := b + i * 4 + j; var e := b + i * 4 + (j + 1) % 4; k.ix.append_array([a, e, a + 4, e, e + 4, a + 4])
	return k.mesh()

# ---------- Greifer ----------
var _dz := {}                     # das Bauwerk im Fadenkreuz
var _dt := 0.0
var _nl := {}                     # Hülle des Bauwerks in Arbeit
## Das ganze Bauwerk, auf das man zielt. Wird gemerkt, solange man darauf bleibt
func _ding(mind: int, weit: int) -> Dictionary:
	if g.ziel == null or g.jobs.size(): return {}
	var q := Vector3i(((g.ziel - Welt.O) / Welt.V).round()); var s := "%s%d%d" % [Welt.O, weit, w.wandel]
	if _dz.get("s", "") == s and _dz.has("lauf"):      # Suche läuft noch, jedes Bild ein Stück
		if _dz.lauf.has("da_"): var v: Variant = w.ding_fertig(_dz.lauf); _dz.erase("lauf"); _dz.v = v if v != null else {}
		elif w.ding_weiter(_dz.lauf, 2500): _dz.lauf.da_ = true
		return _dz.v
	if _dz.get("s", "") == s and (_dz.q == q or _dz.v.has("zellen") and _dz.v.zellen.has(q.x + q.z * Welt.N + q.y * Welt.NN)): return _dz.v
	if _dz.get("s", "") == s and (g.t < _dt or _dz.v.has("gross") and _dz.q.distance_to(q) < 8): return _dz.v
	_dt = g.t + .12; var e: Variant = w.ding_suche(g.ziel, mind, weit); _dz = {"s": s, "q": q, "v": {}}
	if e != null: _dz.lauf = e; _dz.v = {"sucht": true}
	return _dz.v
func _dingplan(f: String, p: Dictionary, c: Vector3) -> Dictionary:
	if f == "stempel" or f == "versetzen" and last:
		var e: Dictionary = last if f == "versetzen" else g.vorlagen[clampi(g.vorlage_i, 1, g.vorlagen.size()) - 1]; if not e.has("netz"): e.netz = Welt.vorschau(e)
		var q: Vector3 = ((c - Welt.O) / Welt.V).round() * Welt.V + Welt.O; var vi := posmod(roundi(p.d / (PI / 2)), 4)
		return {"t": "Absetzen" if f == "versetzen" else "Kopie %d" % clampi(g.vorlage_i, 1, g.vorlagen.size()), "netz": e.netz, "tf": Transform3D(Basis(Vector3.UP, vi * PI / 2), q), "p": q, "viertel": vi, "k": 0}
	var v := {} if p.get("frei", false) else _ding(6 if f == "fahrzeug" else 8, 9 if f == "fahrzeug" else 24); var tu: String = {"versetzen": "Aufnehmen", "kopieren": "Kopieren", "fahrzeug": "Räder dran"}[f]
	if v.has("gross"):
		if f == "versetzen": return {"ok": false, "t": "Das ist zu groß zum Tragen"}
		v = {}
	if v.has("sucht"): return {"ok": false, "t": tu, "grund": "Einen Moment", "k": 0, "farbe": GELB}
	if v:
		var o := {"t": "%s: %s aus %s" % [tu, _m((v.g - 5) * Welt.V), Welt.NAME[v.haupt]], "ding": v, "farbe": GELB, "k": 0}
		if not v.has("netz"):      # die leuchtende Hülle kommt nach, wenn sie gerechnet ist. Text und Ring stehen sofort da
			if _nl.is_empty() or not is_same(_nl.v, v):
				if _nl and _nl.e.k >= 0: Welt.netz_ab(_nl.e)
				_nl = {"v": v, "e": Welt.vorschau_langsam(v)}
			elif Welt.netz_weiter(_nl.e, 2500): v.netz = Welt.netz_fertig(_nl.e); _nl.e.k = -1
			o.kreis = [Welt.O + Vector3(v.ort) * Welt.V, -(v.g - 4) * Welt.V * .5]; return o
		return {"t": o.t, "ding": v, "netz": v.netz, "tf": Transform3D(Basis.IDENTITY, Welt.O + Vector3(v.ort) * Welt.V), "farbe": GELB, "dick": .07, "k": 0}
	return {"t": tu + ": alles im Kreis", "rad": p.r, "kreis": [c, -p.r], "farbe": GELB, "k": 0}
func _greife() -> void:
	var v: Dictionary = plan.get("ding", {}); if v.is_empty(): return
	var m := Welt.O + Vector3(v.ort) * Welt.V; var R: float = v.g * Welt.V * .5
	for x in g.leute: if x.hat_haus and Vector2(x.heim.x - m.x, x.heim.y - m.z).length() < R: g.hud.sage("Das ist das Haus von %s!" % x.name_); Sfx.play("nein", -6); return
	last = v; last.erase("zellen"); last.von = m; last.sachen = []; _dz = {}
	for e: Dictionary in g.de.moebel.duplicate():      # Möbel darin kommen mit
		var d: Vector3 = e.p - m; if Vector2(d.x, d.z).length() < R - .6 and d.y > -.5 and d.y < v.h * Welt.V: last.sachen.append([e.art, e.m, d, e.d]); e.n.queue_free(); g.de.moebel.erase(e)
	g.licht_p = g.licht_p.filter(func(q: Vector3) -> bool: return Vector2(q.x - m.x, q.z - m.z).length() > R or absf(q.y - m.y) > v.h * Welt.V + 1)
	w.entferne(v); Sfx.play("plopp", -2, .6); g.brumm(40); g.hud.sage("Aufgenommen. Such einen neuen Platz" if not g.hand() else "Aufgenommen. Schieb es an den neuen Platz")
	for i in 24: var a := randf() * TAU; g.funke(m + Vector3(cos(a) * R, .3, sin(a) * R), Vector3(cos(a), 3, sin(a)), v.haupt, .7)
func _lege() -> void:
	var n := w.stemple(last, plan.p, plan.viertel, {}, true); if n < 10: g.hud.sage("Hier ist kein Platz"); Sfx.play("nein", -6); return
	_hin(plan.p, plan.viertel); Sfx.play("kuppel", -2, .9); g.sp.ruck = .5; g.brumm(40)
func _hin(p: Vector3, vi: int) -> void:
	w.stemple(last, p, vi, {}); g.de.maehe(p, last.g * Welt.V * .5); if Welt.kann(last.haupt, Welt.LEUCHT): g.licht_p.append(p + Vector3(0, 1.6, 0))
	for e: Array in last.sachen: g._stelle(e[0], e[1], p + (e[2] as Vector3).rotated(Vector3.UP, vi * PI / 2), e[3] + vi * PI / 2)
	last = {}; _dz = {}
## Doch nicht: alles wieder dahin, wo es stand
func _zuruecklegen() -> void:
	var rand_: float = last.g * Welt.V * .5 + 2.0
	if Welt.drin(last.von, rand_): _hin(last.von, 0); g.hud.sage("Wieder zurückgestellt"); return
	var p := g.sp.position + _vek(g.sp.dreh + PI) * rand_; p.y = maxf(_grund(p.x, p.z, p.y), Welt.WASSER); _hin(p, 0); g.hud.sage("Hier abgestellt, der alte Platz ist zu weit weg")

# ---------- Kneter ----------
var _hy := 0.0
var _kt := 0.0
func _kneten(f: String, dt: float, a: Vector3, r: Vector3, halt: bool) -> void:
	var z: Variant = g.ziel
	if halt and f in ["heben", "senken"]:      # der Pinsel bleibt, wo man hinzeigt, und läuft nicht auf dem eigenen Hügel zum Spieler
		if _key != "knetet": _s0 = w.S.duplicate(); _o0 = Welt.O
		z = _vorher(a, r, 14.0); if z != null and w.normale(z).y > .4: var b: Variant = w.strahl(z + Vector3(0, 4.0, 0), Vector3.DOWN, 9.0); if b != null: z = b
	if z == null or a.distance_to(z) > 10.0: text = "Näher ran" if halt or z != null else ""; ok = z == null and not halt; return
	var R := masz(f, "r"); g.ring(z, R, Color(Welt.FARBE[g.mat]).lightened(.12) if f == "faerben" else GELB, 1.0 if halt else .7); if not halt: _key = ""; return
	if _key != "knetet": _key = "knetet"; _hy = z.y; _kt = 0
	if f != "faerben" and f != "glaetten":      # niemandem den Boden unter den Füßen verziehen
		for x in g.leute: if Vector2(z.x - x.position.x, z.z - x.position.z).length() < R + .5 and absf(z.y - x.position.y) < R + .5: ok = false; text = "Da steht jemand"; return
		if g.nacht_.nah(z, g.nacht_.radius() + R): ok = false; text = "Nicht unter dem Urklecks"; return
	g.sp.ruck = maxf(g.sp.ruck, .08 + sin(g.t * 26) * .04); _kt -= dt; if _kt > 0: return
	_kt = .06; var o := w.knete_pinsel(f, z - r * .1, R, {"glaetten": .6, "heben": .15, "senken": .15, "ebnen": .4, "faerben": 1.0}[f], _hy, g.mat); g.de.maehe(z, R * .9)
	if not Spiel.werk:
		for m: int in o.neu: if Welt.GEB[m]: g.lager[m] = maxi(0, g.lager.get(m, 0) - ceili(o.neu[m] * .6)); if g.lager[m] <= 0: g.spruehen = false; g.hud.sage(str(Welt.NAME[m]) + " ist leer")
		g.nimm(o.weg)
	for i in 2: var q := randf() * TAU; g.funke(z + Vector3(cos(q) * R * .8, .1, sin(q) * R * .8), Vector3(cos(q), 1.5, sin(q)) * .8, g.mat if f == "faerben" else maxi(1, w.stoff(z - r * -.1)), .4)

# ---------- Freihand ----------
var _stift := Vector3.ZERO
var _letzt := Vector3.ZERO
var _weit := 4.0
var _spur: Array[Vector3] = []
var _ruht := 0.0
var _voll := 1.0
func _leer() -> bool:
	if _menge() <= 0 and g.mat < 4 and g.roh() > 0: g.mat = g._meist()
	if _menge() > 0: return false
	if _key != "leer": _key = "leer"; g.hud.sage(str(Welt.NAME[g.mat]) + " ist leer. " + ("Saug etwas auf" if g.mat < 4 else "Misch neues")); Sfx.play("nein", -8)
	return true
## Der Stift folgt dem Blick leicht verzögert, so wird aus einer zittrigen Hand eine ruhige Linie. Er beginnt immer auf etwas Festem
func _strang(dt: float, a: Vector3, r: Vector3, halt: bool) -> void:
	var rad := masz("strang", "r"); var z: Variant = g.ziel; if z == null or a.distance_to(z) > 9: z = g._unten(a, r)
	if not halt:
		if z == null: return
		_key = ""; _zeige({"netz": "ball", "tf": Transform3D(Basis.from_scale(Vector3.ONE * rad), z), "kreis": [z, rad + .15]}, false); return
	if _leer(): return
	if _key != "malt":
		if z == null: ok = false; text = "Fang am Boden an"; return
		_key = "malt"; _stift = z; _letzt = z; _spur = [z]; _ruht = 0; _voll = 1.0; _weit = clampf(a.distance_to(z), 1.7, 9.0); g.jobs.append(g._job("strang", z, z, rad, 0)); return
	var soll := a + r * _weit; var tr: Variant = _durch(a, r, rad)
	if tr != null:
		var l := a.distance_to(tr); if l < _weit + 2.2 and l > 1.5: soll = tr; _weit = lerpf(_weit, l, minf(1, dt * 10))
	_stift = _stift.lerp(soll, 1 - exp(-dt * 10)); _spritz()
	_ruht += dt
	if _ruht > .3 and _voll < 1.7: _ruht = .16; _voll += .14; g.jobs.append(g._job("strang", _letzt, _letzt, rad * _voll, 0))      # stehen bleiben: der Klecks wächst
	if _stift.distance_to(_letzt) > .28: _ruht = 0; _voll = 1.0; g.jobs.append(g._job("strang", _letzt, _stift, rad, 0)); _letzt = _stift; _spur.append(_stift); if _spur.size() > 60: _spur.pop_front()
func _spritz() -> void:
	g.sp.ruck = maxf(g.sp.ruck, .12 + sin(g.t * 40) * .05); var mu := g.sp.muendung.global_position
	for i in 2: g.funke(mu, (_stift - mu) * 3.2 + Vector3(randf() - .5, randf() - .5, randf() - .5) * .6, 1000 + g.mat, .3)
## Der Blick geht durch den eigenen frischen Strang hindurch. Sonst kriecht der Stift auf sich selbst zum Spieler hin
func _durch(a: Vector3, r: Vector3, rad: float) -> Variant:
	var l := 0.0
	for i in 5:
		var h: Variant = w.strahl(a + r * l, r, 9.5 - l); if h == null: return null
		if not _spur.any(func(p: Vector3) -> bool: return p.distance_to(h) < rad + .32): return h
		l = a.distance_to(h) + .3; while l < 9.4 and w.abstand(a + r * l) < .05: l += .2
		if l >= 9.4: return null
	return null
## Weg und Zaun: der Stift läuft am Boden entlang. Gezielt wird auf die Welt vor dem Strich, sonst klettert er auf sich selbst
var _s0 := PackedByteArray()
var _o0 := Vector3.ZERO
func _vorher(a: Vector3, r: Vector3, weit: float) -> Variant:
	if _s0.is_empty() or _o0 != Welt.O: return w.strahl(a, r, weit)
	var t := w.S; w.S = _s0; var h: Variant = w.strahl(a, r, weit); w.S = t; return h
func _band(f: String, dt: float, a: Vector3, r: Vector3, halt: bool) -> void:
	var b := masz(f, "r") if f == "weg" else .4; var ho := masz("zaun", "h")
	if not halt:
		_s0 = PackedByteArray(); _key = ""; var z: Variant = g.ziel if g.ziel != null and a.distance_to(g.ziel) < 11 else g._unten(a, r); if z == null: return
		if f == "weg": _zeige({"netz": "platte", "tf": Transform3D(Basis.from_scale(Vector3(b, .5, b)), z + Vector3(0, .16, 0)), "kreis": [z, -b]}, false)
		else: _zeige({"netz": "wand", "dehn": Vector3(0, ho * .5 - .35, 0), "tf": Transform3D(Basis(Vector3.UP, g.sp.dreh), z + Vector3(0, ho * .5, 0))}, false)
		text = "%s breit" % _m(b * 2) if f == "weg" else "%s hoch" % _m(ho); return
	if _leer(): return
	if _key != "malt": _s0 = w.S.duplicate(); _o0 = Welt.O      # gepackte Felder sind Verweise
	var z: Variant = _vorher(a, r, 13.0); if z == null: z = _vorher(a + r * 6, Vector3.DOWN, 7.0)
	if z == null: if _key != "malt": ok = false; text = "Fang am Boden an"
	if z == null: return
	if _key != "malt": _key = "malt"; _stift = z; _letzt = z; g.jobs.append(_stueck(f, z, z + _vek(g.sp.dreh) * .05, b, ho)); return
	_stift = _stift.lerp(z, 1 - exp(-dt * 8)); _spritz(); var d := _stift - _letzt; d.y = 0
	if d.length() < (.7 if f == "weg" else .55): return
	var q := _letzt + d.limit_length(3.0); var y: Variant = _vorher(q + Vector3(0, 2.2, 0), Vector3.DOWN, 6.0); q.y = clampf(y.y if y != null else _letzt.y, _letzt.y - d.length() * .9, _letzt.y + d.length() * .9); q.y = maxf(q.y, Welt.WASSER + .1); g.jobs.append(_stueck(f, _letzt, q, b, ho)); _letzt = q
func _stueck(f: String, p: Vector3, q: Vector3, b: float, ho: float) -> Dictionary: return g._job("rampe", p + Vector3(0, .02, 0), q + Vector3(0, .02, 0), .38, b) if f == "weg" else g._job("wand", p - Vector3(0, .3, 0), q - Vector3(0, .3, 0), .37, ho + .3)
