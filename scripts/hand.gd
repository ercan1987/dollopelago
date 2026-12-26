class_name Hand
extends RefCounted
## Fingersteuerung am Handy. Linker Daumen läuft, rechts wischen schaut um.
## Antippen benutzt das Werkzeug genau an dieser Stelle, Finger liegen lassen saugt dort.
## Ein festgesetztes Stück lässt sich anfassen: mit einem Finger schieben, mit zwei Fingern größer ziehen und drehen
const RUHE := 11.0                 # so weit darf ein Finger rutschen und gilt noch als Tipp
const KURZ := .25                  # bis hierher ist es ein Tipp des linken Daumens
const LANG := .40                  # ab hier ist es Halten. Vorher füllt sich sichtbar ein Ring
const RADIUS := 54.0               # Weg des Sticks bis zum vollen Tempo
var g: Spiel
var F := {}                        # Finger: Nummer -> {art, o: Anfang, p: jetzt, t: seit wann, zog: hat sich bewegt}
var zeig: Variant = null           # zeigt ein Finger in die Welt, wird dorthin gezielt statt in die Bildmitte
var tritt := 0.0                   # Gas oder Bremse
var _wisch := Vector2.ZERO
var _puls := 0.0                   # so lange drückt ein Tipp noch das Werkzeug
var _bild := 0
var _rest := 0
var _such := 0.0                   # ein Tipp auf ein Bauwerk wartet, bis es erkannt ist
var _fern := 0.0
var _zwei := {}
var _takt := 0

func hat(art: String) -> bool:
	return F.values().any(func(f: Dictionary) -> bool: return f.art == art)
func finger(art: String) -> Dictionary:
	for f: Dictionary in F.values():
		if f.art == art: return f
	return {}
func los() -> void:
	F.clear()
	zeig = null
	tritt = 0.0
	_puls = 0.0
	_such = 0.0
	_rest = 0
	_wisch = Vector2.ZERO
	_zwei = {}
	g.stick = Vector2.ZERO
	g.spruehen = false
	g.saugen = false

# ---------- Finger auf dem Schirm ----------
func _stickfeld(p: Vector2) -> bool:
	var s := g.hud.size
	var quer := s.x > s.y
	var x := p.x if not g.einst.links else s.x - p.x
	return x < s.x * (.38 if quer else .5) and p.y > s.y * (.3 if quer else .5)
func _welt() -> Array:
	return F.keys().filter(func(i: int) -> bool: return F[i].art in ["blick", "stueck"])
func runter(i: int, p: Vector2) -> void:
	if g.stand != "spiel":
		g.hud.tippe(p)
		return
	var f := {"art": "", "o": p, "p": p, "t": 0.0, "zog": false, "n": ""}
	var k := g.hud.knopf_bei(p)
	match k:
		"spr":
			f.art = k
			_ende_tipp()
			g.spruehen = true
		"sau":
			f.art = k
			_ende_tipp()
			g.saugen = true
		"hopp":
			f.art = k
			g.hopp()
			g.brumm(12)
		"gas", "brems":
			f.art = k
		"": _in_die_welt(i, f)
		_:
			g.hud.tippe(p)
			g.brumm(8)
			if k.left(3) in ["fe-", "fe+", "mo-", "mo+"]:
				f.art = "wieder"
				f.n = k
			else: f.art = "nichts"
	F[i] = f
	_pedal()
func _in_die_welt(i: int, f: Dictionary) -> void:
	var fest := not g.fo.fest.is_empty()
	var da := _welt()
	if fest and da.is_empty() and hat("stick"):      # zwei Finger fast zugleich auf dem Stück sind ein Griff, kein Laufen
		for j: int in F:
			if F[j].art == "stick" and not F[j].zog and F[j].t < .2:
				F[j].art = "blick"
				g.stick = Vector2.ZERO
				da = [j]
	if da.size() and (fest or not _stickfeld(f.p)) and not hat("zwei"):
		F[da[0]].art = "zwei"
		F[da[0]].zog = true
		f.art = "zwei"
		f.zog = true
		_zwei = {"a": da[0], "b": i, "neu": true}
		return
	if fest:
		var gr := fass(f.p)
		if gr:
			f.art = "stueck"
			f.griff = gr
			g.brumm(10)
			return
	if _stickfeld(f.p) and not hat("stick"):
		f.art = "stick"
		g.stick_o = f.p
		g.stick = Vector2.ZERO
	else: f.art = "blick"
