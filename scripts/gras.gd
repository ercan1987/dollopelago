class_name Gras
extends Node3D
## Dichtes Gras und Blumen, immer nur rund um den Spieler. Wächst aus dem echten Boden, also auch auf Bauten aus Moos
const TINTE := {Welt.GRAS: "7dbb63", Welt.MOOR: "4fae98", Welt.ZUCKER: "f7a6c6", Welt.LILA: "9a86d8", Welt.DUENE: "d9b25e", Welt.SCHNEE: "dbe8f4", Welt.MOOS: "4f9c57", Welt.ASCHE: "8a7488"}
const DICHTE := {Welt.GRAS: 1.0, Welt.MOOR: 1.0, Welt.ZUCKER: .7, Welt.LILA: .9, Welt.DUENE: .1, Welt.SCHNEE: .06, Welt.MOOS: .8, Welt.ASCHE: .07}
const BLUME := {Welt.GRAS: ["fff6ec", "ffc53d", "ff8fb0", "b8a8f0"], Welt.MOOR: ["7ef0c8", "ffe27a"], Welt.ZUCKER: ["fff6ec", "ff6a8a"], Welt.LILA: ["ffd0f0", "9ff0e8"], Welt.DUENE: ["ff7a5c"], Welt.SCHNEE: ["a8d8f8"], Welt.MOOS: ["fff6ec"], Welt.ASCHE: ["ff8a4a"]}
const ANZ := 340                  # Büschel je Fleck von 12,8 m
var w: Welt
var mat := ShaderMaterial.new()
var flecken := {}                 # Brocken -> {n, p, buf}
var _frei: Array[MultiMeshInstance3D] = []
var _netz: ArrayMesh
var _t := 0.0
var teil := 1.0:                  # Anteil der Büschel, sinkt auf langsamen Geräten
	set(v):
		teil = v
		for e: Dictionary in flecken.values(): if e.n: e.n.multimesh.visible_instance_count = int(e.p.size() * v)
var _tinte: Array = []
func bau(welt: Welt) -> void:
	w = welt; mat.shader = load("res://shaders/gras.gdshader"); _tinte.resize(256); for m: int in TINTE: _tinte[m] = Color(TINTE[m])
	var k := Bau.new()
	for i in 7:      # Halme, dazu ein Blütenkopf, den nur manche Büschel zeigen (Farbe.a = .5)
		var a := i * .9 + (i % 2) * .5; var d := Vector3(cos(a), 0, sin(a)); var q := Vector3(-d.z, 0, d.x) * .026; var o := d * (.03 + .05 * (i % 3)); var h := .17 + (i % 4) * .045; var b := k.v.size()
		for e: Vector3 in [o - q, o + q, o + d * .05 + q * .8 + Vector3(0, h * .55, 0), o + d * .05 - q * .8 + Vector3(0, h * .55, 0), o + d * .15 + Vector3(0, h, 0)]: k._add(e, Vector3.UP, Color.WHITE.darkened(.07 * (i % 3)))
		k.ix.append_array([b, b + 1, b + 2, b, b + 2, b + 3, b + 3, b + 2, b + 4])
	# Blüte: Stiel, fünf runde Blätter, Knopf in der Mitte
	var z := k.v.size(); var B := Color(1, 1, 1, .5)
	for e: Vector3 in [Vector3(-.008, 0, 0), Vector3(.008, 0, 0), Vector3(0, .34, 0)]: k._add(e, Vector3.UP, Color(.75, .85, .7, 1))
	k.ix.append_array([z, z + 1, z + 2])
	for i in 5:
		var a := i * TAU / 5; var d := Vector3(cos(a), .25, sin(a)); var q := Vector3(-sin(a), 0, cos(a)); z = k.v.size(); var o := Vector3(0, .34, 0)
		for e: Vector3 in [o, o + d * .032 + q * .022, o + d * .062 + q * .018, o + d * .072, o + d * .062 - q * .018, o + d * .032 - q * .022]: k._add(e, Vector3.UP, B)
		for t in 4: k.ix.append_array([z, z + t + 1, z + t + 2])
	k.ball(Vector3(0, .352, 0), Vector3(.02, .014, .02), Color(1, 1, 1, .4), 5)
	_netz = k.mesh()
