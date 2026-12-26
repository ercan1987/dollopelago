class_name Nacht
extends Node3D
## Rund gegen Eckig: der Urklecks in der Inselmitte, die Kanten, die ihn nachts eckig machen wollen, und die Murmeln, mit denen er wächst.
## Angegriffen wird nur die Heimatinsel und nur, wenn der Spieler dort ist
const TAG := 240.0                # Sekunden hell, dann Nacht
const NACHT := 105.0
const WARN := 50.0                # so lange vorher zeigt der rote Pfeil, woher sie kommen
const BRAUCHT := [0, 8, 25, 60]   # Murmeln bis zur nächsten Stufe
const TANK := [0, 900, 1500, 2500, 4000]
const LEBEN := [0, 100, 160, 240, 340]
const DICKE := [0, 1.15, 1.5, 1.95, 2.45]
const BRINGT := ["", "", "Der Tank fasst 1500 je Stoff. Er spuckt jetzt selbst Kleckse!", "Der Tank fasst 2500. Die Pistole saugt mehr auf einmal!", "Der Tank fasst 4000. Er ist riesig und rund!"]
const BUNT := ["ff5f8f", "ffc53d", "2fa9a0", "8f7fe0", "ff7a5c", "7ef0c8"]
var g: Spiel
var w: Welt
var stufe := 1
var satt := 0                     # Murmeln auf dem Weg zur nächsten Stufe
var murmeln := 0                  # im Beutel des Spielers
var naechte := 0                  # überstandene Nächte
var ort := Vector3.ZERO
var leben := 100.0
var ecken := 0                    # Treffer des Spielers, drei sind zu viel
var schonzeit := 0.0
var laeuft := false
var eckig := false                # Nacht verloren: bis zum Morgen ein Würfel
var kanten: Array[Kante] = []
var richtung := 0.0
var kennt := false                # hat der Spieler den Urklecks schon getroffen?
var da := false                   # Platz gefunden
var _welle := 0
var _t := 0.0
var _heil := 0.0
var _gib := 0.0
var _spuck := 0.0
var _wackel := 0.0
var _leib := MeshInstance3D.new()
var _dorf := MeshInstance3D.new()
var _mm := MultiMeshInstance3D.new()
var _kug: Array = []              # rollende Murmeln {p, v, t, f, zu}
var _bild := ""
var _tot := 0

func bau(spiel: Spiel) -> void:
	g = spiel; w = g.w
	for o: MeshInstance3D in [_leib, _dorf]: o.material_override = g.de.mat; add_child(o)
	var k := Bau.new(); k.ball(Vector3.ZERO, Vector3.ONE * .17, Color.WHITE, 12); var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; m.mesh = k.mesh(); m.instance_count = 60; m.visible_instance_count = 0
	_mm.multimesh = m; var sm := StandardMaterial3D.new(); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.vertex_color_use_as_albedo = true; sm.vertex_color_is_srgb = true; _mm.material_override = sm; _mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _mm.custom_aabb = AABB(Vector3.ONE * -1e5, Vector3.ONE * 2e5); add_child(_mm); richtung = 1.2
## Freier, flacher Platz nahe der Mitte. Nur aufrufen, solange die Heimatinsel im Speicher ist
func waehle() -> void:
	if da or Welt.ecke != Vector2i.ZERO: return
	var best := Vector2(-3, 3.5)
	for c: Vector2 in [Vector2(-3, 3.5), Vector2(-4.5, 5), Vector2(-7, 3), Vector2(-1.5, 1), Vector2(9, 1), Vector2(-8, 6), Vector2(10, 4)]:
		var lo := 99.0; var hi := -9.0; var gut := true
		for i in 13: var q := c + (Vector2.ZERO if i == 0 else Vector2(cos(i * TAU / 12), sin(i * TAU / 12)) * 2.4); var y := w.boden(q.x, q.y); lo = minf(lo, y); hi = maxf(hi, y); if Welt.GEB[w.stoff(Vector3(q.x, y - .1, q.y))]: gut = false
		if gut and hi - lo < 1.3 and not g.leute.any(func(x: Kiesel) -> bool: return x.heim.distance_to(c) < 4.5) and not g.de.moebel.any(func(e: Dictionary) -> bool: return Vector2(e.p.x, e.p.z).distance_to(c) < 3): best = c; break
	ort = Vector3(best.x, w.boden(best.x, best.y), best.y); da = true