func ziehe(i: int, p: Vector2, rel: Vector2) -> void:
	if not F.has(i): return
	var f: Dictionary = F[i]
	f.p = p
	var war: bool = f.zog
	if p.distance_to(f.o) > RUHE: f.zog = true
	match f.art:
		"stick":
			var d := p - g.stick_o
			if d.length() > RADIUS * 1.25: g.stick_o = p - d.normalized() * RADIUS * 1.25      # der Stick kommt mit
			d = (p - g.stick_o) / RADIUS
			var l := clampf((d.length() - .12) / .8, 0, 1)
			g.stick = Vector2(d.x, -d.y).normalized() * l
		"blick":
			if f.zog and war: _wisch += rel
		"spr", "sau": _wisch += rel * .8
		"halt": zeig = p
		"stueck":
			if f.zog: schiebe(f.griff, p)
		"wieder":
			if p.distance_to(f.o) > 40: f.art = "nichts"
func hoch(i: int) -> void:
	if not F.has(i): return
	var f: Dictionary = F[i]
	F.erase(i)
	match f.art:
		"spr": g.spruehen = false
		"sau": g.saugen = false
		"stick":
			g.stick = Vector2.ZERO
			if not f.zog and f.t < KURZ: tipp(f.p)
		"halt":
			g.saugen = false
			g.spruehen = false
			_rest = 2
		"blick":
			if not f.zog: tipp(f.p)
		"zwei":
			_zwei = {}
			for j: int in F: if F[j].art == "zwei": F[j].art = "blick"
	_pedal()
func _pedal() -> void:
	tritt = (1.0 if hat("gas") else 0.0) - (1.0 if hat("brems") else 0.0)

# ---------- Tippen ----------
func tipp(p: Vector2) -> void:
	if g.stand != "spiel" or g.sp.faehrt or g.spruehen or g.saugen: return
	if g.fo.fest:
		schiebe({"teil": "m", "ab": Vector2.ZERO}, p)
		g.brumm(10)
		return
	zeig = p
	_rest = 0
	_bild = 0
	_fern = 0.0
	g.hud._sag_t = minf(g.hud._sag_t, .2)
	g.fo._halt_ = {}      # angetippt zählt, nicht die Vorschau in der Bildmitte
	g.fo.plan = {}
	if g.fo.form() in ["versetzen", "kopieren", "fahrzeug"] and g.fo.last.is_empty(): _such = 1.2
	else: _drueck()
func _drueck() -> void:
	_such = 0.0
	_bild = 0
	_puls = {Former.MALEN: .16, Former.PINSEL: .22}.get(g.fo.art(), .03)
	g.spruehen = true
func _ende_tipp() -> void:
	_puls = 0.0
	_such = 0.0
	_rest = 0
	zeig = null
	for f: Dictionary in F.values(): if f.art == "halt": f.art = "nichts"
	g.spruehen = false
	g.saugen = false
func _halte(f: Dictionary) -> void:
	if g.fo.fest or g.fo.last or g.spruehen or g.saugen:
		f.zog = true
		return
	_ende_tipp()
	f.art = "halt"
	zeig = f.p
	if g.fo.art() == Former.PINSEL and _kante(f.p) == null: g.spruehen = true
	else: g.saugen = true
	g.brumm(20)

