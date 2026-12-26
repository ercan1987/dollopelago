class_name Former
extends Node3D
## Das Bauwerkzeug. Zeigt immer die echte Form an der echten Stelle, bevor etwas entsteht, und baut beim Loslassen genau das.
## Größen kommen vom Zielen, nicht vom Halten: drücken, ziehen, loslassen. Antippen baut das Standardstück aus der Vorschau
const ARTEN := {
	"strang": [["mittel", "Strang"], ["duenn", "Dünner Strang"], ["dick", "Dicker Strang"]],
	"kuppel": [["zu", "Kuppel"], ["tuer", "Kuppel mit Tür"]],
	"wand": [["gerade", "Wand"], ["ring", "Ringmauer"]],
	"bruecke": [["bogen", "Brücke"], ["rampe", "Rampe"], ["platte", "Platte"]],
	"oeffnung": [["tuer", "Tür"], ["fenster", "Fenster"]]}
const JE := 9.4                   # Menge je Kubikmeter
const DICK := .45                 # halbe Wandstärke
const HOCH := 2.2                 # Wandhöhe
const ROT := Color("ff4d3d")
var g: Spiel
var w: Welt
var netz := MeshInstance3D.new()
var rahm := MeshInstance3D.new()
var mat := ShaderMaterial.new()
var rmat := ShaderMaterial.new()
var wahl := {}                    # Form -> Nummer der Variante
var groesse := {"kuppel": 2.6, "turm": 6.0, "ring": 4.2, "platte": 2.0, "stempel": 2.4, "fahrzeug": 2.2}
var enden: Array[Vector3] = []    # Wandenden, an denen die nächste Wand einrastet
var plan := {}                    # was beim Loslassen entsteht
var start: Variant = null
var text := ""                    # steht unter dem Fadenkreuz
var ok := true
var _zog := false
var _erst := Vector3.ZERO
var _neig := 0.0
var _key := ""
var _stift := Vector3.ZERO
var _letzt := Vector3.ZERO
var _weit := 4.0
var _netze := {}
var _ruhe := 0.0
var _ruhe_r := Vector3.ZERO