func richte() -> void:
	visible = da and g.besuch == ""; if not visible: return
	for e: Dictionary in g.de.dinge: if Vector2(e.p.x - ort.x, e.p.z - ort.z).length() < (4.2 if e.art == "baum" else 3.0): e.weg = 1e9; e.k = 0.0; g.de.setze(e)
	leben = LEBEN[stufe]; _form()
func radius() -> float: return DICKE[stufe]
func tank() -> int: return TANK[stufe] if g.besuch == "" else 9999
func nah(p: Vector3, weit: float) -> bool: return visible and Vector2(p.x - ort.x, p.z - ort.z).length() < weit
## Steht der Urklecks zwischen Auge und Ziel?
func davor(a: Vector3, r: Vector3, weit: float) -> bool: var c := ort + Vector3(0, radius() * .8, 0); var l := (c - a).dot(r); return visible and l > 0 and l < weit and (a + r * l).distance_to(c) < radius() * .92
func friedlich() -> bool: return g.einst.get("friedlich", false) or Spiel.werk
func braucht() -> int: return BRAUCHT[stufe] if stufe < 4 else 0

# ---------- Aussehen ----------
func _form() -> void:
	var b := "%d%s" % [stufe, eckig]; if b == _bild: return
	_bild = b; _leib.position = ort; var R := radius(); var k := Bau.new(); var c := Color("ffb02e"); var T := Color("2b2640"); var z := R * .86
	if eckig: k.box(Vector3(0, R * .8, 0), Vector3.ONE * R * 1.7, Color("8d92ac"), .04); z = R * .86
	else:
		k.ball(Vector3(0, R * .78, 0), Vector3(R, R * .9, R), c, 26); k.ball(Vector3(-R * .2, R * 1.62, -R * .1), Vector3(.45, .36, .45) * R, c.lightened(.14), 18); k.ball(Vector3(R * .86, R * .28, R * .2), Vector3(.42, .3, .42) * R, c.darkened(.04), 14); k.ball(Vector3(-R * .8, R * .24, -R * .3), Vector3(.5, .28, .46) * R, c.darkened(.04), 14)
		for i in 5 + stufe * 2: var a := i * 2.4 + .9; var y := .35 + fmod(i * .37, .9); var q := sqrt(maxf(.02, 1 - pow((y - .78) / .9, 2))); k.ball(Vector3(cos(a) * q, y, sin(a) * q * (1.0 if sin(a) < .3 else .1)) * R, Vector3.ONE * R * (.09 + .03 * (i % 3)), Bau.lampe("ffe98a"), 9)
	for s: float in [-1.0, 1.0]: k.ball(Vector3(s * R * .33, R * 1.0, z), Vector3(.15, .2, .09) * R, Color("fffaf0"), 12); k.ball(Vector3(s * R * .31, R * .99, z + R * .07), Vector3(.075, .11, .05) * R, T, 9); k.ball(Vector3(s * R * .56, R * .74, z * .92), Vector3(.12, .08, .06) * R, Color("ff8f5a"), 8)
	for i in 7: var a := lerpf(-.9, .9, i / 6.0); k.ball(Vector3(sin(a) * R * .2, R * (.78 - cos(a) * .1 if not eckig else .66 + absf(a) * -.04), z + R * .06), Vector3.ONE * R * .032, T, 6)
	if stufe == 4 and not eckig: for i in 7: var a := i * TAU / 7; k.ball(Vector3(-R * .2 + cos(a) * R * .3, R * 1.98, -R * .1 + sin(a) * R * .3), Vector3(.05, .13, .05) * R, Bau.lampe("ffd34d"), 7)
	_leib.mesh = k.mesh(); k = Bau.new()      # das kleine Dorf ringsum wächst mit
	for i in [0, 6, 9, 14][stufe - 1] + 4:
		var a: float = i * 2.4 + 1.0; var d := R + 1.1 + fmod(i * .77, 1.5); var p := _auf(a, d); var h := .3 + fmod(i * .31, .3); k.lathe(p, [[.05, -.1], [.04, h]], Color("fdf6ea"), 6); k.lathe(p + Vector3(0, h - .04, 0), [[.03, 0], [.19, .02], [.15, .12], [0, .19]], Bau.lampe(["ffe98a", "7ef0c8", "ffb0d0"][i % 3]), 10)
	if stufe >= 2: for i in stufe * 2:
		var p := _auf(i * TAU / (stufe * 2) + .4, R + 3.0); k.lathe(p, [[.09, -.3], [.06, .2], [.05, 1.9]], Color("8a5a4a"), 8); k.ball(p + Vector3(0, 2.05, 0), Vector3(.22, .26, .22), Bau.lampe(BUNT[i % 6]), 12); k.ball(p + Vector3(0, 2.32, 0), Vector3(.1, .05, .1), Color("8a5a4a"), 7)
	if stufe >= 3: for i in stufe * 2: for j in 8:      # Wimpelkette zwischen den Laternen
		var N := stufe * 2; var p := _auf(i * TAU / N + .4, R + 3.0) + Vector3(0, 1.95, 0); var q := _auf((i + 1) * TAU / N + .4, R + 3.0) + Vector3(0, 1.95, 0); var x := (j + .5) / 8; k.ball(p.lerp(q, x) - Vector3(0, sin(x * PI) * .45, 0), Vector3(.1, .15, .1), Color(BUNT[(i * 8 + j) % 6]), 6)
	_dorf.mesh = k.mesh()
