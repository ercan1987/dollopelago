class_name Wildnis
extends Node3D
## Alles, was auf den fernen Inseln lebt und steht: Fernsicht, Pflanzen, Gras, Bewohner, Schätze. Wird rund um den Spieler auf- und abgebaut
const SICHT := 330.0              # so weit sieht man Inseln am Horizont
const NAH := 78.0                 # ab hier (vom Ufer) stehen echte Pflanzen
const KRONE := {"b0": "ff9a76", "b1": "5fb58a", "b2": "e77fa3", "b3": "4a9a90", "b4": "8f7fd0", "b5": "fdf0f6", "b6": "4a3a52", "b7": "3f8f86", "b8": "6fb06a", "b9": "a98af0", "b10": "6cc06a"}
const NAMEN := ["Pippa", "Knut", "Olga", "Fiete", "Wanda", "Bosse", "Ilse", "Momo", "Hugo", "Trude", "Jepp", "Lotte", "Zappo", "Gerda", "Kalle", "Minka", "Rufus", "Elli", "Bert", "Nele", "Otto", "Suse", "Piet", "Frieda"]
const HUETE := ["helm", "suedwester", "blume", "imker", "brille", "zopf"]
var g: Spiel
var w: Welt
var fern := {}                    # Feld -> MeshInstance3D
var an := {}                      # Feld -> {gruppen, wer, truhen}
var besucht := {}                 # Feld -> 1 (Heimat zählt nicht)
var truhen_auf := {}              # "x,z,i" -> true
var haeuser := {}                 # Feld -> Ort des Bewohners mit Haus
var titel := ""
var titel2 := ""
var titel_t := 0.0
var _mat := ShaderMaterial.new()
var _bau := {}                    # laufende Fernsicht
var _t := 0.0
var _dicht := Rect2()
var _truhe: ArrayMesh
var hier := Vector2i.ZERO

func bau(spiel: Spiel) -> void:
	g = spiel; w = g.w; var s := Shader.new(); s.code = (load("res://shaders/boden.gdshader") as Shader).code.replace("//FERN", "if (wo.x > dicht.x && wo.z > dicht.y && wo.x < dicht.z && wo.z < dicht.w) discard;").replace("uniform float nacht", "uniform vec4 dicht = vec4(0.0);\nuniform float nacht"); _mat.shader = s; _mat.set_shader_parameter("rau", Welt.rauschbild())
	var k := Bau.new(); var G := Bau.lampe("ffd34d"); k.ball(Vector3(0, .42, 0), Vector3(.46, .42, .46), Color("ff7a5c"), 18); k.lathe(Vector3(0, .42, 0), [[.44, -.07], [.5, -.05], [.5, .05], [.44, .07]], G, 20); k.ball(Vector3(0, .44, .47), Vector3(.12, .14, .07), G, 10); k.ball(Vector3(0, .87, 0), Vector3.ONE * .09, G, 9)
	for i in 5: k.ball(Vector3(cos(i * 1.257) * .33, .68, sin(i * 1.257) * .33), Vector3.ONE * .07, Color("fdf6ea"), 7)
	_truhe = k.mesh()

func ufer(I: Archipel.Insel, p: Vector3) -> float: return Vector2(p.x, p.z).distance_to(I.m) - I.r
func schritt(dt: float, us: int) -> void:
	titel_t -= dt; _t -= dt; var p := g.sp.position; var bis := Time.get_ticks_usec() + us
	if _dicht != w.dicht: _dicht = w.dicht; _mat.set_shader_parameter("dicht", Vector4(_dicht.position.x, _dicht.position.y, _dicht.end.x, _dicht.end.y))
	if _bau: _baue_fern(bis)
	elif _t < 0:
		_t = .25; var f := Archipel.feld(p.x, p.z); var beste := INF; var wahl: Variant = null
		for z in range(-3, 4): for x in range(-3, 4):
			var q := f + Vector2i(x, z); if q == Vector2i.ZERO or fern.has(q): continue
			var d := (Vector2(q) * 128.0).distance_to(Vector2(p.x, p.z)); if d < SICHT and d < beste: beste = d; wahl = q
		if wahl != null: _bau = {"g": wahl, "ph": 0, "i": 0}; _t = 0
		for q: Vector2i in fern.keys(): if (Vector2(q) * 128.0).distance_to(Vector2(p.x, p.z)) > SICHT + 60: fern[q].queue_free(); fern.erase(q)
		for z in range(-1, 2): for x in range(-1, 2):
			var q := f + Vector2i(x, z); if q == Vector2i.ZERO or an.has(q): continue
			var I := w.arch.insel(q); if I.bereit and ufer(I, p) < NAH: _an(I); return
		for q: Vector2i in an.keys(): if ufer(w.arch.insel(q), p) > NAH + 25: _aus(q)
		_ankunft(f, p)
	_truhen(dt, p)

