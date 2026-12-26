class_name Kante
extends Node3D
## Ein Würfel, der alles eckig machen will. Kullert über seine Kante auf den Urklecks zu und beißt sich durch, was im Weg steht.
## Gerechnet wird nur einmal je Schritt (zwei Strahlen), dazwischen läuft die Bewegung von selbst
enum {DENKT, ROLLT, BEISST, FLIEGT, KLEBT, FRISST}
const GROESSE := [.95, 1.3, 2.0]
const LEBEN := [2.0, 5.0, 13.0]
const MURMELN := [1, 3, 8]
var n: Nacht
var w: Welt
var art := 0
var s := .85
var leben := 2.0
var voll := 2.0
var tut := DENKT
var ph := 0.0
var dauer := .4
var von := Vector3.ZERO
var nach := Vector3.ZERO
var v := Vector3.ZERO             # Flug nach einem Stoß
var richt := Vector3.FORWARD
var klebt := 0.0
var leicht := 0.0                 # von Wolkenwatte getroffen: schwebt hilflos
var tempo := 1.0
var getroffen := 0.0
var maul := Vector3.ZERO
var um := 0                       # so viele Schritte noch am Hindernis entlang
var _bogen := 0.0
var _leib := MeshInstance3D.new()
var _auge := MeshInstance3D.new()
var _rund := -1
static var _netz := {}

static func netz(art_: int, rund: int) -> ArrayMesh:
	var k := "%d%d" % [art_, rund]; if _netz.has(k): return _netz[k]
	var F: Array = [["7a80b4", "989ecb"], ["686da2", "8a90c4"], ["555988", "787eb6"]][art_]; var b := Bau.new(); var r: float = [.03, .13, .27][rund]; b.box(Vector3.ZERO, Vector3.ONE * .96, Color(F[0]), r, 1 if rund == 0 else 3)
	var q := .62 - rund * .1; for i in 6: var d := Vector3.ZERO; d[i / 2] = 1.0 if i % 2 else -1.0; var g := Vector3.ONE * q; g[i / 2] = .08; b.box(d * .47, g, Color(F[1]), .02)
	_netz[k] = b.mesh(); return _netz[k]
static func augen() -> ArrayMesh:
	if _netz.has("a"): return _netz.a
	var b := Bau.new(); var R := Bau.lampe("ff5a3c")
	for z: float in [.52, -.52]:      # vorn und hinten ein Gesicht, damit man sie immer erkennt
		for x: float in [-.2, .2]: b.box(Vector3(x, .1, z), Vector3(.17, .13, .05), R, .012)
		b.box(Vector3(0, -.2, z), Vector3(.42, .065, .05), R, .012)
	_netz.a = b.mesh(); return _netz.a
func _init(nacht: Nacht, art_: int, p: Vector3, staerke := 1.0) -> void:
	n = nacht; w = n.w; art = art_; s = GROESSE[art]; voll = LEBEN[art] * staerke; leben = voll; position = p; von = p; nach = p
	for o: MeshInstance3D in [_leib, _auge]: o.material_override = n.g.de.mat; o.scale = Vector3.ONE * s; o.position.y = s * .5; o.visibility_range_end = 95; add_child(o)
	_auge.mesh = augen(); _auge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _aussehen()
func _aussehen() -> void: var r := clampi(int((1 - leben / voll) * 3), 0, 2); if r != _rund: _rund = r; _leib.mesh = netz(art, r)
func mitte() -> Vector3: return position + (richt * s * ph if tut == ROLLT else Vector3.ZERO) + Vector3(0, s * .5, 0)

## Schaden macht rund. Rückgabe: ist geplatzt
func triff(x: float) -> bool:
	if leben <= 0: return true
	leben -= x; getroffen = .18; _aussehen()
	if leben <= 0: n.geplatzt(self); return true
	return false
func stoss(d: Vector3) -> void:
	if tut == ROLLT: position = position.lerp(nach, ph)
	v = d / (.8 + s * .35); tut = FLIEGT; _still()
func _still() -> void: _leib.transform = Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3(0, s * .5, 0)); _auge.position = _leib.position; _auge.scale = Vector3.ONE * s