func bau(spiel: Spiel) -> void:
	g = spiel; w = g.w
	for e: Array in [[netz, mat], [rahm, rmat]]: e[1].shader = load("res://shaders/geist.gdshader"); e[0].material_override = e[1]; e[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; e[0].visible = false; e[0].custom_aabb = AABB(Vector3.ONE * -40, Vector3.ONE * 80); add_child(e[0])
	rmat.set_shader_parameter("farbe", Color("fff6ec")); mat.render_priority = 1; rmat.render_priority = 2
	var k := Bau.new(); k.box(Vector3.ZERO, Vector3(.9, .9, .9), Color.WHITE, .36, 4); _netze.wand = k.mesh()
	var P := [[1.0, -.25]]; for i in 13: P.append([cos(i * PI / 24), sin(i * PI / 24)])
	k = Bau.new(); k.lathe(Vector3.ZERO, P, Color.WHITE, 36); _netze.kuppel = k.mesh()
	k = Bau.new(); k.lathe(Vector3.ZERO, [[2.7, -.4], [2.7, .4]], Color.WHITE, 36); _netze.turm = k.mesh()
	k = Bau.new(); k.lathe(Vector3.ZERO, [[1.0, -.5], [1.0, .5]], Color.WHITE, 28); _netze.roehre = k.mesh()
	k = Bau.new(); k.lathe(Vector3.ZERO, [[0, -.76], [.93, -.76], [.98, -.6], [1.0, -.38], [.98, -.16], [.93, 0], [0, 0]], Color.WHITE, 36); _netze.platte = k.mesh()
	k = Bau.new(); k.ball(Vector3.ZERO, Vector3.ONE, Color.WHITE, 18); _netze.ball = k.mesh()
	_netze.bruecke = _balken(); _netze.ring = _ringnetz(); _netze.tuer = _rahmen(.85, 2.1, false); _netze.fenster = _rahmen(.65, 1.3, true)

# ---------- Vorschaunetze ----------
static func _aus_streifen(v: PackedVector3Array, n: PackedVector3Array, u: PackedVector2Array, breite: int) -> ArrayMesh:
	var ix := PackedInt32Array()
	for j in v.size() / breite - 1: for i in breite - 1: var a := j * breite + i; ix.append_array([a, a + 1, a + breite, a + 1, a + breite + 1, a + breite])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = v; A[Mesh.ARRAY_NORMAL] = n; A[Mesh.ARRAY_TEX_UV] = u; A[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m
## Brücke: runder Querschnitt, der Länge nach unterteilt, damit sie sich im Shader biegen kann
static func _balken() -> ArrayMesh:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array()
	for j in 17:
		for i in 25: var a := TAU * i / 24; var c := Vector2(cos(a), sin(a)); var q := Vector2(signf(c.x) * .8 + c.x * .38, c.y * .38 - .08); v.append(Vector3(q.x, q.y, j / 16.0 - .5)); n.append(Vector3(c.x, c.y, 0)); u.append(Vector2.ZERO)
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

# ---------- Auswahl ----------
func form() -> String: return Spiel.FORMEN[g.form][0]
func arten(f: String) -> Array:
	var L: Array = ARTEN.get(f, []); return L.slice(0, 1) if f == "kuppel" and not g.au.vorbei(4) else L
func art() -> String: var L := arten(form()); return L[wahl.get(form(), 0) % L.size()][0] if L else ""
func name_() -> String: var L := arten(form()); return L[wahl.get(form(), 0) % L.size()][1] if L else Spiel.FORMEN[g.form][1]
func wechsel(d: int) -> void: var L := arten(form()); if L.size() > 1: wahl[form()] = wrapi(wahl.get(form(), 0) + d, 0, L.size()); start = null; _key = ""
func aus() -> void: netz.visible = false; rahm.visible = false; text = ""; start = null; plan = {}; _key = ""

# ---------- Zielen ----------
## Wo der Blick die waagerechte Ebene durch y trifft, höchstens 16 m weit
func _ebene(a: Vector3, r: Vector3, y: float) -> Vector3:
	var l := 16.0; if r.y < -.02 and a.y > y: l = minf(l, (y - a.y) / r.y)
	var q := a + r * l; q.y = y; return q
## Radius: solange man nicht zieht, gilt die letzte Größe. Danach folgt der Rand dem Fadenkreuz
func _zieh(n: String, lo: float, hi: float, a: Vector3, r: Vector3) -> float:
	if start == null: return clampf(groesse[n], lo, maxf(lo, hi))
	var q := _ebene(a, r, start.y); if q.distance_to(_erst) > .55: _zog = true
	if _zog: groesse[n] = clampf(snappedf(Vector2(q.x - start.x, q.z - start.z).length(), .2), lo, 99.0)
	return clampf(groesse[n], lo, maxf(lo, hi))
func _grund(x: float, z: float, y: float) -> float: var h: Variant = w.strahl(Vector3(x, y + 1.8, z), Vector3.DOWN, 8.0); return h.y if h != null else maxf(y - 5.0, Welt.WASSER - 2.0)
func _magnet(p: Vector3, weit := 1.15) -> Variant:
	var o: Variant = null; for e in enden: if e.distance_to(p) < weit and w.abstand(e + Vector3(0, .9, 0)) < .35 and (o == null or e.distance_to(p) < o.distance_to(p)): o = e
	return o
static func _raste(d: Vector3) -> Vector3: var b := snappedf(atan2(d.x, d.z), PI / 12); return Vector3(sin(b), 0, cos(b))
func _menge() -> int: return g.lager.get(g.mat, 0)

# ---------- Jedes Bild ----------
func schritt(dt: float, a: Vector3, r: Vector3) -> void:
	var f := form(); var halt := g.spruehen; ok = true; text = ""; netz.visible = false; rahm.visible = false; g.ring(Vector3.ZERO, 0, Color.WHITE, 0)
	if not halt and start != null: _los(f); start = null; _zog = false; _key = ""; _ruhe = 1.6; _ruhe_r = r; return
	if halt or _ruhe_r.dot(r) < .9965: _ruhe = 0.0      # frisch Gebautes erst einmal zeigen, die nächste Vorschau kommt mit der nächsten Bewegung
	_ruhe -= dt; if _ruhe > 0: return
	if f == "strang": _strang(dt, a, r, halt); return
	var z: Variant = g.ziel if g.ziel != null else g._unten(a, r)
	if halt and start == null:
		if f in ["bruecke", "roehre"] and art() != "platte": start = g._fuss(r)
		elif z == null: ok = false; text = "Ziel auf den Boden"; return
		else: start = _fang(f, z)
		_erst = _ebene(a, r, start.y); _neig = g.sp.neig; _zog = false; g.sp.ruck = .3; Sfx.play("plopp", -14, 1.6)
		if f == "moebel": g._moebel_ab(z)
		elif f == "stempel" and g.vorlage_i > 0: g._stempel(z)
	if halt: g.sp.ruck = maxf(g.sp.ruck, .1 + sin(g.t * 40) * .03)
	var k := _planen(f, z, a, r)
	if k.is_empty(): text = "" if z != null else "Weiter unten zielen"; ok = z != null; return
	plan = k; ok = k.get("ok", true); text = k.get("t", ""); _zeige(k, halt)
func _fang(f: String, z: Vector3) -> Vector3:
	if f == "kuppel": return g._mitte(z)
	if f == "turm": var q := g._mitte(z); q.y = maxf(q.y, Welt.WASSER + .25); return q
	if f == "wand" and art() == "ring" and g.nacht_.nah(z, 3.2): return g.nacht_.ort
	return z
func _zeige(k: Dictionary, halt: bool) -> void:
	var c := Color(Welt.FARBE[g.mat]).lightened(.12) if k.get("ok", true) else ROT; if k.has("farbe") and ok: c = k.farbe
	if k.has("netz"):
		netz.visible = true; netz.mesh = _netze[k.netz] if k.netz is String else k.netz; netz.global_transform = k.tf; mat.set_shader_parameter("farbe", c); mat.set_shader_parameter("stark", 1.0 if halt else .85)
		for n: String in ["dehn", "ring", "bogen"]: mat.set_shader_parameter(n, k.get(n, Vector3.ZERO if n == "dehn" else 0.0))
	if k.has("tuer"): rahm.visible = true; rahm.mesh = _netze[k.get("tuerart", "tuer")]; rahm.global_transform = k.tuer
	if k.has("kreis"): g.ring(k.kreis[0], k.kreis[1], c, .9 if halt else .7)

## Loslassen: genau das bauen, was zu sehen war
func _los(f: String) -> void:
	if plan.is_empty(): return
	if not plan.get("ok", true): g.hud.sage(plan.get("grund", plan.t)); Sfx.play("nein", -6); return
	match f:
		"stempel": if g.vorlage_i == 0: g._kopiere(start, plan.rad)
		"fahrzeug": g._raeder_dran(start, plan.rad)
		"oeffnung": _schnitt(plan.loch); Sfx.play("plopp", -2, .7)
		"moebel": pass
		_:
			if not plan.has("jobs"): return
			g.jobs.append_array(plan.jobs); g.brumm(30); Sfx.play("kuppel", -3, .8 if f == "turm" else 1.0)
			for e: Vector3 in plan.get("enden", []): if _magnet(e, .2) == null: enden.append(e)
			while enden.size() > 80: enden.pop_front()
			if f == "turm": g._letzter_turm = {"m": plan.jobs_m, "t": plan.zur}
	plan = {}

# ---------- Pläne: Ort, Größe, Kosten und Vorschau je Form ----------
func _planen(f: String, z: Variant, a: Vector3, r: Vector3) -> Dictionary:
	var v := art(); var L := _menge()
	match f:
		"kuppel":
			if z == null and start == null: return {}
			var c: Vector3 = start if start != null else _fang(f, z); var R := _zieh("kuppel", 1.8, minf(5.4, sqrt(L / 58.0)), a, r); var ko := int(58 * R * R); var gut := L >= ko; var wunsch: float = groesse.kuppel
			var o := {"ok": gut, "t": "%s   %s m breit" % [name_(), _m(R * 2)], "k": ko, "jobs": [g._job("kuppel", c, c, .37, R)], "netz": "kuppel", "tf": Transform3D(Basis.from_scale(Vector3.ONE * (R + .37)), c), "kreis": [c, -(R + .37)]}
			if gut and wunsch > R + .1 and wunsch < 5.5: o.t += "   mehr %s für größer" % Welt.NAME[g.mat]
			if v == "tuer": var d := _ausgang(c, R); var p := c + d * R; p.y = clampf(_grund(p.x + d.x * .7, p.z + d.z * .7, c.y), c.y - 1.2, c.y + .3) + .06; o.jobs.append(_loch(p, -d, "tuer")); o.tuer = _tuertf(p + d * .1, d)
			return _teuer(o, ko)
		"turm":
			if z == null and start == null: return {}
			var c: Vector3 = start if start != null else _fang(f, z); var hi := minf(11.4, L / 140.0)
			if start != null and absf(g.sp.neig - _neig) > .06: _zog = true
			if _zog and start != null: groesse.turm = clampf(snappedf(a.y + r.y / maxf(.15, Vector2(r.x, r.z).length()) * maxf(2.8, Vector2(c.x - a.x, c.z - a.z).length()) - c.y, .4), 2.6, 11.4)
			var H := clampf(groesse.turm, 2.6, maxf(2.6, hi)); var d := _ausgang(c, 2.7); var j := g._job("turm", c, c + d * 3, .37, H); j.b.y = j.a.y; var p := c + d * 2.35; var ko := int(140 * H)
			return _teuer({"t": "Turm   %s m hoch" % _m(H), "jobs": [j], "jobs_m": c, "zur": d, "netz": "turm", "dehn": Vector3(0, (H + 1.0) * .5 - .4, 0), "tf": Transform3D(Basis.IDENTITY, c + Vector3(0, (H + 1.0) * .5, 0)), "kreis": [c, -2.7], "tuer": _tuertf(Vector3(p.x, c.y + .1, p.z), d)}, ko)
		"wand": return _ringmauer(z, a, r) if v == "ring" else _mauer(z, a, r)
		"bruecke":
			if v == "platte":
				if z == null and start == null: return {}
				var c: Vector3 = start if start != null else z; var R := _zieh("platte", 1.2, minf(5.0, sqrt(L / 16.0)), a, r); c.y += .3
				return _teuer({"t": "Platte   %s m breit" % _m(R * 2), "jobs": [g._job("platte", c, c, .38, R)], "netz": "platte", "tf": Transform3D(Basis.from_scale(Vector3(R, 1, R)), c)}, int(16 * R * R))
			var s: Vector3 = start if start != null else g._fuss(r); var e := _bis(s, a, r); var d := e - s; var l := Vector2(d.x, d.z).length()
			if l < 1.5: return {"ok": false, "t": "Weiter weg zielen"}
			e.y += .1; d = e - s; var x := Vector3(d.z, 0, -d.x).normalized(); var bo := .13 * l if v == "bogen" else 0.0
			return _teuer({"t": "%s   %s m" % [name_(), _m(l)], "jobs": [g._job("bruecke" if v == "bogen" else "rampe", s, e, .38, .95)], "netz": "bruecke", "bogen": bo, "tf": Transform3D(Basis(x, Vector3.UP, d), (s + e) * .5), "kreis": [e, -1.0]}, int(17 * l))
		"roehre":
			var s: Vector3 = start if start != null else g._fuss(r); var e := _bis(s, a, r); if Vector2(e.x - s.x, e.z - s.z).length() < 1.5: return {"ok": false, "t": "Weiter weg zielen"}
			var p := s + Vector3(0, 1.25, 0); var q := e + Vector3(0, 1.1, 0); var d := q - p; var n := d.normalized(); var x := n.cross(Vector3.UP).normalized() if absf(n.y) < .98 else Vector3.RIGHT; var j := g._job("roehre", p, q, .37, 0); j.pflanzen = [s, e]
			return _teuer({"t": "Röhre   %s m" % _m(d.length()), "jobs": [j], "netz": "roehre", "tf": Transform3D(Basis(x * 1.95, d, x.cross(n) * 1.95), (p + q) * .5)}, int(52 * d.length()))
		"oeffnung":
			if g.ziel == null: return {}
			var n := w.normale(g.ziel); if start != null: n = w.normale(start)
			var p: Vector3 = start if start != null else g.ziel; var d := Vector3(n.x, 0, n.z); if absf(n.y) > .8 or d.length() < .3: return {"ok": false, "t": "Ziel auf eine Wand"}
			d = d.normalized(); var o := {"t": name_(), "farbe": Color("fff6ec"), "tuerart": v}
			if v == "tuer":      # unten bündig mit dem tieferen Boden, drinnen oder draußen
				var b := _grund(p.x + d.x * .8, p.z + d.z * .8, p.y - 1.0); var i: Variant = w.strahl(p - d * 1.5 + Vector3(0, .3, 0), Vector3.DOWN, 4.0); if i != null and w.abstand(p - d * 1.5 + Vector3(0, .3, 0)) > .1: b = minf(b, i.y + .3)
				p.y = b + .06 if p.y - b < 3.2 else p.y - 1.0
			o.loch = _loch(p - d * .35, -d, v); o.tuer = _tuertf(p + d * .06, d); return o
		"moebel":
			if z == null or a.distance_to(z) > 7.5: return {}
			var A: Array = Moebel.ARTEN[g.moebel_i]; return _teuer({"t": str(A[1]), "netz": Moebel.bau(A[0]), "tf": Transform3D(Basis(Vector3.UP, g._md()), z)}, 20)
		"stempel":
			if g.vorlage_i > 0:
				if z == null: return {}
				var e: Dictionary = g.vorlagen[g.vorlage_i - 1]; if not e.has("netz"): e.netz = Welt.vorschau(e)
				var p: Vector3 = ((g._mitte(z, 3.6) - Welt.O) / Welt.V).round() * Welt.V + Welt.O; return {"t": "", "netz": e.netz, "tf": Transform3D(Basis(Vector3.UP, g._viertel() * PI / 2), p)}
			if z == null and start == null: return {}
			var c: Vector3 = start if start != null else z; var R := _zieh("stempel", 1.4, 6.5, a, r); return {"t": "Alles im Kreis kopieren", "rad": R, "kreis": [c, -R], "farbe": Color("ffc53d")}
		"fahrzeug":
			if z == null and start == null: return {}
			var c: Vector3 = start if start != null else z; var R := _zieh("fahrzeug", 1.3, 3.4, a, r); return {"t": "Räder an alles im Kreis", "rad": R, "kreis": [c, -R], "farbe": Color("ffc53d")}
	return {}
## Die Tür zeigt zum Spieler, weicht aber einem Hang aus
func _ausgang(c: Vector3, R: float) -> Vector3:
	var z := _raste(g.sp.position - c); var best := z; var bk := 99.0
	for i in 13:
		var d := z.rotated(Vector3.UP, ((i + 1) / 2) * (1 if i % 2 else -1) * PI / 12); var k := ((i + 1) / 2) * .12
		for e: float in [.7, 2.2]: k += absf(_grund(c.x + d.x * (R + e), c.z + d.z * (R + e), c.y + 1.0) - c.y) * (.8 if e < 1 else .5)
		var v := Vector3(c.x, 0, c.z) + d * (R + .8); v.y = maxf(c.y, _grund(v.x, v.z, c.y)) + 1.0; if w.strahl(v, d, 2.4) != null: k += 2.0      # da steht schon etwas
		if k < bk: bk = k; best = d
	return best
## Kosten eintragen und absagen, wenn der Stoff nicht reicht. Halbe Formen gibt es nicht mehr
func _teuer(o: Dictionary, k: int) -> Dictionary:
	o.k = k; o.ok = _menge() >= k; if not o.ok: o.grund = "Dafür fehlen noch %d %s" % [k - _menge(), Welt.NAME[g.mat]]; o.t += "   es fehlen %d" % (k - _menge())
	return o
static func _m(x: float) -> String: return ("%.1f" % x).replace(".", ",")
static func _tuertf(p: Vector3, d: Vector3) -> Transform3D: return Transform3D(Basis(Vector3(d.z, 0, -d.x), Vector3.UP, d), p)
func _loch(p: Vector3, d: Vector3, v: String) -> Dictionary: return {"f": "loch", "p": p, "d": d, "art": v}
func _schnitt(j: Dictionary) -> void:
	var o := w.schneide(j.p, j.d, .85, 2.1, 1.35) if j.art == "tuer" else w.schneide(j.p, j.d, .65, 1.3, 1.2, true)
	g.nimm(o); for i in 18: g.funke(j.p + Vector3(randf_range(-.6, .6), randf_range(.2, 1.6), randf_range(-.6, .6)), Vector3(randf_range(-2, 2), randf_range(1, 3), randf_range(-2, 2)), o.keys()[0] if o else g.mat, .7)
func _bis(s: Vector3, a: Vector3, r: Vector3) -> Vector3:
	var z: Variant = w.strahl(a, r, 20.0); var e: Vector3 = z if z != null else a + r * 9
	if z == null and r.y < 0: var l := (Welt.WASSER + .5 - a.y) / r.y; if l < 20: e = a + r * l
	var h: Variant = _magnet(e); if h != null: e = h
	return s + (e - s).limit_length(15)
## Gerade Wand. Antippen: ein Stück quer zum Blick. Ziehen: von hier bis dort, in 15-Grad-Schritten, mit Magnet an anderen Wandenden
func _mauer(z: Variant, a: Vector3, r: Vector3) -> Dictionary:
	var A := Vector3.ZERO; var B := Vector3.ZERO; var fest := false
	if start != null:
		var q: Vector3 = g.ziel if g.ziel != null else _ebene(a, r, start.y); if q.distance_to(_erst) > .7: _zog = true
		if _zog:
			var m: Variant = _magnet(start); A = m if m != null else start; m = _magnet(q)
			if m != null and m.distance_to(A) > 1.2: B = m; fest = true
			else: var d := q - A; d.y = 0; B = A + _raste(d) * clampf(snappedf(d.length(), .4), 1.2, 12.0)
	if not _zog:
		if z == null and start == null: return {}
		var c: Vector3 = start if start != null else z; var d := _raste(Vector3(r.z, 0, -r.x)); A = c - d * 1.6; B = c + d * 1.6
		for e: Array in [[A, 1], [B, 0]]: var m: Variant = _magnet(e[0], 1.3); if m != null: var v: Vector3 = m - e[0]; A += v; B += v; fest = true; break
	var k := "%s%s%d" % [A.snappedf(.05), B.snappedf(.05), g.mat]; if k == _key and plan.has("jobs"): return _teuer(_neu(plan), plan.k)
	_key = k; var l := Vector2(B.x - A.x, B.z - A.z).length(); var n := clampi(ceili(l / .9), 2, 14); var H: Array[float] = []; var ym: float = (start if start != null else z).y
	for i in n + 1: var p := A.lerp(B, i / float(n)); H.append(_grund(p.x, p.z, ym)); ym = lerpf(ym, H[-1], .5)
	var ya := H[0]; var yb := H[-1]; if absf(ya - yb) < .7: ya = maxf(ya, yb); yb = ya
	var tief := 0.0; var auf := 0.0; var su := 0.0
	for i in n + 1: var y := lerpf(ya, yb, i / float(n)); tief = maxf(tief, y - H[i]); auf = maxf(auf, H[i] - y); su += y - H[i]
	tief = minf(tief, 6.0); var hoch := HOCH + maxf(0, auf - .5); A.y = ya - tief; B.y = yb - tief; var ges := tief + hoch; var d := B - A; var dn := Vector3(d.x, 0, d.z) / l; var o := (A + B) * .5 + Vector3(0, ges * .5 - .1, 0)
	return _teuer({"t": "Wand   %s m" % _m(l) + ("   eingerastet" if fest else ""), "jobs": [g._job("wand", A, B, DICK, ges)], "enden": [Vector3(A.x, ya, A.z), Vector3(B.x, yb, B.z)], "netz": "wand", "dehn": Vector3(0, ges * .5 - .35, l * .5), "tf": Transform3D(Basis(Vector3(dn.z, 0, -dn.x), Vector3.UP, Vector3(dn.x, (yb - ya) / l, dn.z)), o)}, int((l + .8) * DICK * 2 * (hoch + maxf(0, su / (n + 1))) * JE))
static func _neu(p: Dictionary) -> Dictionary: var o := p.duplicate(); o.t = (o.t as String).get_slice("   es fehlen", 0); return o
## Mauer rundherum, oben überall gleich hoch
func _ringmauer(z: Variant, a: Vector3, r: Vector3) -> Dictionary:
	if z == null and start == null: return {}
	var c: Vector3 = start if start != null else _fang("wand", z); var R := _zieh("ring", 2.4, minf(8.0, _menge() / 105.0), a, r)
	var k := "r%s%.1f%d" % [c.snappedf(.05), R, g.mat]; if k == _key and plan.has("jobs"): return _teuer(_neu(plan), plan.k)
	_key = k; var lo := 99.0; var hi := -99.0; var su := 0.0
	for i in 16: var h := _grund(c.x + cos(TAU * i / 16) * R, c.z + sin(TAU * i / 16) * R, c.y + 1.0); lo = minf(lo, h); hi = maxf(hi, h); su += h / 16
	lo = maxf(lo, hi - 5.0); var top := maxf(su + HOCH, hi + 1.2); var f := Vector3(c.x, lo - .4, c.z); var ges := top - f.y
	return _teuer({"t": "Ringmauer   %s m breit" % _m(R * 2), "jobs": [g._job("ring", f, f + Vector3(R, 0, 0), DICK, ges)], "netz": "ring", "ring": R, "dehn": Vector3(0, ges * .5 - .45, 0), "tf": Transform3D(Basis.IDENTITY, f + Vector3(0, ges * .5, 0)), "kreis": [c, -R]}, int(TAU * R * DICK * 2 * (top - su) * JE))

# ---------- Freihand ----------
## Der Stift folgt dem Blick leicht verzögert, so wird aus einer zittrigen Hand eine ruhige Linie. Er beginnt immer auf etwas Festem
func _strang(dt: float, a: Vector3, r: Vector3, halt: bool) -> void:
	var rad: float = {"mittel": .5, "duenn": .4, "dick": .85}[art()]; var z: Variant = g.ziel; if z == null or a.distance_to(z) > 9: z = g._unten(a, r)
	var c := Color(Welt.FARBE[g.mat]).lightened(.12)
	if not halt:
		if z == null: return
		_key = ""; netz.visible = true; netz.mesh = _netze.ball; netz.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * rad), z); mat.set_shader_parameter("farbe", c); mat.set_shader_parameter("stark", .62); mat.set_shader_parameter("dehn", Vector3.ZERO); mat.set_shader_parameter("ring", 0.0); mat.set_shader_parameter("bogen", 0.0); g.ring(z, rad + .15, c, .8); return
	if _menge() <= 0 and g.mat < 4 and g.roh() > 0: g.mat = g._meist()
	if _menge() <= 0:
		if _key != "leer": _key = "leer"; g.hud.sage(str(Welt.NAME[g.mat]) + " ist leer. " + ("Saug etwas auf" if g.mat < 4 else "Misch neues")); Sfx.play("nein", -8)
		return
	if _key != "malt":
		if z == null: ok = false; text = "Fang am Boden an"; return
		_key = "malt"; _stift = z; _letzt = z; _spur = [z]; _ruht = 0; _voll = 1.0; _weit = clampf(a.distance_to(z), 1.7, 9.0); g.jobs.append(g._job("strang", z, z, rad, 0)); return
	var soll := a + r * _weit; var tr: Variant = _durch(a, r, rad)
	if tr != null:
		var l := a.distance_to(tr); if l < _weit + 2.2 and l > 1.5: soll = tr; _weit = lerpf(_weit, l, minf(1, dt * 10))
	_stift = _stift.lerp(soll, 1 - exp(-dt * 10)); g.sp.ruck = maxf(g.sp.ruck, .12 + sin(g.t * 40) * .05); var mu := g.sp.muendung.global_position
	for i in 2: g.funke(mu, (_stift - mu) * 3.2 + Vector3(randf() - .5, randf() - .5, randf() - .5) * .6, 1000 + g.mat, .3)
	_ruht += dt
	if _ruht > .3 and _voll < 1.7: _ruht = .16; _voll += .14; g.jobs.append(g._job("strang", _letzt, _letzt, rad * _voll, 0))      # stehen bleiben: der Klecks wächst
	if _stift.distance_to(_letzt) > .28: _ruht = 0; _voll = 1.0; g.jobs.append(g._job("strang", _letzt, _stift, rad, 0)); _letzt = _stift; _spur.append(_stift); if _spur.size() > 60: _spur.pop_front()
var _spur: Array[Vector3] = []
var _ruht := 0.0
var _voll := 1.0
## Der Blick geht durch den eigenen frischen Strang hindurch. Sonst kriecht der Stift auf sich selbst zum Spieler hin
func _durch(a: Vector3, r: Vector3, rad: float) -> Variant:
	var l := 0.0
	for i in 5:
		var h: Variant = w.strahl(a + r * l, r, 9.5 - l); if h == null: return null
		if not _spur.any(func(p: Vector3) -> bool: return p.distance_to(h) < rad + .32): return h
		l = a.distance_to(h) + .3; while l < 9.4 and w.abstand(a + r * l) < .05: l += .2
		if l >= 9.4: return null
	return null
