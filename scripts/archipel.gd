class_name Archipel
extends RefCounted
## Das endlose Archipel rund um die Heimatinsel. Alles entsteht aus der Nummer des Feldes, jeder findet also dieselben Inseln.
## Feld: 128 x 128 m mit höchstens einer großen Insel. Brocken: 32 x 32 Zellen (12,8 m), so wandert das Fenster der Welt
const GM := 128.0
const CM := 12.8
const CN := 32
enum {WIESE, DUENE, PILZ, VULKAN, ZUCKER, SCHNEE, KRISTALL, KORALLE}
enum {HUEGEL, TAFEL, ATOLL, KRATER, DUENEN, MOND, SPALT, STUFEN}
enum {KAP, ELLI, HUT, SCHALE, LOCH, FLIEG}
## Name, oben, darunter, Fels, Bäume, Zutaten {Art: Anzahl}, Formen, Bäume je Insel
const ARTEN := [
	["Wiese", Welt.GRAS, Welt.LEHM, Welt.STEIN, ["b0", "b1", "b2"], {"saft": 9, "pilz": 4, "honig": 4}, [HUEGEL, SPALT, STUFEN, TAFEL, MOND], 44],
	["Wüste", Welt.DUENE, Welt.DUENE, Welt.TERRA, ["b8", "b8", "b10"], {"glut": 8, "saft": 3}, [DUENEN, TAFEL, SPALT], 20],
	["Pilzwald", Welt.MOOR, Welt.LEHM, Welt.STEIN, ["b3", "b4"], {"pilz": 11, "honig": 9}, [HUEGEL, STUFEN], 26],
	["Vulkan", Welt.ASCHE, Welt.BASALT, Welt.BASALT, ["b6"], {"glut": 16}, [KRATER], 18],
	["Zuckerland", Welt.ZUCKER, Welt.LEHM, Welt.PILZHELL, ["b2", "b5"], {"saft": 12, "watte": 5}, [HUEGEL, STUFEN, MOND], 30],
	["Schneeland", Welt.SCHNEE, Welt.SCHNEE, Welt.STEIN, ["b7"], {"watte": 11, "glut": 2}, [HUEGEL, TAFEL, KRATER], 34],
	["Kristallreich", Welt.LILA, Welt.LEHM, Welt.BASALT, ["b9"], {"pilz": 6, "glut": 4, "honig": 3}, [HUEGEL, SPALT, STUFEN], 22],
	["Korallenriff", Welt.SAND, Welt.SAND, Welt.KORALLE, ["b10"], {"saft": 6, "honig": 5}, [ATOLL, MOND], 24]]
const ANF := ["Wum", "Plon", "Mur", "Knu", "Bla", "Tulli", "Schno", "Gum", "Flo", "Pum", "Dot", "Krü", "Nup", "Bom", "Zim", "Wob", "Lum", "Kull", "Mop", "Tip"]
const MIT := ["mel", "ki", "bel", "der", "se", "pel", "fel", "zi", "ro", "nu", "li", "ga"]
const END := ["watt", "holm", "oog", "kuppe", "nase", "bauch", "eiland", "klecks", "buckel", "zipfel", "sand", "berg"]
static var T := PackedFloat32Array()      # weiches Rauschen, 256 x 256, kachelt

static func rau(x: float, z: float) -> float:
	var a := floori(x); var b := floori(z); var u := x - a; var v := z - b; a &= 255; b = (b & 255) << 8; var c := (a + 1) & 255; var d := (b + 256) & 65535
	var p := T[a + b]; var q := T[a + d]; p += (T[c + b] - p) * u; q += (T[c + d] - q) * u; return p + (q - p) * v