func _auf(a: float, d: float) -> Vector3: var x := ort.x + cos(a) * d; var z := ort.z + sin(a) * d; return Vector3(x, w.boden(x, z, ort.y + 4.0) if Welt.ecke == Vector2i.ZERO else ort.y, z)

# ---------- Jedes Bild ----------
func schritt(dt: float) -> void:
	if not visible: return
	_t += dt; schonzeit -= dt; _wackel = maxf(0, _wackel - dt * 2.2); var sp := g.sp; var weit := sp.position.distance_to(ort)
	if weit < 70:
		var d := sp.position - ort; if kanten.size() and laeuft: d = kanten[0].position - ort
		_leib.rotation.y = lerp_angle(_leib.rotation.y, atan2(d.x, d.z), minf(1, dt * 2.5)); var a := sin(_t * 2.1) * .025 + sin(_t * 26) * .07 * _wackel; _leib.scale = Vector3(1 - a, 1 + a, 1 - a) if not eckig else Vector3.ONE
		var q := Vector2(sp.position.x - ort.x, sp.position.z - ort.z); var R := radius() + .4      # man kann nicht durch ihn hindurchlaufen
		if not sp.faehrt and q.length() < R and sp.position.y < ort.y + radius() * 1.5: q = q.normalized() * R if q.length() > .01 else Vector2(R, 0); sp.position.x = ort.x + q.x; sp.position.z = ort.z + q.y
		for x in g.leute:      # Bewohner gehen um ihn herum
			var e := Vector2(x.position.x - ort.x, x.position.z - ort.z); if e.length() < R and x.wild == null: e = e.normalized().rotated(.12) * R; x.position.x = ort.x + e.x; x.position.z = ort.z + e.y
		if sp.faehrt:      # Wagen federn an ihm ab
			var f := sp.faehrt; var e := Vector2(f.position.x - ort.x, f.position.z - ort.z); var S := radius() + f.breit + .4
			if e.length() < S: e = e.normalized() * S; f.position.x = ort.x + e.x; f.position.z = ort.z + e.y; if absf(f.tempo) > 1.5: f.tempo *= -.45; f.rumms = .5; _wackel = 1.0; Sfx.play("boing", -5, .7)
	if not kennt and weit < 9:
		kennt = true; g.txt_t = 0
		if g.au.vorbei(24) and not friedlich() and naechte == 0: g.tageszeit = maxf(g.tageszeit, TAG - 90); g.hud.sage("Heute Nacht kommen die Kanten. Baust du mir eine Mauer?")      # alte Spielstände: gleich die erste Nacht
	_fuettern(dt, weit); _murmeln(dt)
	if ecken > 0: _heil += dt * (3.0 if weit < 7 else 1.0); if _heil > 9: _heil = 0; ecken -= 1
	for k: Kante in kanten.duplicate():
		if k.leben > 0: k.schritt(dt); _beruehrt(k, dt)
	if laeuft: _nacht(dt)