# ---------- Jedes Bild ----------
func schritt(dt: float) -> void:
	for f: Dictionary in F.values():
		f.t += dt
		if f.art == "blick" and not f.zog and f.t > LANG: _halte(f)
		if f.art == "wieder" and f.t > .4:
			f.t = .31
			g.hud.tippe(f.o)
	if _zwei: _kneife()
	_umsehen(dt)
	if _such > 0:
		_such -= dt
		_bild += 1
		var pl := g.fo.plan
		if pl.has("ding") or _bild > 8 and not pl.has("grund") or _such <= 0: _drueck()
	elif _puls > 0:
		_bild += 1
		if _bild > 2:
			_puls -= dt
			if _puls <= 0:
				g.spruehen = false
				_rest = 3
	elif _rest > 0:
		_rest -= 1
		if _rest == 0:
			zeig = null
			if g.fo.fest.is_empty() and g.jobs.is_empty() and g.fo.last.is_empty() and not g.fo.ok and g.fo.text != "": g.hud.sage(g.fo.text)
	# Zu weit weg zum Saugen: einmal Bescheid sagen
	if g.saugen and g.gegen.is_empty() and g.nacht_.visier == null and (g.ziel == null or g.sp.auge().distance_to(g.ziel) > 7.5):
		var alt := _fern
		_fern += dt
		if alt < .5 and _fern >= .5: g.hud.sage("Zu weit weg. Geh näher ran")
	elif not g.saugen: _fern = 0.0
	g.sp.weg = not g.fo.fest.is_empty()
	# Die Pistole zeigt dorthin, wo der Finger ist
	var r := g.sp.cam.global_basis.inverse() * strahl(g.sp.blick())
	var soll := Vector3(asin(clampf(r.y, -1, 1)), atan2(-r.x, -r.z), 0) * .75
	g.sp.geraet.rotation = g.sp.geraet.rotation.lerp(soll, 1 - exp(-dt * 16))
## Langsam wischen zielt genau, schnell wischen dreht weit
func _umsehen(dt: float) -> void:
	var s := g.hud.size
	var stufe: float = [.7, 1.0, 1.45][g.einst.blick] * (.88 if s.y > s.x else 1.0)
	if _wisch != Vector2.ZERO:
		var k := lerpf(.0042, .0118, smoothstep(140, 1500, _wisch.length() / maxf(dt, .004)))
		g.sp.schaue(_wisch * Vector2(1, .8) * k * stufe)
		_wisch = Vector2.ZERO
	for f: Dictionary in F.values():
		if f.art == "spr" or f.art == "sau":      # der Daumen klebt in der Ecke: weit weg vom Knopf dreht es von selbst weiter
			var d: Vector2 = f.p - f.o
			var l := d.length()
			if l > 56: g.sp.schaue(d / l * minf(1, (l - 56) / 70) * Vector2(1.9, 1.1) * stufe * dt)
		elif f.art == "halt":
			var x := maxf(0, 1 - f.p.x / 70) - maxf(0, 1 - (s.x - f.p.x) / 70)
			if x != 0: g.sp.schaue(Vector2(-x * 1.4 * stufe * dt, 0))
	_hilf(dt)
## Zielhilfe: beim Sprühen und Saugen zieht es sanft zur nächsten Kante
func _hilf(dt: float) -> void:
	if zeig != null or not (g.spruehen or g.saugen) or g.nacht_.kanten.is_empty() or g.fo.fest or g.fo.start != null: return
	var a := g.sp.auge()
	var r := g.sp.blick()
	var best: Variant = null
	var bw := .30
	for k in g.nacht_.kanten:
		var d := k.mitte() - a
		if d.length() > 13: continue
		var w := r.angle_to(d.normalized())
		if w < bw:
			bw = w
			best = d.normalized()
	if best == null: return
	var z: Vector3 = best
	var k := minf(1, dt * 7)
	g.sp.schaue(Vector2(-wrapf(atan2(-z.x, -z.z) - g.sp.dreh, -PI, PI), -(asin(clampf(z.y, -1, 1)) - g.sp.neig)) * k)

# ---------- Wohin zeigt der Finger ----------
func strahl(r: Vector3) -> Vector3:
	if zeig == null: return r
	var a := g.sp.auge()
	var k := _kante(zeig)
	if k: return (k.mitte() - a).normalized()
	if g.fo.form() in Former.MITTIG and not g.saugen:
		for x in g.leute:
			if _nah_bei(x.position + Vector3(0, .7, 0), zeig, 56): return (x.position + Vector3(0, .1, 0) - a).normalized()
	return g.sp.cam.project_ray_normal(zeig)
func _nah_bei(o: Vector3, p: Vector2, weit: float) -> bool:
	var c := g.sp.cam
	return not c.is_position_behind(o) and o.distance_to(c.global_position) < 18 and c.unproject_position(o).distance_to(p) < weit