## Baustein einer Insel: Pilz, Bogen, Höhle, Kristall. Abstand in Metern
class Teil:
	var t := KAP
	var a := Vector3.ZERO
	var b := Vector3.ZERO
	var q := Vector3.ONE          # Halbachsen
	var ra := 1.0
	var rb := 1.0
	var m := 0
	var m2 := 0
	var k := .5                   # wie weich er verschmilzt
	var lo := Vector3.ZERO
	var hi := Vector3.ZERO
	func weit(p: Vector3) -> float:
		match t:
			KAP, LOCH: var e := b - a; var u := clampf((p - a).dot(e) / e.length_squared(), 0, 1); return p.distance_to(a + e * u) - lerpf(ra, rb, u)
			ELLI: return (((p - a) / q).length() - 1) * minf(q.x, minf(q.y, q.z))
			HUT: return maxf((((p - a) / q).length() - 1) * minf(q.x, q.y), a.y - p.y + sin(atan2(p.x - a.x, p.z - a.z) * 9.0) * .07)
			SCHALE: return maxf(maxf(absf(p.distance_to(a) - ra) - .34, a.y - 1.0 - p.y), rb - p.distance_to(b))
			FLIEG: var c := (((p - a) / q).length() - 1) * minf(q.x, q.y); return maxf(c, (p.y - a.y - rb) * .9)
		return 9.0

class Insel:
	var g := Vector2i.ZERO
	var m := Vector2.ZERO
	var r := 0.0                  # 0: nur Kleckse im Meer
	var art := 0
	var form := 0
	var name_ := ""
	var ox := 0.0
	var oz := 0.0
	var ra := 0.0                 # Richtung für Schlucht, Mond, Dünen
	var buckel := PackedFloat32Array()      # x, z, Höhe, Breite
	var klecks := PackedFloat32Array()      # x, z, Radius, Höhe
	var teile: Array[Teil] = []
	var dinge: Array = []         # [Art, Netz, Ort, Drehung, Größe]
	var schatz: Array[Vector3] = []
	var wer: Variant = null       # Platz für einen Bewohner
	var bereit := false
	func hoehe(x: float, z: float) -> float:
		var h := 1.0; var dx := x - m.x; var dz := z - m.y; var d := sqrt(dx * dx + dz * dz)
		if r > 0 and d < r * 1.3:
			var n := Archipel.rau(x * .5 + ox, z * .5 + oz); var l := d / r + n * .24
			if l < 1.02:
				var land := smoothstep(1.0, .62, l); h = 1.6 + 5.0 * land; var f := n
				match form:
					TAFEL: var e := l + f * .06; h += 5.6 * smoothstep(.56, .47, e) + 4.2 * smoothstep(.30, .22, e) + n * .8
					ATOLL: h = 1.4 + 5.6 * smoothstep(1.0, .80, l) * smoothstep(.42, .60, l) + 5.2 * smoothstep(.20, .05, l)
					KRATER: h += 11.0 * pow(smoothstep(.74, .20, l), 1.35) - 7.5 * smoothstep(.215, .12, l) + n * .7
					DUENEN: h += land * (3.6 * pow(1 - absf(sin((dx * cos(ra) + dz * sin(ra)) * .16 + f * 2.6)), 1.6) + n * 1.2 - .5)
					MOND: h = 1.6 + (h - 1.6) * smoothstep(.34, .58, Vector2(dx - cos(ra) * r * .55, dz - sin(ra) * r * .55).length() / r) + land * n * 1.0
					SPALT: h += land * (6.0 + n * 2.4) * smoothstep(.70, .42, l); var s := absf(dx * cos(ra) + dz * sin(ra) + f * 7.0); h -= maxf(0, h - 5.9) * smoothstep(4.0, 2.3, s)
					STUFEN: var e := 8.5 * smoothstep(.80, .10, l + f * .22); var u := floorf(e / 1.9); h += (u + smoothstep(.62, 1.0, e / 1.9 - u)) * 1.9
					_: h += land * n * 2.0
				for i in range(0, buckel.size(), 4): var a := x - buckel[i]; var b := z - buckel[i + 1]; var e := (a * a + b * b) / buckel[i + 3]; if e < 6: h += buckel[i + 2] * exp(-e) * land
		for i in range(0, klecks.size(), 4):
			var a := x - klecks[i]; var b := z - klecks[i + 1]; var e := sqrt(a * a + b * b) / klecks[i + 2]
			if e < 1.3: h = maxf(h, 1.6 + klecks[i + 3] * smoothstep(1.0, .45, e + Archipel.rau(x * .5 + ox, z * .5) * .25))
		return h
	## Freie Stelle ohne Pilzstiel oder Bogen
	func frei(x: float, z: float, ab := 1.0) -> bool:
		for t in teile:
			if t.t == LOCH or t.lo.y > 13: continue
			if x > t.lo.x - ab and x < t.hi.x + ab and z > t.lo.z - ab and z < t.hi.z + ab:
				if t.t == HUT: continue
				var p := Vector2(x, z); var a := Vector2(t.a.x, t.a.z); var e := Vector2(t.b.x, t.b.z) if t.t == KAP else a
				if Geometry2D.get_closest_point_to_segment(p, a, e).distance_to(p) < maxf(t.ra, t.q.x if t.t == ELLI else 0.0) + ab: return false
		return true

