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
var schwenk: Variant = null       # dorthin dreht sich der Blick von selbst, bis man selbst wischt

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
	schwenk = null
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
			var pu := g.hud.pult
			if k.begins_with("fa") or k == "stoffe" or k == "masse":      # Gruppe antippen klappt auf. Hochschieben und loslassen wählt in einem Zug
				f.art = "wahl"
				f.n = k
				f.zu = pu.offen == pu.klappe(k)
				pu.offen = pu.klappe(k)
				Sfx.play("klick", -6)
				g.brumm(8)
				F[i] = f
				return
			g.hud.tippe(p)
			g.brumm(8)
			if k.left(3) in ["fe-", "fe+", "mo-", "mo+"]:
				f.art = "wieder"
				f.n = k
			else: f.art = "nichts"
	F[i] = f
	_pedal()
func _in_die_welt(i: int, f: Dictionary) -> void:
	g.hud.pult.offen = -1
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
			if f.zog and f.griff.teil in ["g", "h", "d"]: _dehne(f.griff, p)
			elif f.zog: schiebe(f.griff, p)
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
		"stueck":
			if not f.zog and f.griff.teil == "d": g.fo.stell("d", 1 if g.fo.art() in [Former.DING, Former.MOEBEL] else 3)      # antippen dreht ein Stück weiter
		"wahl":
			var k := g.hud.knopf_bei(f.p)
			if k.left(2) in ["kw", "km", "kt"]: g.hud.tippe(f.p)
			elif f.zu: g.hud.pult.offen = -1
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
	if g.sp.weg: g.sp.stoer = g.wagen().map(func(f: Fahrzeug) -> Vector3: return f.position + Vector3(0, 1.4, 0))
	g.sp.tiefer = 1.0 if g.hud.pult.offen >= 0 else 0.0
	# Aufgenommenes steht sofort zum Verschieben da, wo es war
	if g.fo.last and not g.fo.last.has("steht") and g.fo.fest.is_empty() and not g.spruehen and _puls <= 0 and _such <= 0 and g.jobs.is_empty():
		g.fo.last.steht = true
		if stell_hin({"a": g.fo.last.von}): g.fo.fest.d = 0.0
	# Die Pistole zeigt dorthin, wo der Finger ist
	var r := g.sp.cam.global_basis.inverse() * strahl(g.sp.blick())
	var soll := Vector3(asin(clampf(r.y, -1, 1)), atan2(-r.x, -r.z), 0) * .75
	g.sp.geraet.rotation = g.sp.geraet.rotation.lerp(soll, 1 - exp(-dt * 16))
## Langsam wischen zielt genau, schnell wischen dreht weit
func _umsehen(dt: float) -> void:
	var s := g.hud.size
	var stufe: float = [.7, 1.0, 1.45][g.einst.blick] * (.88 if s.y > s.x else 1.0)
	if schwenk != null:
		var zu: Vector3 = schwenk - g.sp.position
		var w := wrapf(atan2(-zu.x, -zu.z) - g.sp.dreh, -PI, PI)
		if absf(w) < .05 or _wisch != Vector2.ZERO: schwenk = null
		else: g.sp.schaue(Vector2(-w * minf(1, dt * 7), 0))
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

# ---------- Sofort hinstellen ----------
## Ein guter Platz vor dem Spieler: dort, wo er hinschaut, sonst ein paar Schritte voraus
func voraus() -> Variant:
	var fo := g.fo
	var ar := fo.art()
	var a := g.sp.auge()
	var r := g.sp.blick()
	var ich := g.sp.position
	var z: Variant = g.w.strahl(a, r, 12.0)
	if ar == Former.LOCH or ar == Former.BOHR:
		if z != null and fo.form() in ["tuer", "fenster"] and absf(g.w.normale(z).y) > .8: return null
		return z
	var weit := 3.0 if ar == Former.MOEBEL else 8.0 if ar == Former.FUSS else 5.5
	if z != null:
		var l := Vector2(z.x - ich.x, z.z - ich.z).length()
		if l > (4.0 if ar == Former.FUSS else 2.2) and l < (6.0 if ar == Former.MOEBEL else 11.0) and g.w.normale(z).y > .5: return z
	var v := Vector3(r.x, 0, r.z).normalized()
	for k: float in [1.0, .75, .5]:
		var p := ich + v * weit * k
		p.y = fo._grund(p.x, p.z, ich.y + 1.0)
		if p.y > Welt.WASSER - .4 or k == .5: return Vector3(p.x, maxf(p.y, Welt.WASSER), p.z)
	return null