# ---------- Füttern ----------
func _fuettern(dt: float, weit: float) -> void:
	_gib -= dt; if murmeln <= 0 or weit > radius() + 3.2 or _gib > 0 or stufe >= 4 or eckig: return
	_gib = maxf(.05, .14 - murmeln * .002); murmeln -= 1; var p := g.sp.position + Vector3(0, 1.1, 0); _kug.append({"p": p, "v": (ort + Vector3(0, radius(), 0) - p) * 1.4 + Vector3(0, 4.5, 0), "t": 0.0, "f": randi() % 6, "zu": true})
func _schluck() -> void:
	satt += 1; _wackel = 1.0; Sfx.play("murmel", -6, .8 + .6 * satt / maxf(1, braucht()))
	if stufe < 4 and satt >= braucht():
		satt -= braucht(); stufe += 1; leben = LEBEN[stufe]; _form(); g.feier(ort); g.hud.pokal("Urklecks Stufe %d" % stufe); g.hud.sage(BRINGT[stufe]); Sfx.play("wachs", -2); g.sich = 99; g.au.erfolg("urklecks", stufe)
		for i in 50: var a := randf() * TAU; g.funke(ort + Vector3(cos(a), .5, sin(a)) * radius(), Vector3(cos(a) * 4, randf_range(3, 9), sin(a) * 4), [Welt.HONIG, Welt.LEUCHT][i % 2], 1.6)
func gib(n: int) -> void: murmeln += n
## Murmeln fallen lassen, sie rollen dann von selbst zum Spieler
func streu(p: Vector3, n: int) -> void:
	for i in n:
		if _kug.size() >= 58: murmeln += n - i; return
		_kug.append({"p": p, "v": Vector3(randf_range(-2.5, 2.5), randf_range(4, 7), randf_range(-2.5, 2.5)), "t": 0.0, "f": randi() % 6, "zu": false})
func _murmeln(dt: float) -> void:
	var m := _mm.multimesh; var j := 0; var bleibt := []
	for k: Dictionary in _kug:
		k.t += dt; var ziel := ort + Vector3(0, radius() * .8, 0) if k.zu else g.sp.position + Vector3(0, .9, 0); var l: float = k.p.distance_to(ziel)
		if k.zu and k.t <= .35: k.v.y -= 9 * dt
		elif k.zu: k.v = k.v.lerp((ziel - k.p) / maxf(l, .1) * 11, minf(1, dt * 9))
		elif k.t > .7 and (l < 8 or k.t > 9): k.v = k.v.lerp((ziel - k.p) / maxf(l, .1) * (12 if l < 14 else 40), minf(1, dt * 8))
		else:
			k.v.y -= 15 * dt; var d := w.abstand(k.p - Vector3(0, .17, 0)) if Welt.drin(k.p, 1) else 1.0
			if d < 0 or k.p.y < Welt.WASSER: k.v.y = absf(k.v.y) * .5; k.v.x *= .8; k.v.z *= .8; k.p.y += maxf(0, -d) + .01
		k.p += k.v * dt
		if l < (radius() * .8 if k.zu else .75) and k.t > .3 or k.t > 14:
			if k.zu: _schluck()
			else: murmeln += 1; Sfx.play("murmel", -9, randf_range(1.0, 1.5)); g.brumm(8)
			continue
		bleibt.append(k); m.set_instance_transform(j, Transform3D(Basis.IDENTITY, k.p)); m.set_instance_color(j, Color(BUNT[k.f]).lightened(.1 + .1 * sin(k.t * 9))); j += 1
	_kug = bleibt; m.visible_instance_count = j