class Brocken:
	var c := Vector2i.ZERO
	var heim := false             # liegt auf der Heimatinsel und kommt aus insel.bin
	var leer := false
	var s := PackedByteArray()
	var m := PackedByteArray()
	var tief := PackedByteArray()
	var lo := PackedInt32Array()  # je 8 x 8 Säulen: tiefste und höchste Zelle mit Oberfläche
	var hi := PackedInt32Array()
	var h := PackedFloat32Array()
	var phase := 0
	var i := 0
	var j := 0
	var teile: Array[Teil] = []
	var zuletzt := 0

var inseln := {}
var brocken := {}
var _uhr := 0

func _init() -> void:
	if T.is_empty():
		var b := FileAccess.get_file_as_bytes("res://assets/welt/rauschen.bin"); T.resize(65536)
		for i in b.size(): T[i] = (b[i] - 128) / 127.0
static func feld(x: float, z: float) -> Vector2i: return Vector2i(floori((x + 64) / GM), floori((z + 64) / GM))

func insel(g: Vector2i) -> Insel:
	if inseln.has(g): return inseln[g]
	var I := Insel.new(); I.g = g; inseln[g] = I; if g == Vector2i.ZERO: I.name_ = "Heimat"; I.bereit = true; return I
	var r := RandomNumberGenerator.new(); r.seed = hash(g.x * 7919 + g.y * 104729 + 31); var fern := maxi(absi(g.x), absi(g.y)); var mi := Vector2(g) * GM
	I.art = posmod(g.x + g.y * 3 + (0 if fern < 3 else r.randi_range(0, 3)), 8); I.ox = r.randf() * 256; I.oz = r.randf() * 256; I.ra = r.randf() * TAU
	I.name_ = ANF[r.randi() % ANF.size()] + (MIT[r.randi() % MIT.size()] if r.randf() < .55 else "") + END[r.randi() % END.size()]
	var A: Array = ARTEN[I.art]; I.form = A[6][r.randi() % A[6].size()]; var da := fern == 1 or r.randf() > .1
	if da: I.r = r.randf_range(29, 37) if fern == 1 else r.randf_range(24, 46); var w := 60 - I.r * 1.12; I.m = mi + Vector2(r.randf_range(-w, w), r.randf_range(-w, w))
	else: I.m = mi; I.name_ = "Krümel"
	for i in r.randi_range(1, 3) if da else 5:      # kleine Kleckse ringsum
		for v in 12:
			var q := r.randf_range(4.5, 8.5) if da else r.randf_range(7, 13); var p := mi + Vector2(r.randf_range(-62 + q, 62 - q), r.randf_range(-62 + q, 62 - q))
			if da and p.distance_to(I.m) < I.r * 1.05 + q: continue
			I.klecks.append_array([p.x, p.y, q, r.randf_range(4.2, 6.4)]); break
	if da:
		if I.form in [HUEGEL, MOND, DUENEN]: for i in r.randi_range(2, 4): var a := r.randf() * TAU; var d := r.randf_range(.1, .5) * I.r; I.buckel.append_array([I.m.x + cos(a) * d, I.m.y + sin(a) * d, r.randf_range(2.5, 7.0), pow(r.randf_range(5, 10), 2)])
		_baue_teile(I, r)
	return I

# ---------- Bausteine ----------
func _t(I: Insel, t: int, a: Vector3, b: Vector3, ra: float, rb: float, m: int, k := .6, q := Vector3.ONE, m2 := 0) -> Teil:
	var o := Teil.new(); o.t = t; o.a = a; o.b = b; o.ra = ra; o.rb = rb; o.m = m; o.k = k; o.q = q; o.m2 = m2 if m2 else m; var g := maxf(ra, rb) + 1.3
	match t:
		KAP, LOCH: o.lo = a.min(b) - Vector3.ONE * g; o.hi = a.max(b) + Vector3.ONE * g
		SCHALE: o.lo = a - Vector3(ra + 1.6, 2.0, ra + 1.6); o.hi = a + Vector3.ONE * (ra + 1.6)
		HUT: o.lo = a - Vector3(q.x + 1.2, 1.4, q.z + 1.2); o.hi = a + q + Vector3.ONE * 1.2
		FLIEG: o.lo = a - q - Vector3.ONE * 1.2; o.hi = a + Vector3(q.x + 1.2, rb + 1.4, q.z + 1.2)
		_: o.lo = a - q - Vector3.ONE * 1.2; o.hi = a + q + Vector3.ONE * 1.2
	o.lo.y = maxf(o.lo.y, 2.2); o.hi.y = minf(o.hi.y, 24.4); I.teile.append(o); return o