## Neue Insel betreten?
func _ankunft(f: Vector2i, p: Vector3) -> void:
	var I := w.arch.insel(f); var da := ufer(I, p) < -1.0 if f != Vector2i.ZERO else Vector2(p.x, p.z).length() < 24
	if not da or hier == f or I.r <= 0 and f != Vector2i.ZERO: return
	hier = f; titel = I.name_; titel_t = 5.0; titel2 = "Willkommen zu Hause" if f == Vector2i.ZERO else Archipel.ARTEN[I.art][0]
	if f != Vector2i.ZERO and not besucht.has(f): besucht[f] = 1; titel2 += ". Neu entdeckt!"; Sfx.play("auftrag", -3); g.au.erfolg("fern", besucht.size()); g.brumm(40)

# ---------- Fernsicht ----------
## Jede Insel bekommt ein grobes Netz aus einem Stück: Boden im 2-Meter-Raster, Bausteine und Bäume als einfache Körper
func _baue_fern(bis: int) -> void:
	var b := _bau; var I := w.arch.insel(b.g)
	if b.ph == 0:
		if not w.arch.dinge(I, bis): return
		b.ph = 1; b.i = 0; b.n = ceili((I.r * 1.12 if I.r > 0 else 1.0)) + 1; b.h = PackedFloat32Array(); b.k = Bau.new(); b.uv = PackedVector2Array(); if I.r <= 0: b.ph = 3; b.i = 0
	var n: int = b.n; var s := 2.0; var x0 := I.m.x - n * s * .5; var z0 := I.m.y - n * s * .5; var k: Bau = b.k; var uv: PackedVector2Array = b.uv; var A: Array = Archipel.ARTEN[I.art]
	while b.ph == 1:
		for x in n + 1: b.h.append(I.hoehe(x0 + x * s, z0 + b.i * s))
		b.i += 1; if b.i > n: b.ph = 2; b.i = 0
		if Time.get_ticks_usec() > bis: return
	while b.ph == 2:
		var z: int = b.i; var h: PackedFloat32Array = b.h; var e := n + 1
		for x in e:
			var i: int = x + z * e; var y := h[i]; var gx := (h[mini(i + 1, h.size() - 1)] - h[maxi(i - 1, 0)]) / (2 * s); var gz := (h[mini(i + e, h.size() - 1)] - h[maxi(i - e, 0)]) / (2 * s); var st := gx * gx + gz * gz
			var m: int = (Welt.SCHNEE if I.art == Archipel.SCHNEE else Welt.SAND) if y < 6.0 + st * .4 else A[1] if st < 1.7 else A[3]; var c := Welt.PAL[m]
			k.v.append(Vector3(x0 + x * s, y - .12, z0 + z * s)); k.n.append(Vector3(-gx, 1, -gz).normalized()); k.c.append(Color(c.x, c.y, c.z, 1)); uv.append(Vector2(Welt.GLUEHT[m], Welt.ART[m]))
			if x and z and maxf(maxf(y, h[i - 1]), maxf(h[i - e], h[i - e - 1])) > 4.3: k.ix.append_array([i - e - 1, i - e, i - 1, i - e, i, i - 1])
		b.i += 1; if b.i > n: b.ph = 3; b.i = 0
		if Time.get_ticks_usec() > bis: return
	while b.ph == 3:      # Kleckse
		if b.i >= I.klecks.size(): b.ph = 4; b.i = 0; break
		var c := Welt.PAL[A[1]]; var i: int = b.i; k.lathe(Vector3(I.klecks[i], 4.2, I.klecks[i + 1]), [[I.klecks[i + 2] * .92, 0], [I.klecks[i + 2] * .72, 1.2], [I.klecks[i + 2] * .4, I.klecks[i + 3] - 2.7], [0, I.klecks[i + 3] - 2.6]], Color(c.x, c.y, c.z), 12); _uv(uv, k, A[1]); b.i += 4
	while b.ph == 4:
		if b.i >= I.teile.size(): b.ph = 5; b.i = 0; break
		_teil(k, I.teile[b.i]); _uv(uv, k, I.teile[b.i].m); b.i += 1
		if Time.get_ticks_usec() > bis: return
	while b.ph == 5:
		if b.i >= I.dinge.size(): b.ph = 6; break
		var d: Array = I.dinge[b.i]; b.i += 1; if d[0] != "baum": continue
		var p: Vector3 = d[2]; var q: float = d[4]; var c := Color(KRONE[d[1]]); k.lathe(p - Vector3(0, .3, 0), [[.2 * q, 0], [.12 * q, 2.5 * q]], Color("7a5a58") if d[1] != "b8" else c, 4)
		if d[1] == "b7": k.lathe(p + Vector3(0, .6 * q, 0), [[1.1 * q, 0], [0, 3.6 * q]], c, 6)
		elif d[1] == "b10": k.ball(p + Vector3(0, 3.3 * q, 0), Vector3(1.5, .35, 1.5) * q, c, 6)
		elif not d[1] in ["b6", "b8"]: k.ball(p + Vector3(0, 2.9 * q, 0), Vector3(1.2, 1.15, 1.2) * q, c, 7)
		_uv(uv, k, Welt.BETON)
		if Time.get_ticks_usec() > bis: return
	var o := MeshInstance3D.new(); fern[b.g] = o; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); _bau = {}
	if k.v.is_empty(): return
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = k.v; a[Mesh.ARRAY_NORMAL] = k.n; a[Mesh.ARRAY_COLOR] = k.c; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = k.ix; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); o.mesh = am; o.material_override = _mat
func _uv(uv: PackedVector2Array, k: Bau, m: int) -> void:
	var a := uv.size(); uv.resize(k.v.size()); var q := Vector2(Welt.GLUEHT[m], Welt.ART[m])
	for i in range(a, uv.size()): uv[i] = q