# ---------- Ablauf der Nacht ----------
## Tageszeit weiterdrehen. Rückgabe: ist es Nacht?
func uhr(dt: float) -> bool:
	var vor := g.tageszeit; g.tageszeit += dt
	if vor < TAG - WARN and g.tageszeit >= TAG - WARN and kommt(): Sfx.play("horn", -5); g.hud.sage("Bald wird es dunkel. Sie kommen vom roten Pfeil!")
	if vor < TAG and g.tageszeit >= TAG:
		if kommt(): _beginne()
		elif visible and not friedlich() and Welt.ecke != Vector2i.ZERO: g.hud.sage("Du bist weit weg. Zu Hause bleibt es heute ruhig")
	if g.tageszeit > TAG + NACHT: _morgen()
	return g.tageszeit > TAG and g.tageszeit < TAG + NACHT - 4
func kommt() -> bool: return visible and not friedlich() and Welt.ecke == Vector2i.ZERO and not g.rennen.an
func bis() -> float: return TAG - g.tageszeit
func warnt() -> bool: return kommt() and g.au.vorbei(5) and not laeuft and bis() < WARN and bis() > 0
func tor() -> Vector3: return _ufer(richtung)
func _ufer(a: float) -> Vector3:
	for i in 14: var d := 17.0 + i * 1.3; var p := Vector3(cos(a) * d, 0, sin(a) * d); if w.boden(p.x, p.z) < Welt.WASSER - .5: return p + Vector3(0, Welt.WASSER, 0)
	return Vector3(cos(a) * 30, Welt.WASSER, sin(a) * 30)
func plan(n: int) -> Array:      # drei Wellen, je Welle eine Liste von Größen
	var W := [[], [], []]; var klein := mini(3 + n, 9); var mittel := clampi(n - 1, 0, 6); var gross := clampi((n - 3) / 2, 0, 3)
	for i in klein: W[i % (2 if n == 1 else 3)].append(0)
	for i in mittel: W[2 - i % 2].append(1)
	for i in gross: W[2].append(2)
	return W
func uebrig() -> int:
	var u := kanten.size(); var W := plan(naechte + 1); for i in range(_welle, 3): u += W[i].size()
	return u
func _beginne() -> void: laeuft = true; eckig = false; _welle = 0; _tot = 0; _nt = 0.0; leben = LEBEN[stufe]; _form(); Sfx.play("horn", -2, .8); Sfx.song("nacht" if g.einst.musik else ""); g.hud.neu_t = 0; g.txt_t = 0
var _nt := 0.0
func _nacht(dt: float) -> void:
	_nt += dt; var W := plan(naechte + 1)
	if _welle < 3 and (_nt > _welle * 26.0 + 1.5 or kanten.is_empty() and _nt > 3):
		for i: int in W[_welle].size(): var a: float = richtung + (i - (W[_welle].size() - 1) * .5) * .16 + randf_range(-.05, .05); setze(W[_welle][i], _ufer(a) + Vector3(0, -.4, 0))
		_welle += 1; if _welle > 1 and W[_welle - 1].size(): Sfx.play("horn", -8, 1.1)
	if Welt.ecke != Vector2i.ZERO: _ende(false); return
	if _welle >= 3 and kanten.is_empty(): _ende(true); return
	_spuck -= dt
	if stufe >= 2 and _spuck <= 0 and not eckig:      # der Urklecks wehrt sich
		var b: Kante = null
		for k in kanten: if k.position.distance_to(ort) < 9.0 + stufe * 2 and (b == null or k.position.distance_to(ort) < b.position.distance_to(ort)): b = k
		if b: _spuck = [0, 0, 1.7, 1.3, .9][stufe]; _wackel = .6; var p := ort + Vector3(0, radius() * 1.5, 0); for i in 7: g.funke(p, (b.mitte() - p) * 2.6 + Vector3(randf() - .5, 1.2 + randf(), randf() - .5), 1000 + Welt.HONIG, .38)
		if b: Sfx.play("plopp", -8, .6); b.triff(1.0 + stufe * .4)