func _kante(p: Vector2) -> Kante:
	var b: Kante = null
	var bd := 70.0
	var c := g.sp.cam
	for k in g.nacht_.kanten:
		var m := k.mitte()
		if c.is_position_behind(m) or m.distance_to(c.global_position) > 13: continue
		var d := c.unproject_position(m).distance_to(p)
		if d < bd:
			bd = d
			b = k
	return b

# ---------- Das Stück anfassen ----------
## Griffe des festgesetzten Stücks: Mitte und bei langen Teilen die Enden
func griffe() -> Array:
	var q := g.fo.fest
	if q.is_empty(): return []
	var auf := Vector3(0, .25, 0)
	match g.fo.art():
		Former.LINIE:
			var a := _am_boden(q.a, q.get("y", q.a.y)) + auf
			var b := _am_boden(q.b, q.get("y", q.b.y)) + auf
			return [["a", a], ["b", b], ["m", (a + b) * .5]]
		Former.FUSS: return [["b", q.b + auf], ["m", (q.a + q.b) * .5 + auf]]
	return [["m", q.a + (q.n * .1 if q.has("n") else auf)]]
func _am_boden(p: Vector3, y: float) -> Vector3:
	return Vector3(p.x, g.fo._grund(p.x, p.z, y), p.z)
## Dieselben Griffe auf dem Schirm, ohne die verdeckten
func griffe_da() -> Array:
	var o := []
	var c := g.sp.cam
	var fr := g.hud.pult.frei
	var feld := Rect2(26, fr.position.y + 10, g.hud.size.x - 52, fr.size.y + 10)
	for e: Array in griffe():
		if c.is_position_behind(e[1]): continue
		var wahr := c.unproject_position(e[1])
		var p := wahr
		if e[0] == "m": p = p.clamp(feld.position, feld.end)      # der Griff bleibt immer erreichbar
		elif not feld.has_point(p) or g.hud.knopf_bei(p) != "": continue
		o.append([e[0], p, wahr])
	if o.size() == 3 and (o[0][1] as Vector2).distance_to(o[1][1]) < 120: o = [o[2]]      # zu dicht beieinander: nur schieben
	return o
func fass(p: Vector2) -> Dictionary:
	var best := {}
	var bd := 50.0
	for e: Array in griffe_da():
		var d := p.distance_to(e[1])
		if d < bd:
			bd = d
			best = {"teil": e[0], "ab": p - e[2]}
	if best: return best
	for e: Array in griffe_da():      # sonst irgendwo auf dem Stück
		if e[0] != "m": continue
		var q := g.fo.fest
		var c := g.sp.cam
		var m: Vector3 = q.a if not q.has("b") else (q.a + q.b) * .5
		var weit: float = q.a.distance_to(q.b) * .5 if q.has("b") else q.get("r", 1.2)
		var h := Vector3(0, minf(q.get("h", weit) if q.get("h", weit) > 1.2 else weit, 5.0) * .5, 0)
		if c.is_position_behind(m + h) or m.distance_to(c.global_position) < weit + .5: continue
		var mitte := c.unproject_position(m + h)
		if p.distance_to(mitte) < clampf(mitte.distance_to(c.unproject_position(m + h + c.global_basis.x * weit)), 30, 150): return {"teil": "m", "ab": p - e[2]}
	return {}
func _stelle(p: Vector2, y: float) -> Variant:
	var a := g.sp.cam.project_ray_origin(p)
	var r := g.sp.cam.project_ray_normal(p)
	var z: Variant = g.w.strahl(a, r, 20.0)
	if z != null: return z
	if r.y < -.03:
		var l := (y - a.y) / r.y
		if l > 0 and l < 22: return a + r * l
	return null