## Pro Bild höchstens ein neuer Fleck
func schritt(dt: float, du: Vector3) -> void:
	_t -= dt; if _t > 0: return
	_t = .06; var c := Vector2i(floori((du.x - Welt.O0.x) / 12.8), floori((du.z - Welt.O0.z) / 12.8)); var best: Variant = null; var bd := 26.0 + 6.4
	for z in range(-3, 4): for x in range(-3, 4):
		var q := c + Vector2i(x, z); if flecken.has(q): continue
		var d := _weit(q, du); if d < bd and Welt.drin(_mitte(q), 6.5): bd = d; best = q
	for q: Vector2i in flecken.keys(): if _weit(q, du) > 42: _weg(q)
	if best != null: _wachse(best)
func _mitte(q: Vector2i) -> Vector3: return Welt.O0 + Vector3(q.x + .5, 0, q.y + .5) * 12.8
func _weit(q: Vector2i, p: Vector3) -> float: var m := _mitte(q); return Vector2(maxf(0, absf(m.x - p.x) - 6.4), maxf(0, absf(m.z - p.z) - 6.4)).length()
func _weg(q: Vector2i) -> void:
	var n: MultiMeshInstance3D = flecken[q].n; flecken.erase(q)
	if n: n.visible = false; _frei.append(n)
func leeren() -> void: for q: Vector2i in flecken.keys(): _weg(q)
func _wachse(q: Vector2i) -> void:
	var r := RandomNumberGenerator.new(); r.seed = hash(q.x * 1009 + q.y * 9176 + 3); var x0 := (q.x - Welt.ecke.x) * 32; var z0 := (q.y - Welt.ecke.y) * 32; var s := w.S; var mm := w.M; var N := Welt.N; var NN := Welt.NN; var buf := PackedFloat32Array(); var P := PackedVector3Array(); var W := Welt.O
	for i in ANZ:
		var fx := x0 + r.randf() * 32; var fz := z0 + r.randf() * 32; var x := clampi(int(fx + .5), 2, N - 3); var z := clampi(int(fz + .5), 2, N - 3); var u := x + z * N; var y := 58; var z1 := r.randf(); var z2 := r.randf(); var z3 := r.randf()
		while y > 14:
			var j := u + y * NN; y -= 1; if s[j] > 127: continue
			var m := mm[j]; if y > 55 or _tinte[m] == null or z1 > DICHTE[m]: break
			var gx: int = s[j + 1] - s[j - 1]; var gz: int = s[j + N] - s[j - N]; if absi(gx) > 58 or absi(gz) > 58: break
			var h := y + 1 + (128.0 - s[j]) / maxf(1, s[j + NN] - s[j]) - ((fx - x) * gx + (fz - z) * gz) / 80.0; var c: Color = _tinte[m]; var g := .8 + z2 * 1.0; var a := z3 * TAU; var B: Array = BLUME[m]; var bl := Color(B[int(z2 * 97) % B.size()]); var hat := 1.0 if fmod(z3 * 31, 1.0) < .13 else 0.0
			var p := W + Vector3(fx, h, fz) * Welt.V; P.append(p); buf.append_array([cos(a) * g, 0, sin(a) * g, p.x, 0, g, 0, p.y - .03, -sin(a) * g, 0, cos(a) * g, p.z, c.r, c.g, c.b, 1, bl.r, bl.g, bl.b, hat]); break
	var n: MultiMeshInstance3D = null
	if P.size():
		if _frei.size(): n = _frei.pop_back(); n.visible = true
		else: n = MultiMeshInstance3D.new(); n.material_override = mat; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
		var u := MultiMesh.new(); u.transform_format = MultiMesh.TRANSFORM_3D; u.use_colors = true; u.use_custom_data = true; u.mesh = _netz; u.instance_count = P.size(); u.buffer = buf; u.visible_instance_count = int(P.size() * teil); n.multimesh = u
	flecken[q] = {"n": n, "p": P}
func maehe(p: Vector3, r: float) -> void:
	for q: Vector2i in flecken:
		var e: Dictionary = flecken[q]; if e.n == null or _weit(q, p) > r + 1: continue
		var P: PackedVector3Array = e.p; var neu := false
		for i in P.size(): if P[i].distance_squared_to(p) < r * r: P[i].y = -99; neu = true; e.n.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .001), Vector3(0, -50, 0)))
		if neu: e.p = P