func setze(art: int, p: Vector3, staerke := 1.0) -> Kante: var k := Kante.new(self, art, p, staerke * (1 + maxi(0, naechte - 4) * .08)); add_child(k); kanten.append(k); k.tempo = .8 if naechte == 0 else minf(1.35, .95 + naechte * .04); return k
func _ende(gewonnen: bool) -> void:
	laeuft = false; g.tageszeit = TAG + NACHT + 1; g.txt_t = 0; g.hud.neu_t = 0; Sfx.song("insel" if g.einst.musik else "")
	for k: Kante in kanten.duplicate(): weg(k)
	if gewonnen and not eckig:
		naechte += 1; var n := 3 + naechte * 2; streu(g.sp.position + Vector3(0, 2.6, 0), n); g.feier(g.sp.position); g.hud.pokal("Nacht %d überstanden" % naechte); g.hud.sage("Die Sonne geht auf! %d Murmeln für dich" % n); g.au.erfolg("nacht", naechte); g.sich = 99
	elif eckig: g.hud.sage("Der Urklecks ist wieder rund. Heute Nacht passen wir besser auf")
	eckig = false; leben = LEBEN[stufe]; _form(); richtung = wrapf(richtung + 1.7 + randf() * 1.4, 0, TAU)
func _morgen() -> void:
	g.tageszeit = 0
	if laeuft: for k in kanten: for i in 8: g.funke(k.mitte(), Vector3(randf_range(-3, 3), randf_range(1, 4), randf_range(-3, 3)), Welt.STEIN, .8)
	if laeuft: _ende(not eckig); g.tageszeit = 0
func weg(k: Kante) -> void: kanten.erase(k); k.queue_free()

# ---------- Kanten gegen alles andere ----------
func geplatzt(k: Kante) -> void:
	var p := k.mitte(); kanten.erase(k); k.queue_free(); _tot += 1; streu(p, Kante.MURMELN[k.art]); Sfx.play("plopp", 0, 1.2 - k.s * .25); Sfx.play("murmel", -6); g.brumm(35); g.txt_t = 0; g.au.erfolg("kanten", g.au.stand.get("kanten", 0) + 1)
	for i in 12 + k.art * 8: g.funke(p, Vector3(randf_range(-4, 4), randf_range(1, 6), randf_range(-4, 4)) * (.8 + k.s * .3), [Welt.GUMMI, Welt.LEUCHT, Welt.KERAMIK, Welt.WOLKE][i % 4], .9)
	if k.art == 2: for i in 3: var q := setze(0, k.position + Vector3(cos(i * 2.1), .4, sin(i * 2.1)) * .9); q.stoss(Vector3(cos(i * 2.1) * 5, 6, sin(i * 2.1) * 5))
## Eine Kante läuft gegen etwas: der Stoff entscheidet, was passiert
func pralle(k: Kante, m: int) -> void:
	if Welt.kann(m, Welt.GUMMI): Sfx.play("boing", -6, 1.4 - k.s * .3); k.stoss(-k.richt * 9 + Vector3(0, 6.5, 0)); k.triff(1.0); return
	if Welt.kann(m, Welt.SEIFE) and randf() < .7: Sfx.play("matsch", -14, 1.6); k.stoss(-k.richt * 5 + k.richt.cross(Vector3.UP) * (6 if randf() < .5 else -6) + Vector3(0, 2, 0)); return
	if Welt.kann(m, Welt.HONIG): k.klebt = 3.4; k.beisse(.5); return
	if Welt.kann(m, Welt.LEUCHT): k.triff(.7)
	if k.leben > 0: k.beisse(3.2 if Welt.kann(m, Welt.KERAMIK) else 1.9 if Welt.kann(m, Welt.BETON) else .9)
func biss(k: Kante) -> void:
	var n := w.beiss(k.maul + k.richt * (.46 + k.art * .22 - k.s * .56) + Vector3(0, k.s * .5 - .4, 0), k.s * .56); w.rueck.clear(); if n == 0: return
	g.licht_p = g.licht_p.filter(func(q: Vector3) -> bool: return q.distance_to(k.maul) > k.s + .6)
	if g.sp.position.distance_to(k.position) < 24: Sfx.play("biss", -7, 1.3 - k.s * .25)
	for i in 10: g.funke(k.maul, Vector3(randf_range(-2, 2), randf_range(1, 4), randf_range(-2, 2)) - k.richt * 2, Welt.STEIN, .7)