func _teil(k: Bau, t: Archipel.Teil) -> void:
	var f := Welt.PAL[t.m]; if t.m2 != t.m and t.t == Archipel.KAP: f = f.lerp(Welt.PAL[t.m2], .5)
	var c := Color(f.x, f.y, f.z)
	match t.t:
		Archipel.KAP: var e := t.b - t.a; var l := e.length(); var y := e / l; var x := y.cross(Vector3.BACK if absf(y.z) < .9 else Vector3.RIGHT).normalized(); k.lathe(t.a, [[t.ra, 0], [t.rb, l], [t.rb * .7, l + t.rb * .7], [0, l + t.rb]], c, 7, Basis(x, y, x.cross(y)))
		Archipel.ELLI: k.ball(t.a, t.q, c, 9)
		Archipel.HUT: k.lathe(t.a, [[0, 0], [t.q.x * .98, .05], [t.q.x * .8, t.q.y * .62], [t.q.x * .45, t.q.y * .9], [0, t.q.y]], c, 12)
		Archipel.SCHALE: k.ball(t.a, Vector3.ONE * (t.ra + .3), c, 12)
		Archipel.FLIEG: k.lathe(t.a, [[0, -t.q.y], [t.q.x * .6, -t.q.y * .75], [t.q.x, 0], [t.q.x * .93, t.rb], [0, t.rb]], c, 14)