func _platz(I: Insel, r: RandomNumberGenerator, ab: float, weit := .62, tief := 5.7) -> Variant:
	for v in 14:
		var a := r.randf() * TAU; var d := sqrt(r.randf()) * weit * I.r; var x := I.m.x + cos(a) * d; var z := I.m.y + sin(a) * d; var h := I.hoehe(x, z)
		if h > tief and I.frei(x, z, ab): return Vector3(x, h, z)
	return null
func _bogen(I: Insel, p: Vector3, weit: float, hoch: float, dick: float, d: float, m: int) -> void:
	var e := Vector3(cos(d), 0, sin(d)); var alt := Vector3.ZERO
	for j in 8:
		var a := PI * j / 7; var q := p + e * cos(a) * weit + Vector3(0, sin(a) * hoch - 1.2, 0)
		if j: _t(I, KAP, alt, q, dick * (1.25 - sin(PI * (j - 1) / 7) * .35), dick * (1.25 - sin(a) * .35), m, .9)
		alt = q
	I.schatz.append(p + Vector3(0, hoch - 1.2 + dick * .9, 0))
func _baue_teile(I: Insel, r: RandomNumberGenerator) -> void:
	var fels: int = ARTEN[I.art][3]
	match I.art:
		WIESE:
			for i in r.randi_range(1, 2): var p: Variant = _platz(I, r, 4); if p != null: _bogen(I, p, r.randf_range(3.2, 5), r.randf_range(5, 7.5), r.randf_range(.9, 1.3), r.randf() * TAU, fels)
			for i in r.randi_range(3, 6): var p: Variant = _platz(I, r, 2, .8); if p != null: _t(I, ELLI, p, p, 0, 0, fels, .8, Vector3(r.randf_range(.9, 2.2), r.randf_range(.8, 1.8), r.randf_range(.9, 2.2)))
		DUENE:
			for i in r.randi_range(4, 7):      # Türme mit Hut, wie vom Wind geschliffen
				var p: Variant = _platz(I, r, 2.6, .75); if p == null: continue
				var h := r.randf_range(4, 9); _t(I, KAP, p - Vector3(0, 1, 0), p + Vector3(0, h, 0), r.randf_range(1.2, 1.9), .75, fels, 1.0); var q := r.randf_range(1.4, 2.3); _t(I, ELLI, p + Vector3(0, h + .5, 0), p, 0, 0, fels, .4, Vector3(q, .75, q)); I.schatz.append(p + Vector3(0, h + 1.25, 0))
			var b: Variant = _platz(I, r, 4); if b != null: _bogen(I, b, r.randf_range(4, 6.5), r.randf_range(6, 9), 1.5, r.randf() * TAU, fels)
		PILZ:
			for i in r.randi_range(7, 11):
				var g := r.randf_range(2.2, 5.2); var p: Variant = _platz(I, r, g * .55, .82); if p == null: continue
				var h := clampf(p.y + g * r.randf_range(1.1, 1.9), p.y + 2.5, 21 - g * .5); var c := Vector3(p.x + r.randf_range(-.8, .8), h, p.z + r.randf_range(-.8, .8))
				_t(I, KAP, p - Vector3(0, 1, 0), c + Vector3(0, .2, 0), .5 + g * .13, .35 + g * .08, Welt.PILZHELL, .6); _t(I, HUT, c, c, 0, 0, Welt.PILZROT if r.randf() < .6 else Welt.LILA, 0.0, Vector3(g, g * .55, g), Welt.PILZHELL); if g > 3.4: I.schatz.append(c + Vector3(0, g * .55, 0))
		VULKAN:
			for i in r.randi_range(4, 8): var p: Variant = _platz(I, r, 2.5, .9, 5.2); if p != null: var h := r.randf_range(4, 9); _t(I, KAP, p - Vector3(0, 1, 0), p + Vector3(r.randf_range(-1.5, 1.5), h, r.randf_range(-1.5, 1.5)), r.randf_range(1.2, 1.9), .3, fels, .9)
			var R := Vector3(cos(I.ra), 0, sin(I.ra)); var y := I.hoehe(I.m.x, I.m.y); var c := Vector3(I.m.x, y + .9, I.m.y); _t(I, LOCH, c, c + R * I.r * .5 + Vector3(0, -.4, 0), 1.7, 1.5, 0, .8); I.schatz.append(c - Vector3(0, .8, 0))
		ZUCKER:
			for i in r.randi_range(4, 7):      # Zuckerstangen
				var p: Variant = _platz(I, r, 2.4, .8); if p == null: continue
				var h := r.randf_range(5, 9.5); var d := r.randf() * TAU; var e := Vector3(cos(d), 0, sin(d)); var alt: Vector3 = p + Vector3(0, h, 0); _t(I, KAP, p - Vector3(0, 1, 0), alt, .62, .55, Welt.PILZHELL, .4, Vector3.ONE, Welt.PILZROT)
				for j in range(1, 6): var a := PI * j / 5; var q: Vector3 = p + Vector3(0, h + sin(a) * 1.5, 0) + e * (1.5 - cos(a) * 1.5); _t(I, KAP, alt, q, .55, .55, Welt.PILZHELL, .15, Vector3.ONE, Welt.PILZROT); alt = q
			for i in r.randi_range(4, 8): var p: Variant = _platz(I, r, 2, .85); if p != null: var q := r.randf_range(.9, 2.2); _t(I, ELLI, p + Vector3(0, q * .55, 0), p, 0, 0, [Welt.GUMMI, Welt.SEIFE, Welt.WOLKE, Welt.KERAMIK][r.randi() % 4], .15, Vector3.ONE * q)
		SCHNEE:
			for i in r.randi_range(5, 9): var p: Variant = _platz(I, r, 1.8, .92, 4.9); if p != null: var h := r.randf_range(2.5, 7.5); _t(I, KAP, p - Vector3(0, .8, 0), p + Vector3(r.randf_range(-1, 1), h, r.randf_range(-1, 1)), r.randf_range(.8, 1.5), .15, Welt.EIS, .35)
			for i in r.randi_range(1, 3): var p: Variant = _platz(I, r, 4.2); if p != null: var R := r.randf_range(2.6, 3.6); var d := r.randf() * TAU; _t(I, SCHALE, p, p + Vector3(cos(d) * R, .7, sin(d) * R), R, 1.35, Welt.SCHNEE, .2); I.schatz.append(p)
		KRISTALL:
			for i in r.randi_range(5, 9):
				var p: Variant = _platz(I, r, 2.6, .85); if p == null: continue
				for j in r.randi_range(2, 5): var a := r.randf() * TAU; var h := r.randf_range(2.5, 9.0) * (1.0 if j == 0 else .55); var n := r.randf_range(.1, .55) if j else .12; _t(I, KAP, p - Vector3(0, .7, 0), p + Vector3(cos(a) * n * h, h, sin(a) * n * h), .3 + h * .11, .12, Welt.KRISTALL, .1)
			for i in 2:      # Kristallhöhle
				var p: Variant = _platz(I, r, 0, .5, 9.0); if p == null: continue
				var a := r.randf() * TAU; var q: Vector3 = Vector3(p.x, 6.6, p.z); _t(I, LOCH, q, q + Vector3(cos(a), .02, sin(a)) * 13, 2.2, 1.5, 0, .7); I.schatz.append(q - Vector3(0, 1.9, 0))
				for j in 4: var b := r.randf() * TAU; _t(I, KAP, q + Vector3(cos(b) * 1.8, -1.9, sin(b) * 1.8), q + Vector3(cos(b) * 1.1, r.randf_range(-.6, .4), sin(b) * 1.1), .35, .1, Welt.KRISTALL, .1)
		KORALLE:
			for i in r.randi_range(6, 10):      # verzweigte Korallen, manche im flachen Wasser
				var p: Variant = _platz(I, r, 2.4, .98, 3.6); if p == null: continue
				var h := r.randf_range(2.5, 5.5); var m: int = [Welt.KORALLE, Welt.PILZROT, Welt.LILA][r.randi() % 3]; var s: Vector3 = p + Vector3(0, h * .5, 0); _t(I, KAP, p - Vector3(0, .9, 0), s, .75, .55, m, .7)
				for j in r.randi_range(3, 4): var a := TAU * j / 4 + r.randf(); var e := s + Vector3(cos(a) * h * .45, h * r.randf_range(.35, .75), sin(a) * h * .45); _t(I, KAP, s, e, .5, .34, m, .5); _t(I, ELLI, e, e, 0, 0, m, .3, Vector3.ONE * .55)
	if r.randf() < (.35 if I.art != KRISTALL else .8):      # fliegende Insel
		var a := r.randf() * TAU; var d := r.randf_range(.2, .7) * I.r; var q := r.randf_range(4, 7); var c := Vector3(I.m.x + cos(a) * d, maxf(17.5, I.hoehe(I.m.x + cos(a) * d, I.m.y + sin(a) * d) + 6.5), I.m.y + sin(a) * d)
		if c.y < 21: _t(I, FLIEG, c, c, 0, .7, ARTEN[I.art][1], 0.0, Vector3(q, 2.6, q), ARTEN[I.art][2]); I.schatz.push_front(c + Vector3(0, .7, 0))
	if r.randf() < .3:      # Rest der pleitegegangenen Baufirma
		var p: Variant = _platz(I, r, 4.5); if p != null: var R := r.randf_range(2.8, 3.8); var d := r.randf() * TAU; _t(I, SCHALE, p, p + Vector3(cos(d) * R, R * .5, sin(d) * R), R, r.randf_range(1.6, 2.4), Welt.BETON, .2); I.schatz.append(p)
	# Höchstens zwei Schätze, dazu ein vergrabener
	while I.schatz.size() > 2: I.schatz.remove_at(r.randi_range(0 if I.schatz[0].y < 16 else 1, I.schatz.size() - 1))
	var v: Variant = _platz(I, r, 1.5, .8, 5.3); if v != null: I.schatz.append(v - Vector3(0, .9, 0))