func frisst(k: Kante) -> void:
	if eckig: return
	leben -= k.s * 3; _wackel = 1.0; Sfx.play("biss", -5, .8); for i in 10: g.funke(k.position + k.richt * k.s * .6 + Vector3(0, .7, 0), Vector3(randf_range(-2, 2), randf_range(1, 5), randf_range(-2, 2)), Welt.HONIG, .8)
	if leben > 0: return
	eckig = true; leben = 0; satt = satt / 2; _bild = ""; _form(); Sfx.play("bumm", -4, .7); g.hud.sage("Oh nein, der Urklecks ist eckig! Bis zum Morgen hilft nichts mehr"); g.txt_t = 0; for q: Kante in kanten.duplicate(): q.stoss((q.position - ort).normalized() * 12 + Vector3(0, 8, 0))
	g.tageszeit = maxf(g.tageszeit, TAG + NACHT - 12); _welle = 3
func _beruehrt(k: Kante, dt: float) -> void:
	var sp := g.sp; var d := sp.position + Vector3(0, .8, 0) - k.mitte(); var f := Vector2(d.x, d.z); if absf(d.y) > k.s * .5 + 1.0: return
	if sp.faehrt:
		if f.length() < k.s * .5 + sp.faehrt.lang + .4 and absf(sp.faehrt.tempo) > 3.5 and k.getroffen <= 0: var t := absf(sp.faehrt.tempo); sp.faehrt.rumms = .6; g.brumm(40); Sfx.play("rumms", -4); if not k.triff(t * .55): k.stoss(-Vector3(d.x, 0, d.z).normalized() * t * 1.2 + Vector3(0, 6, 0))
		return
	if f.length() > k.s * .5 + .42 or schonzeit > 0 or k.klebt > 0 or k.leicht > 0: return
	schonzeit = 1.7; ecken += 1; _heil = 0; var r := Vector3(d.x, 0, d.z).normalized(); sp.v = r * 9 + Vector3(0, 6.5, 0); sp.steht = false; sp.ruck = 1; g.hud.treffer = 1.0; g.brumm(90); Sfx.play("rumms", 0, .9); k.stoss(-r * 4 + Vector3(0, 3, 0))
	if ecken >= 3: _umgefallen()
	elif ecken == 1: g.hud.sage("Autsch! Bei drei Ecken kippst du um")
func _umgefallen() -> void:
	ecken = 0; schonzeit = 5.0; g.hud.vorhang = 2.4; g.hud.vorhang_t = "Du bist ganz eckig!"; Sfx.play("bumm", -6, .8); for m: int in g.lager: g.lager[m] = int(g.lager[m] * .75)
	var a := richtung + PI; var p := ort + Vector3(cos(a), 0, sin(a)) * (radius() + 1.6); g.sp.position = Vector3(p.x, w.boden(p.x, p.z, ort.y + 4) + .2, p.z); g.sp.v = Vector3.ZERO; g._vor = g.sp.position; g.hud.sage("Der Urklecks hat dich rund geknetet. Ein Viertel vom Tank ist weg")

# ---------- Pistole gegen Kanten ----------
func im_visier(a: Vector3, r: Vector3, weit: float) -> Kante:
	var b: Kante = null; var bl := weit
	for k in kanten:
		var c := k.mitte(); var l := (c - a).dot(r); if l < 0 or l > bl or (a + r * l).distance_to(c) > k.s * .72 + (.22 if not g.hand() else .5) + l * .02: continue
		if g.ziel != null and a.distance_to(g.ziel) < l - k.s * .9: continue
		b = k; bl = l
	return b
func saug(dt: float, a: Vector3, r: Vector3, mu: Vector3) -> bool:
	var k := im_visier(a, r, 8.0); visier = k; if not k: return false
	for i in 2: var q := k.mitte() + Vector3(randf() - .5, randf() - .5, randf() - .5) * k.s; g.funke(q, (mu - q) * 3.0, 1000 + Welt.STEIN, .32)
	if k.position.distance_to(g.sp.position) > k.s * .5 + 1.5 and k.tut != Kante.FLIEGT: var z := (g.sp.position - k.position); z.y = 0; k.position += z.normalized() * dt * (1.6 / k.s); k.nach += z.normalized() * dt * (1.6 / k.s)
	k.triff(dt * 2.6); return true