# ---------- Nahe Inseln ----------
func _an(I: Archipel.Insel) -> void:
	var key := "%d,%d" % [I.g.x, I.g.y]; var e := {"key": key, "truhen": []}; an[I.g] = e; g.de.insel_an(key, I.dinge)
	for i in I.schatz.size():
		var tk := "%s,%d" % [key, i]; if truhen_auf.has(tk): continue
		var o := MeshInstance3D.new(); o.mesh = _truhe; o.material_override = g.de.mat; o.position = I.schatz[i]; o.rotation.y = i * 2.0; o.visibility_range_end = 90; add_child(o); e.truhen.append({"n": o, "key": tk, "tief": i == I.schatz.size() - 1, "sitzt": false, "f": 0.0, "truhe": true, "I": I})
	if I.wer != null:
		var r := RandomNumberGenerator.new(); r.seed = hash(key); var na: String = NAMEN[posmod(I.g.x * 5 + I.g.y * 11, NAMEN.size())]; var hut: String = HUETE[r.randi() % HUETE.size()]
		var x := Kiesel.new(["8fd0c0", "f0b0c0", "b8a8f0", "ffd080", "a0c8f0", "f09a80", "b8d880"][r.randi() % 7], hut, r.randf_range(.8, 1.15), g.de.mat); x.name_ = na; x.wild = I.g; var p: Vector3 = haeuser.get(I.g, I.wer); x.position = p + Vector3(0, .2, 0); x.heim = Vector2(p.x, p.z); x.hat_haus = haeuser.has(I.g)
		var L: Array = Array(range(6, 16)); var a: int = L[r.randi() % L.size()]; var b: int = L[r.randi() % L.size()]; var fern_ := maxi(absi(I.g.x), absi(I.g.y)); var m := Welt.knete(a, b) if fern_ > 1 or r.randf() < .5 else a
		x.wunsch = {"m": m, "t": ["Ich wünsch mir ein Haus aus %s!", "Hier wohnt sonst keiner. Baust du mir ein Haus aus %s?", "Ein Haus aus %s, das wär was!"][r.randi() % 3] % Welt.NAME[m]}; add_child(x); g.leute.append(x); e.wer = x
func _aus(q: Vector2i) -> void:
	var e: Dictionary = an[q]; g.de.insel_aus(e.key); for t: Dictionary in e.truhen: t.n.queue_free()
	if e.has("wer"): g.leute.erase(e.wer); e.wer.queue_free()
	an.erase(q)

# ---------- Schätze ----------
func _truhen(dt: float, p: Vector3) -> void:
	for q: Vector2i in an:
		for t: Dictionary in an[q].truhen:
			var o: MeshInstance3D = t.n; var d := o.position.distance_to(p); if d > 34 or not Welt.drin(o.position): continue
			if not t.sitzt:      # auf den echten Boden stellen
				t.sitzt = true
				if not t.tief: var h: Variant = w.strahl(o.position + Vector3(0, 1.4, 0), Vector3.DOWN, 8.0); if h != null and w.abstand(o.position + Vector3(0, 1.4, 0)) > .1: o.position = h
			t.f -= dt
			if t.f < 0: t.f = .5 if t.tief else .28; var h := o.position + Vector3(randf_range(-.4, .4), 1.7 if t.tief else .6, randf_range(-.4, .4)); g.funke(h, Vector3(0, 1.3, 0), 1000 + Welt.LEUCHT, .9)
			if d < 1.7 and w.abstand(o.position + Vector3(0, .5, 0)) > -.25: _oeffne(q, t); return
func _oeffne(q: Vector2i, t: Dictionary) -> void:
	truhen_auf[t.key] = true; an[q].truhen.erase(t); var o: Vector3 = t.n.position; t.n.queue_free(); var r := RandomNumberGenerator.new(); r.seed = hash(t.key) + 7; var fern_ := maxi(absi(q.x), absi(q.y)); var m := -2
	for v in 20:
		m = Welt.knete(r.randi_range(5, 15), r.randi_range(5, 15))
		if fern_ > 1 and r.randf() < .6: m = Welt.knete(m, r.randi_range(5, 15))
		if m > 21 and not g.entdeckt.has(m): break
	if m < 5: m = Welt.GUMMI
	g.lager[m] = g.lager.get(m, 0) + 900; g.mat = m; g.neu_entdeckt(m); g.hud.fund(m, "Schatz! 900 mal"); Sfx.play("sieg", -3); Sfx.play("schluessel", -4); g.brumm(80); g.au.erfolg("schatz", truhen_auf.size()); g.nacht_.streu(o + Vector3(0, .8, 0), 6); g.sich = 99
	for i in 44: g.funke(o + Vector3(0, .5, 0), Vector3(randf_range(-3, 3), randf_range(3, 8), randf_range(-3, 3)), m if i % 2 else Welt.LEUCHT, 1.4)

func haus_fertig(x: Kiesel) -> void: haeuser[x.wild] = x.position; g.au.erfolg("nachbar", haeuser.size())
func sichern() -> Dictionary: return {"besucht": besucht, "truhen": truhen_auf, "haeuser": haeuser}
func laden(d: Dictionary) -> void: besucht = d.get("besucht", {}); truhen_auf = d.get("truhen", {}); haeuser = d.get("haeuser", {})