func schritt(dt: float) -> void:
	getroffen = maxf(0, getroffen - dt); var z := 1.0 + getroffen * sin(n.g.t * 60) * .9
	if leicht > 0: leicht -= dt; position.y += (.9 if leicht > .4 else -4.0) * dt; rotation.x = sin(n.g.t * 3) * .4; if leicht <= 0: rotation.x = 0; v = Vector3.ZERO; tut = FLIEGT
	if leicht > 0: return
	if klebt > 0: klebt -= dt; _leib.scale = Vector3(s * (1 + sin(n.g.t * 22) * .03), s * z, s); return
	match tut:
		DENKT: ph -= dt; _leib.scale = Vector3.ONE * s * z; if ph <= 0: _denke()
		ROLLT:
			ph += dt / dauer * tempo
			if ph >= 1:
				position = nach; ph = .07 + .05 * s; tut = DENKT; _still()
				if n.g.sp.position.distance_to(position) < 16: Sfx.play("rumms", -26 + art * 5, 1.7 - s * .4)
			else:
				var k := ph * ph * (3 - 2 * ph); position.y = lerpf(von.y, nach.y, k); var a := k * PI / 2; var d := Vector3(0, .5, -.5) * s; var c := Vector3(0, d.y * cos(a) - d.z * sin(a), d.y * sin(a) + d.z * cos(a)); _leib.transform = Transform3D(Basis(Vector3.RIGHT, a) * Basis.from_scale(Vector3.ONE * s * z), c + Vector3(0, 0, s * .5)); _auge.position = Vector3(0, c.y, k * s); _auge.scale = Vector3(s, s * maxf(.02, absf(k * 2 - 1)), s)
		BEISST:
			ph += dt; var k := sin(minf(1, ph / dauer) * PI); _leib.position.z = k * s * .22; _auge.position.z = _leib.position.z; _leib.scale = Vector3(s, s * (1 + k * .12), s)
			if ph > dauer: _still(); tut = DENKT; ph = .1; n.biss(self)
		FRISST:
			ph += dt; _leib.position.y = s * .5 + absf(sin(ph * 9)) * .25; _auge.position.y = _leib.position.y
			if ph > 1.1: ph = 0; n.frisst(self)
			if Vector2(position.x - n.ort.x, position.z - n.ort.z).length() > n.radius() + s * .8 + .5 or n.eckig: tut = DENKT; ph = .2; _still()
		FLIEGT:
			v.y -= 16 * dt; var p := position + v * dt; var b := boden(p.x, p.z, maxf(p.y, position.y) + .6)
			if w.abstand(Vector3(p.x, p.y + s * .5, p.z)) < .1 and v.y > -6: p.x = position.x; p.z = position.z; v.x *= -.4; v.z *= -.4
			position = p; if p.y <= b: position.y = b; if v.y < -7: v.y *= -.35; v.x *= .5; v.z *= .5
			else: tut = DENKT; ph = .35
func boden(x: float, z: float, von_y: float) -> float: var h: Variant = w.strahl(Vector3(x, von_y, z), Vector3.DOWN, 14.0); return maxf(h.y if h != null else 0.0, Welt.WASSER - s * .3)
func _denke() -> void:
	if not Welt.drin(position, 3): n.weg(self); return
	var zi := n.ort; var sp := n.g.sp; var du := Vector2(sp.position.x - position.x, sp.position.z - position.z).length()
	if not sp.faehrt and du < 5.5 and absf(sp.position.y - position.y) < 2.5 and n.schonzeit <= 0 and randf() < .75: zi = sp.position
	var d := Vector3(zi.x - position.x, 0, zi.z - position.z); var l := d.length()
	if zi == n.ort and l < n.radius() + s * .75: richt = d / maxf(.01, l); rotation.y = atan2(richt.x, richt.z); tut = FRISST; ph = 0; return
	d /= maxf(.01, l); if um > 0: um -= 1; d = d.rotated(Vector3.UP, _bogen)
	richt = d; rotation.y = atan2(d.x, d.z); var a := position + Vector3(0, minf(.65, s * .6), 0); var t: Variant = w.strahl(a, d, s * .5 + s + .15); von = position
	if t != null:      # etwas im Weg: gebaut oder steiler Fels?
		var m := w.stoff(t + d * .2); var hoch := w.abstand(t + d * .45 + Vector3(0, 1.0, 0)) < .1
		if Welt.GEB[m] or hoch and m != Welt.GRAS: maul = t; n.pralle(self, m); return
		if hoch and boden(position.x + d.x * s, position.z + d.z * s, position.y + 3.4) - position.y > 2.4: _seitlich(); return
	nach = position + d * s; nach.y = boden(nach.x, nach.z, position.y + 3.0); if nach.y - position.y > 2.6: _seitlich(); return
	tut = ROLLT; ph = 0; dauer = .3 + .13 * s; if position.y - nach.y > 1.5: dauer += .2
func _seitlich() -> void: um = 3; _bogen = 1.2 if randf() < .5 else -1.2; tut = DENKT; ph = .15
func beisse(d: float) -> void: tut = BEISST; ph = 0; dauer = d