func schiebe(gr: Dictionary, p: Vector2) -> void:
	var fo := g.fo
	var q := fo.fest
	if q.is_empty(): return
	var f := fo.form()
	var z: Variant = _stelle(p - gr.ab, q.a.y)
	if z == null: return
	var n: Vector3 = z
	var ich := g.sp.position
	var weit := 7.0 if fo.art() == Former.MOEBEL else 16.0
	var v := Vector2(n.x - ich.x, n.z - ich.z)
	if v.length() > weit:
		v = v.limit_length(weit)
		n = Vector3(ich.x + v.x, 0, ich.z + v.y)
		n.y = fo._grund(n.x, n.z, q.a.y)
	if gr.teil == "m":
		if q.has("b"):
			var m: Vector3 = (q.a + q.b) * .5
			var d := n - m
			d.y = n.y - fo._grund(m.x, m.z, q.get("y", m.y)) if fo.art() == Former.LINIE else 0.0
			q.a += d
			q.b += d
			if q.has("y"): q.y = n.y
		elif fo.art() == Former.LOCH:
			var no := g.w.normale(n)
			if f in ["tuer", "fenster"]:
				if absf(no.y) > .85: return
				q.n = Vector3(no.x, 0, no.z).normalized()
			else: q.n = no
			q.a = n
		elif fo.art() == Former.PUNKT:
			var c := fo._fang(f, n)
			var r: float = q.get("r", 2.7)
			if f in ["kuppel", "kuppel_tuer", "haus", "zelt", "ring"]: q.um = Vector2(c.x - ich.x, c.z - ich.z).length() < r - 1.0
			else:
				c = fo._platz(f, c, r, g.sp.auge(), g.sp.blick())
				q.um = false
			q.a = c
		else: q.a = n
	else:
		var fern: Vector3 = q.b if gr.teil == "a" else q.a
		var d := n - fern
		var mag: Variant = fo._magnet(n) if fo.art() == Former.FUSS or not f in ["graben", "tor"] else null
		var neu := n
		if mag != null and mag.distance_to(fern) > 1.2: neu = mag
		elif fo.art() == Former.LINIE:
			d.y = 0
			neu = fern + Former._raste(d) * clampf(snappedf(d.length(), .4), 1.6, 14.0)
			neu.y = n.y
		else:
			d = d.limit_length(15)
			if Vector2(d.x, d.z).length() < 1.5: return
			neu = fern + d
		if q.has("rast"): q.rast = mag != null
		q[gr.teil] = neu
	fo._key = ""
	var t := roundi(q.a.x * 2) * 31 + roundi(q.a.z * 2)
	if t != _takt:
		_takt = t
		g.brumm(4)
## Zwei Finger: auseinander macht größer, drehen dreht
func _kneife() -> void:
	if not F.has(_zwei.a) or not F.has(_zwei.b): return
	var d: Vector2 = F[_zwei.b].p - F[_zwei.a].p
	var fo := g.fo
	var q := fo.fest
	var f := fo.form()
	var M: Dictionary = Former.MASS.get(f, {})
	var k := "h" if f in Former.HOCHZIEH else "r" if M.has("r") and not q.has("b") else "l" if q.has("b") else ""
	if _zwei.has("neu"):
		_zwei.erase("neu")
		_zwei.merge({"l": maxf(40, d.length()), "w": d.angle(), "k0": q.get(k, fo.masz(f, k) if M.has(k) else 0.0) if k != "l" else q.a.distance_to(q.b), "st": 0, "f": f}, true)
		return
	if _zwei.f != f: return
	var x := maxf(20, d.length()) / float(_zwei.l)
	x = 1.0 if absf(x - 1) < .06 else x - .06 * signf(x - 1)
	if k == "l":
		var e: Vector3 = q.b - q.a
		var l := clampf(snappedf(_zwei.k0 * x, .2), 1.6, 15.0)
		if absf(l - e.length()) > .05:
			var v := e.normalized() * (l - e.length())
			if fo.art() == Former.FUSS or fo.art() == Former.BOHR: q.b += v
			else:
				q.a -= v * .5
				q.b += v * .5
			fo._key = ""
	elif k != "" and M.has(k):
		var alt: float = q.get(k, fo.masz(f, k))
		var neu := fo._setz(f, k, snappedf(_zwei.k0 * x, .1))
		if q: q[k] = neu
		if absf(neu - alt) > .04: fo._key = ""
	if q.is_empty() or not "d" in fo.regler(): return
	var schritt_ := PI / 2 if fo.art() == Former.DING else PI / 8 if fo.art() == Former.MOEBEL else PI / 12
	var w := wrapf(d.angle() - _zwei.w, -PI, PI)
	var st := roundi(w / schritt_)
	if st != _zwei.st:
		fo.stell("d", int(_zwei.st) - st)      # auf dem Schirm rechtsherum ist von oben gesehen auch rechtsherum
		_zwei.st = st
		g.brumm(6)