var visier: Kante = null
var _schuss := 0.0
## Besprühen: jeder Stoff wirkt anders, Mischungen können beides
func spruehe(dt: float, a: Vector3, r: Vector3, mu: Vector3) -> bool:
	var k := im_visier(a, r, 13.0); visier = k; if not k: return false
	var m := g.mat; if g.lager.get(m, 0) <= 0: return false
	for i in 2: g.funke(mu, (k.mitte() - mu) * 3.4 + Vector3(randf() - .5, randf() - .5, randf() - .5), 1000 + m, .29)
	g.sp.ruck = maxf(g.sp.ruck, .14 + sin(g.t * 40) * .05); _schuss -= dt; if _schuss > 0: return true
	_schuss = .16; g.lager[m] = maxi(0, g.lager[m] - 3); var x := .5; if Welt.kann(m, Welt.KERAMIK) or Welt.kann(m, Welt.BETON) or Welt.kann(m, Welt.GLAS): x = .75
	if Welt.kann(m, Welt.TURBO) or Welt.kann(m, Welt.REGEN): x = 1.0
	if Welt.kann(m, Welt.LEUCHT): x += .25
	if k.triff(x): return true
	if Welt.kann(m, Welt.HONIG): k.klebt = 2.2
	if Welt.kann(m, Welt.WOLKE) and k.art < 2 and k.leicht <= 0: k.leicht = 2.2; k._still()
	if Welt.kann(m, Welt.GUMMI) and k.tut != Kante.FLIEGT: k.stoss(Vector3(r.x, 0, r.z).normalized() * 6.5 + Vector3(0, 5, 0)); Sfx.play("boing", -10, 1.3)
	elif Welt.kann(m, Welt.SEIFE) and k.tut != Kante.FLIEGT: k.stoss(Vector3(r.x, 0, r.z).normalized() * 4.5 + Vector3(0, 1.5, 0))
	return true

# ---------- Texte und Speichern ----------
func text() -> Dictionary:
	if laeuft:
		if eckig: return {"wer": "Urklecks", "t": "Ich bin ganz eckig ...", "tipp": "Halt durch bis zum Morgen, dann bin ich wieder rund", "k": -1.0}
		var u := uebrig(); var o := {"wer": "Rita", "t": "Nacht %d: noch %d %s!" % [naechte + 1, u, "Kante" if u == 1 else "Kanten"], "tipp": "Saugen oder besprühen macht sie rund. Beschütz den Urklecks!", "k": leben / LEBEN[stufe]}
		var b: Kante = null
		for k in kanten: if b == null or k.position.distance_to(ort) < b.position.distance_to(ort): b = k
		if b: o.ort = b.mitte() + Vector3(0, b.s, 0)
		return o
	if not kennt and g.au.vorbei(24) and Welt.ecke == Vector2i.ZERO: return {"wer": "Urklecks", "t": "Gähn! Ich bin der Urklecks. Je größer ich werde, desto mehr passt in deinen Tank.", "tipp": "Nachts wollen die Kanten mich eckig machen. Komm mal rüber!", "k": -1.0, "ort": ort + Vector3(0, radius() * 2 + 1, 0)}
	return {}
func hunger() -> Dictionary:
	if stufe >= 4: return {}
	var o := {"wer": "Urklecks", "t": "Ich will wachsen! Noch %d Murmeln bis Stufe %d." % [braucht() - satt, stufe + 1], "tipp": "Bring mir deine Murmeln!" if murmeln else "Murmeln gibt es für Kanten in der Nacht, für Schätze und für Erfolge" if not friedlich() else "Murmeln stecken in Beerenblasen, Schätzen und Erfolgen", "k": float(satt) / braucht()}
	if murmeln: o.ort = ort + Vector3(0, radius() * 2 + 1, 0)
	return o
func sichern() -> Dictionary: return {"stufe": stufe, "satt": satt, "murmeln": murmeln + _kug.size(), "naechte": naechte, "ort": ort, "kennt": kennt, "richtung": richtung}
func laden(d: Dictionary) -> void:
	if d.is_empty(): return
	stufe = d.stufe; satt = d.satt; murmeln = d.murmeln; naechte = d.naechte; ort = d.ort; kennt = d.kennt; richtung = d.richtung; da = true