## Pflanzen, Zutaten und der Platz für einen Bewohner. Einmal je Insel, in kleinen Schritten
func dinge(I: Insel, bis: int) -> bool:
	if I.bereit: return true
	if not I.has_meta("r"):
		var r := RandomNumberGenerator.new(); r.seed = hash(I.g.x * 31 + I.g.y * 7577 + 5); I.set_meta("r", r); var L := []; var A: Array = ARTEN[I.art]
		if I.r > 0: for i in int(A[7] * pow(I.r / 34, 2)): L.append(["baum", A[4][i % A[4].size()], 2.5])
		if I.r > 0: for k: String in A[5]: for i in A[5][k]: L.append([k, k, 1.8])
		for i in I.klecks.size() / 4: for j in 3: L.append(["klecks", i, 1.5])
		I.set_meta("L", L)
	var L: Array = I.get_meta("L"); var r: RandomNumberGenerator = I.get_meta("r")
	while L.size():
		var e: Array = L.pop_back(); var baum: bool = e[0] == "baum"
		for v in 9:
			var x := 0.0; var z := 0.0; var a := r.randf() * TAU; var d := sqrt(r.randf())
			if e[0] == "klecks": var i: int = e[1] * 4; x = I.klecks[i] + cos(a) * d * I.klecks[i + 2] * .5; z = I.klecks[i + 1] + sin(a) * d * I.klecks[i + 2] * .5
			else: x = I.m.x + cos(a) * d * I.r; z = I.m.y + sin(a) * d * I.r
			var h := I.hoehe(x, z); if h < 5.75 or not I.frei(x, z, .7 if baum else .4): continue
			var n := Vector2(I.hoehe(x + .6, z) - I.hoehe(x - .6, z), I.hoehe(x, z + .6) - I.hoehe(x, z - .6)).length() / 1.2; if n > (.55 if baum else .8): continue
			if I.dinge.any(func(q: Array) -> bool: return absf(q[2].x - x) + absf(q[2].z - z) < e[2]): continue
			if e[0] == "klecks": e = ["baum", "b10", 1.5] if r.randf() < .5 else [["saft", "pilz", "honig", "glut", "watte"][r.randi() % 5], "", 1.5]
			if e[1] == "": e[1] = e[0]
			I.dinge.append([e[0], e[1], Vector3(x, h, z), a, r.randf_range(.7, 1.25) if e[0] == "baum" else 1.0]); break
		if Time.get_ticks_usec() > bis: return false
	if I.r > 0 and r.randf() < (.9 if maxi(absi(I.g.x), absi(I.g.y)) == 1 else .55): var w: Variant = _platz(I, r, 4.5, .6); if w != null: I.wer = w; I.dinge = I.dinge.filter(func(q: Array) -> bool: return q[2].distance_to(w) > 4.2)
	I.remove_meta("L"); I.remove_meta("r"); I.bereit = true; return true