## Das gewählte Teil steht sofort da. Stand schon eins zur Einstellung (alt), nimmt es dessen Platz ein
func stell_hin(alt := {}, af := "") -> bool:
	var fo := g.fo
	var f := fo.form()
	var ar := fo.art()
	if not fo.fein or g.sp.faehrt or ar in [Former.MALEN, Former.PINSEL]: return false
	if ar == Former.DING and not (f == "stempel" and g.vorlagen.size() or f == "versetzen" and fo.last): return false
	var z: Variant = null
	if alt: z = alt.a if not alt.has("b") else alt.b if ar == Former.FUSS else (alt.a + alt.b) * .5
	if alt and alt.has("n") and ar != Former.LOCH: z = Vector3(z.x, fo._grund(z.x, z.z, z.y - 1.0), z.z)
	if alt and ar == Former.LOCH and not alt.has("n"): z = null
	if z == null: z = voraus()
	if z == null: return false
	if not Spiel.werk and g.lager.get(g.mat, 0) < 60:      # der Stoff ist alle: nimm den, von dem am meisten da ist
		var best := g.mat
		for m: int in g.lager: if g.lager[m] > g.lager.get(best, 0): best = m
		if best != g.mat and g.lager[best] >= 60:
			g.mat = best
			g.hud.sage("%s genommen, der andere Stoff ist leer" % Welt.NAME[best])
	else: g.hud._sag_t = minf(g.hud._sag_t, .2)
	var a := g.sp.auge()
	g.ziel = z
	fo.start = null
	fo._gefangen = false
	var p := fo._ziele(f, ar, z, a, (z - a).normalized())
	if p.is_empty() or p.has("nein"): return false
	var war: int = Former.FUNK[af][2] if af != "" else -1
	if alt and war == ar:      # gleiche Art: Platz, Richtung und Größe bleiben
		for k: String in ["a", "b", "y", "rast", "v", "n"]: if alt.has(k) and p.has(k): p[k] = alt[k]
		if alt.has("d") and p.has("d") and (ar != Former.PUNKT or f in Former.RICHTUNG and af in Former.RICHTUNG): p.d = alt.d
		if alt.has("r") and p.has("r") and Former.MASS.get(f, {}).has("r"): p.r = clampf(alt.r, Former.MASS[f].r[1], Former.MASS[f].r[2])
	if ar == Former.PUNKT and p.has("r"): p.um = f in ["kuppel", "kuppel_tuer", "haus", "zelt", "ring"] and Vector2(p.a.x - g.sp.position.x, p.a.z - g.sp.position.z).length() < p.r - 1.0
	fo.fest = p
	fo._key = ""
	fo.plan = {}
	fo._fest_da()
	return true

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
	if o.is_empty() or o[-1][0] != "m": return o
	# Rechts am Teil: Breite. Darüber: Höhe. Links: drehen
	var fo := g.fo
	var q := fo.fest
	var m: Vector2 = o[-1][1]
	var M: Dictionary = Former.MASS.get(fo.form(), {})
	var pm := _pro_punkt(q.a if not q.has("b") else (q.a + q.b) * .5)
	var br := clampf(q.get("r", 1.0) / pm, 74, 150)
	var L := []
	if M.has("r") and not q.has("b"): L.append(["g", m + Vector2(br, 0)])
	if M.has("h"): L.append(["h", m - Vector2(0, clampf(_hoehe(q) / pm, 74, 140))])
	if "d" in fo.regler() and not q.has("b"): L.append(["d", m - Vector2(br, 0)])
	for e: Array in L:
		var p: Vector2 = e[1]
		p = p.clamp(feld.position, feld.end)
		if feld.has_point(p) and g.hud.knopf_bei(p) == "" and p.distance_to(m) > 52: o.append([e[0], p, p])
	return o
## Wie viele Meter ein Punkt auf dem Schirm an dieser Stelle breit ist
func _pro_punkt(o: Vector3) -> float:
	var c := g.sp.cam
	return maxf(1.0, (o - c.global_position).dot(-c.global_basis.z)) * tan(deg_to_rad(c.fov) / 2) / (g.hud.size.y / 2)
func _hoehe(q: Dictionary) -> float: return q.get("h", 1.0) * (q.get("r", 1.0) if g.fo.form() in ["kuppel", "kuppel_tuer"] else 1.0)
## An einem Griff ziehen: breiter, höher oder drehen
func _dehne(gr: Dictionary, p: Vector2) -> void:
	var fo := g.fo
	var q := fo.fest
	var f := fo.form()
	if q.is_empty(): return
	if not gr.has("von"):
		gr.von = p
		gr.r0 = q.get("r", 1.0)
		gr.h0 = q.get("h", 1.0)
		gr.st = 0
		gr.pm = _pro_punkt(q.a)
		for e: Array in griffe_da(): if e[0] == "m": gr.mitte = e[1]
	match gr.teil:
		"g":
			var m: Vector2 = gr.get("mitte", gr.von - Vector2(80, 0))
			var neu := fo._setz(f, "r", snappedf(gr.r0 * maxf(.2, (p.x - m.x) / maxf(30, gr.von.x - m.x)), .1))
			if neu != q.r:
				q.r = neu
				fo._key = ""
		"h":
			var neu := fo._setz(f, "h", snappedf(gr.h0 + (gr.von.y - p.y) * gr.pm * 1.3 / (gr.r0 if f in ["kuppel", "kuppel_tuer"] else 1.0), .1))
			if neu != q.h:
				q.h = neu
				fo._key = ""
		"d":
			var st := roundi((p.x - gr.von.x) / (52.0 if fo.art() == Former.DING else 34.0 if fo.art() == Former.MOEBEL else 22.0))
			if st != gr.st:
				fo.stell("d", st - int(gr.st))
				gr.st = st
				g.brumm(6)
func fass(p: Vector2) -> Dictionary:
	var best := {}
	var bd := 46.0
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