# ---------- Brocken rechnen ----------
func hat(c: Vector2i) -> bool: return brocken.has(c) and brocken[c].phase == 9
func hole(c: Vector2i) -> Brocken:
	var b: Brocken = brocken.get(c)
	if b == null:
		b = Brocken.new(); b.c = c; brocken[c] = b
		if c.x >= 0 and c.y >= 0 and c.x < 8 and c.y < 8: b.heim = true; b.phase = 9
		if brocken.size() > 340: _raeum_auf()
	_uhr += 1; b.zuletzt = _uhr; return b
## Vergisst, was am längsten nicht gebraucht wurde, aber nie etwas im Fenster oder direkt daneben
func _raeum_auf() -> void:
	var L := brocken.values().filter(func(b: Brocken) -> bool: return b.c.x < Welt.ecke.x - 3 or b.c.y < Welt.ecke.y - 3 or b.c.x > Welt.ecke.x + 10 or b.c.y > Welt.ecke.y + 10); L.sort_custom(func(a: Brocken, b: Brocken) -> bool: return a.zuletzt < b.zuletzt)
	for i in mini(70, L.size() - 70): brocken.erase(L[i].c)
## Rechnet bis zur Uhrzeit (µs) weiter. true, wenn der Brocken fertig ist
func arbeite(b: Brocken, bis: int) -> bool:
	if b.phase == 9: return true
	var x0 := -51.2 + b.c.x * CM; var z0 := -51.2 + b.c.y * CM; var I := insel(feld(x0 + 6.4, z0 + 6.4)); var V := Welt.V
	if b.phase == 0:
		var mi := Vector2(x0 + 6.4, z0 + 6.4); var da := I.r > 0 and mi.distance_to(I.m) < I.r * 1.3 + 9.1
		for i in range(0, I.klecks.size(), 4): if mi.distance_to(Vector2(I.klecks[i], I.klecks[i + 1])) < I.klecks[i + 2] * 1.35 + 9.1: da = true
		for t in I.teile: if t.hi.x > x0 and t.lo.x < x0 + CM and t.hi.z > z0 and t.lo.z < z0 + CM: b.teile.append(t); da = true
		if not da or I.g == Vector2i.ZERO: b.leer = true; b.phase = 9; return true
		b.h.resize(34 * 34); b.s.resize(65536); b.s.fill(255); b.m.resize(65536); b.tief.resize(1024); b.lo.resize(16); b.lo.fill(99); b.hi.resize(16); b.hi.fill(-1); b.phase = 1
	while b.phase == 1:
		var o := b.i * 34; var z := z0 + (b.i - 1) * V
		for x in 34: b.h[o + x] = I.hoehe(x0 + (x - 1) * V, z)
		b.i += 1
		if b.i == 34:
			b.i = 0; b.phase = 2; var hm := -9.0
			for q in b.h: hm = maxf(hm, q)
			if hm < 2.3 and b.teile.is_empty(): b.leer = true; b.phase = 9; b.s.clear(); b.m.clear(); return true
		if Time.get_ticks_usec() > bis: return false
	var A: Array = ARTEN[I.art]; var oben: int = A[1]; var unter: int = A[2]; var fels: int = A[3]; var strand := Welt.SAND if I.art != SCHNEE else Welt.SCHNEE; var kl := I.r <= 0
	while b.phase == 2:
		var z := b.i; var h := b.h; var s := b.s; var m := b.m; b.s = PackedByteArray(); b.m = PackedByteArray()
		for x in 32:
			var k := x + 1 + (z + 1) * 34; var y := h[k]; var gx := (h[k + 1] - h[k - 1]) / (2 * V); var gz := (h[k + 34] - h[k - 34]) / (2 * V); var bl := (x >> 3) + (z >> 3) * 4; b.tief[x + z * 32] = clampi(int((y - 1.5) * 63.75), 0, 255)
			if y < 2.3:
				if b.hi[bl] >= 0: b.lo[bl] = 0
				continue
			var steil := gx * gx + gz * gz; var f := V / sqrt(1 + steil) / V * 40.0; var top := y / V; var yo := mini(60, int(top) + 4); var i := x + z * 32; var u := i; var fl := int(top) - 8; var sand := y < 6.0 + minf(steil * .4, .6)
			var o := strand if sand else oben if steil < 1.7 or oben == Welt.DUENE else fels; var un := strand if sand else unter if steil < 1.7 else fels
			for l in yo + 1:
				s[u] = clampi(int(128 + (l - top) * f), 1, 255) if l > fl - 4 else 1; m[u] = (o if top - l < 1.9 else un if top - l < 7 else fels) if l > 11 or not sand else strand; u += 1024
			b.lo[bl] = mini(b.lo[bl], maxi(0, int(minf(top, minf(minf(h[k + 1], h[k - 1]), minf(h[k + 34], h[k - 34])) / V)) - 1)); b.hi[bl] = maxi(b.hi[bl], int(top) + 2)
			if minf(minf(h[k + 1], h[k - 1]), minf(h[k + 34], h[k - 34])) < 2.3: b.lo[bl] = 0
		b.s = s; b.m = m; b.i += 1; if b.i == 32: b.i = 0; b.j = 0; b.phase = 3
		if Time.get_ticks_usec() > bis: return false
	while b.phase == 3:
		if b.i >= b.teile.size(): b.phase = 9; b.h.clear(); b.teile.clear(); break
		var t := b.teile[b.i]; var ya := maxi(4, floori(t.lo.y / V)); var ye := mini(61, ceili(t.hi.y / V)); var y := ya + b.j
		if y > ye: b.i += 1; b.j = 0; continue
		var xa := maxi(0, floori((t.lo.x - x0) / V)); var xe := mini(31, ceili((t.hi.x - x0) / V)); var za := maxi(0, floori((t.lo.z - z0) / V)); var ze := mini(31, ceili((t.hi.z - z0) / V)); var s := b.s; var m := b.m; b.s = PackedByteArray(); b.m = PackedByteArray(); var k := t.k; var py := y * V
		if b.j == 0: for bz in range(za >> 3, (ze >> 3) + 1): for bx in range(xa >> 3, (xe >> 3) + 1): b.lo[bx + bz * 4] = mini(b.lo[bx + bz * 4], ya); b.hi[bx + bz * 4] = maxi(b.hi[bx + bz * 4], ye)
		for z in range(za, ze + 1):
			var i := xa + z * 32 + y * 1024; var pz := z0 + z * V
			for x in range(xa, xe + 1):
				var px := x0 + x * V; var d := t.weit(Vector3(px, py, pz))
				if d < 1.3:
					var v := s[i]; var e := (v - 128) / 100.0      # Meter, bei 40 Schritten je Zelle
					if t.t == LOCH:
						var w := -d; var q := maxf(k - absf(e - w), 0) / k; var n := maxf(e, w) + q * q * k * .25; if n > e: s[i] = clampi(int(128 + n * 100), 1, 255)
					else:
						var q := maxf(k - absf(e - d), 0) / k if k > 0 else 0.0; var n := minf(e, d) - q * q * k * .25
						if n < e:
							s[i] = clampi(int(128 + n * 100), 1, 255)
							if d < e:
								var mm := t.m
								if t.m2 != t.m:
									match t.t:
										HUT: if fposmod(px * .55 + sin(pz * 1.3), 1.0) < .18 and py > t.a.y + .3: mm = t.m2
										FLIEG: if py < t.a.y - .1: mm = t.m2 if py > t.a.y - 1.4 else fels
										_: if fposmod(py * .7 + (atan2(pz - t.a.z, px - t.a.x)) / TAU * 1.0, 1.0) < .5: mm = t.m2
								m[i] = mm
				i += 1
		b.s = s; b.m = m; b.j += 1
		if Time.get_ticks_usec() > bis: return false
	return true
