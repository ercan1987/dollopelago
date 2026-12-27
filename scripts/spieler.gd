class_name Spieler
extends Node3D
## Ich-Perspektive: laufen, springen, schwimmen, rutschen, federn. Kollision direkt gegen das Abstandsfeld
var w: Welt
var cam := Camera3D.new()
var v := Vector3.ZERO
var dreh := PI
var neig := -.08
var will := Vector2.ZERO          # Laufrichtung, x seitlich, y vor
var sprung := false
var steht := false
var schwimmt := false
var stoff := 0
var weg := false                  # Pistole weg, damit man das Stück beim Einstellen sieht
var klein := 1.0                  # am Handy ist sie kleiner und gibt die Sicht frei
var selbst := false               # hüpft von selbst über Stufen
var _haengt := 0.0
var _haelt := 0.0                  # gerade gegen etwas gedrückt
var geraet := Node3D.new()        # Spritzpistole
var kugel := MeshInstance3D.new()
var muendung := Node3D.new()
var ruck := 0.0
var _luft := 0.0
var _wipp := 0.0
var _seh := 1.5
var _s := 0.0
var _fall := 0.0
var faehrt: Fahrzeug = null
var zeigt := 1.0                  # Pistole ist beim Fahren weggesteckt, bis man sie benutzt
var benutzt := false
var schwebe := 0.0                 # Wolkenwatte: federleicht
var wand := 0                     # Stoff der Wand, die ich berühre
var sprung_ab := 0.0
var hoehe := 0.0                  # höchster Punkt seit dem Absprung
var rutsch := 0.0
var spur := {}                    # wann zuletzt gefedert, geschwebt, geklettert
var zeit := 0.0
var links := 1.0                  # -1: Pistole in der linken Hand
const R := .36
func bau(welt: Welt, mat: Material) -> void:
	w = welt; _mat = mat; add_child(cam); cam.fov = 72; cam.near = .06; cam.far = 400; cam.position.y = 1.5
	var k := Bau.new(); var g := Color("ffb52e"); var t := Color("2b2640"); var c := Color("ff7a5c")
	k.lathe(Vector3(0, 0, .15), [[0, 0], [.07, 0], [.085, .05], [.075, .3], [.06, .42], [.1, .5], [.115, .54], [.085, .55], [.07, .5], [.05, .44], [0, .42]], c, 28, Basis(Vector3.RIGHT, -PI / 2)); k.lathe(Vector3(0, 0, -.12), [[.085, -.01], [.102, .01], [.105, .03], [.102, .05], [.085, .07]], g, 28, Basis(Vector3.RIGHT, -PI / 2))
	k.ball(Vector3(0, -.13, .12), Vector3(.045, .12, .055), t, 9, Basis(Vector3.RIGHT, .35)); k.lathe(Vector3(0, .07, .0), [[.05, -.02], [.075, 0], [.08, .025], [.065, .045], [.05, .03]], t, 20)
	k.ball(Vector3(.02, -.16, .16), Vector3(.085, .075, .09), Color("ffd9b8"), 10); k.ball(Vector3(.05, -.24, .34), Vector3(.085, .09, .2), Color("4f7fc0"), 10, Basis(Vector3.RIGHT, .3))
	var o := MeshInstance3D.new(); o.mesh = k.mesh(); o.material_override = mat; geraet.add_child(o); k = Bau.new(); k.ball(Vector3.ZERO, Vector3.ONE * .1, Color(1, 1, 1, .7), 20); kugel.mesh = k.mesh(); kugel.position = Vector3(0, .17, 0); kugel.material_override = mat.duplicate(); geraet.add_child(kugel)
	muendung.position = Vector3(0, 0, -.42); geraet.add_child(muendung); geraet.position = Vector3(.34, -.3, -.6); cam.add_child(geraet)
	for m: MeshInstance3D in [o, kugel]: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
## Jeder Aufsatz sieht vorn an der Pistole anders aus
const VORN := [.45, .56, .56, .74, .82, .74, .6, .58, .72, .56]
var _auf := MeshInstance3D.new()
var _auf_i := -1
var _mat: Material
var _auf_k := 1.0
var _auf_d := 0.0
func aufsatz(i: int, an: bool, dt: float) -> void:
	if i != _auf_i:
		if _auf_i < 0: geraet.add_child(_auf); _auf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _auf.position.z = -.38; _auf.material_override = _mat
		_auf_i = i; _auf.mesh = _kopfnetz(i); _auf_k = 0.0; _auf_d = 0.0; muendung.position.z = -VORN[i]
	_auf_k = move_toward(_auf_k, 1.0, dt * 5); _auf_d += dt * (14.0 if an else .6) if i in [5, 6] else 0.0
	var k := 1 + sin(_auf_k * PI) * .25; _auf.scale = Vector3.ONE * lerpf(.3, 1.35 if cam.fov < 80 else 1.0, _auf_k) * k * (1 + (sin(zeit * 30) * .05 if an else 0.0)); _auf.rotation = Vector3(0, 0, _auf_d) if i == 5 else Vector3(-_auf_d, 0, 0) if i == 6 else Vector3.ZERO
static func _kopfnetz(i: int) -> ArrayMesh:
	var k := Bau.new(); var g := Color("ffb52e"); var t := Color("2b2640"); var c := Color("ff7a5c"); var b := Color("2fa9a0"); var h := Color("fff6ec"); var v := Basis(Vector3.RIGHT, -PI / 2)
	match i:
		0: k.lathe(Vector3.ZERO, [[.07, 0], [.095, .02], [.1, .04], [.09, .06], [.06, .06]], g, 20, v)
		1: k.lathe(Vector3.ZERO, [[.05, -.02], [.085, .02], [.145, .1], [.16, .16], [.145, .17], [.11, .11], [0, .04]], g, 26, v)      # Schüssel
		2: k.box(Vector3(0, 0, -.05), Vector3(.2, .1, .12), t, .045, 3); k.box(Vector3(0, 0, -.12), Vector3(.42, .085, .1), g, .04, 3)      # breites Maul
		3: k.ball(Vector3(0, 0, -.02), Vector3(.09, .07, .07), t, 12); for s: float in [-1.0, 1.0]: k.box(Vector3(s * .1, 0, -.12), Vector3(.06, .06, .28), g, .028, 3); k.ball(Vector3(s * .1, 0, -.26), Vector3.ONE * .045, c, 10)
		4: k.lathe(Vector3.ZERO, [[.05, 0], [.075, .02], [.06, .05], [.06, .12], [.08, .14], [.06, .17], [.06, .24], [.09, .27], [.09, .32], [.05, .33], [0, .28]], g, 22, v)      # langes Rohr
		5: k.lathe(Vector3.ZERO, [[.1, 0], [.13, .02], [.1, .05]], t, 22, v); for j in 5: var r := .1 - j * .019; k.box(Vector3(cos(j * 1.3) * .02, sin(j * 1.3) * .02, -.06 - j * .045), Vector3(r * 2, r * 2, .055), g if j % 2 == 0 else h, minf(r * .7, .027), 3, Basis(Vector3.BACK, j * .5))      # Bohrer
		6: k.lathe(Vector3(0, 0, 0), [[0, -.02], [.15, -.02], [.165, 0], [.15, .02], [0, .02]], h, 26, Basis(Vector3.BACK, PI / 2)); for j in 8: var a := TAU * j / 8; k.ball(Vector3(0, sin(a), cos(a)) * .16, Vector3(.022, .034, .034), c, 8)
		7: k.ball(Vector3(0, 0, -.08), Vector3(.12, .12, .1), b, 16); k.lathe(Vector3.ZERO, [[.06, -.02], [.1, 0], [.1, .03], [.06, .04]], t, 20, v)      # weicher Ballen
		8: k.ball(Vector3(0, 0, -.01), Vector3(.08, .08, .05), t, 12); for j in 3: var a := TAU * j / 3 + PI / 2; var d := Vector3(cos(a), sin(a), 0); k.box(d * .1 + Vector3(0, 0, -.08), Vector3(.045, .045, .15), g, .02, 2, Basis(d.cross(Vector3.BACK).normalized(), .45)); k.box(d * .1 + Vector3(0, 0, -.2), Vector3(.04, .04, .13), c, .018, 2, Basis(d.cross(Vector3.BACK).normalized(), -.5))
		9: k.box(Vector3(0, 0, -.07), Vector3(.17, .17, .15), b, .05, 3); k.box(Vector3(0, 0, -.07), Vector3(.185, .045, .16), h, .02, 2); k.box(Vector3(0, 0, -.07), Vector3(.045, .185, .16), h, .02, 2)      # Paket
	return k.mesh()
## Beim Einstellen am Handy steigt die Kamera hinter dem Kopf hoch: So sieht man das Stück und den Platz drumherum
var _hoch := 0.0
func _ueberblick(dt: float) -> void:
	_hoch = lerpf(_hoch, 1.0 if weg else 0.0, 1 - exp(-dt * 6))
	if _hoch < .004: return
	var o := Vector3(0, 2.5, 2.1); var b := Basis(Vector3.UP, dreh); var a := position + Vector3(0, cam.position.y, 0); var k := 0.0      # nur so weit, wie Platz ist
	for i in 6:
		var q := a + b * o * (i + 1) / 6.0; if w.abstand(q) < .4 or stoer.any(func(e: Vector3) -> bool: return e.distance_to(q) < 2.9): break
		k = (i + 1) / 6.0
	_frei = lerpf(_frei, k, 1 - exp(-dt * 8)); cam.position += Basis.IDENTITY * o * _frei * _hoch; _tief = lerpf(_tief, tiefer, 1 - exp(-dt * 7)); cam.rotation.x = maxf(-1.45, neig - (.34 * _frei + .24 * _tief) * _hoch)
var _frei := 1.0
var stoer: Array = []              # Fahrzeuge in der Nähe, in die die Kamera nicht hineinsteigen soll
var tiefer := 0.0                 # Auswahl offen: Kamera schaut tiefer, damit das Stück darüber zu sehen ist
var _tief := 0.0
func blick() -> Vector3: return -cam.global_basis.z
func auge() -> Vector3: return cam.global_position
func schaue(d: Vector2) -> void: dreh = wrapf(dreh - d.x, -PI, PI); neig = clampf(neig - d.y, -1.5, 1.45)
func schritt(dt: float) -> void:
	zeit += dt; zeigt = move_toward(zeigt, 0.0 if (faehrt or weg) and not benutzt else 1.0, dt * 4); geraet.visible = zeigt > .02
	if faehrt: _mitfahren(dt); return
	schwebe = maxf(0, schwebe - dt)
	schwimmt = position.y < Welt.WASSER - .75; var r := Basis(Vector3.UP, dreh); var wo := r * Vector3(will.x, 0, -will.y); if wo.length() > 1: wo = wo.normalized()
	var glatt := steht and Welt.kann(stoff, Welt.SEIFE); var tempo := 3.6 if schwimmt else 15.0 if steht and Welt.kann(stoff, Welt.TURBO) else 5.6; var zug := 1.2 if glatt else 12.0 if steht else 3.5 if not schwimmt else 5.0
	var h := Vector3(v.x, 0, v.z).lerp(wo * (tempo * (1.7 if glatt else 1.0)), minf(1, dt * zug)) if not (glatt and wo == Vector3.ZERO) else Vector3(v.x, 0, v.z) * (1 - dt * .15); v.x = h.x; v.z = h.z
	if schwimmt:
		v.y = lerpf(v.y, clampf((Welt.WASSER - .55 - position.y) * 4, -2, 2.4), minf(1, dt * 5))
		if sprung: v.y = 5.5; sprung = false
	else: v.y -= (17.0 if schwebe <= 0 else 4.5) * dt; _honig()
	if steht: _luft = .12
	_luft -= dt; _haelt -= dt
	if sprung and _luft <= 0 and _haelt > 0 and v.y < 2.0 and w.strahl(position + Vector3(0, .3, 0), Vector3.DOWN, 1.0) != null: _luft = .1      # an eine Wand gedrückt steht man nicht ganz auf dem Boden, springen soll trotzdem gehen
	if sprung and _luft > 0: v.y = 7.0; _luft = 0; steht = false; Sfx.play("hopp", -8)
	sprung = false; v = v.limit_length(26); _fall = minf(_fall, v.y); var war := steht; steht = false
	var n := maxi(1, ceili(v.length() * dt / .16)); var vor := position
	for i in n: position += v * dt / n; _loese()
	position.x = clampf(position.x, Welt.O.x + .8, Welt.O.x + 101.4); position.z = clampf(position.z, Welt.O.z + .8, Welt.O.z + 101.4); hoehe = maxf(hoehe, position.y)
	if glatt and steht: rutsch += Vector2(v.x, v.z).length() * dt
	elif steht: rutsch = 0
	if steht: sprung_ab = position.y; hoehe = position.y
	if selbst and (war or steht or _haelt > 0) and wo.length() > .5 and not glatt and v.y < 2.0:      # am Handy: hängt man an einer Stufe, hüpft es von selbst
		_haengt = _haengt + dt if (position - vor).dot(wo.normalized()) < tempo * wo.length() * dt * .4 else minf(_haengt, 0.0)
		if _haengt > .14: _haengt = -.3; sprung = w.abstand(position + wo.normalized() * .8 + Vector3(0, 1.45, 0)) > .3
	else: _haengt = move_toward(_haengt, 0, dt)
	if steht and not war: if _fall < -5: ruck = maxf(ruck, .5); Sfx.play("landen", -8)
	if steht: _fall = 0
	# Schritte
	var g := Vector2(v.x, v.z).length(); if steht and g > 1 and not glatt: _s += g * dt; if _s > 2.1: _s = 0; Sfx.play("schritt", -14, .8 if stoff == Welt.SAND else 1.1)
	_wipp = lerpf(_wipp, g if steht else 0.0, minf(1, dt * 8)); var t := _s / 2.1 * TAU; ruck = maxf(0, ruck - dt * 3); _seh = lerpf(_seh, 1.5, minf(1, dt * 10))
	cam.position.y = _seh + sin(t) * .035 * minf(1, _wipp / 5) - ruck * .16; cam.rotation = Vector3(neig, 0, -will.x * .012); rotation.y = dreh; geraet.position = Vector3(links * ((.34 if cam.fov < 80 else .24) + (1 - klein) * .3) + cos(t * .5) * .012 * _wipp / 5, -.3 - (1 - klein) * .16 + sin(t) * .01 * _wipp / 5 - ruck * .03 - (1 - zeigt) * .5, -.6 + ruck * .05)
	cam.position.z = 0.0; _ueberblick(dt)
## Drei Kugeln vom Fuß bis zum Kopf aus dem Material schieben
func _loese() -> void:
	for h: float in [R, .95, 1.45]:
		var p := position + Vector3(0, h, 0); var d := w.abstand(p)
		if d >= R: continue
		var n := w.normale(p)
		if d < -.5: position.y += .3; v.y = maxf(v.y, 0); continue
		if n.y > .55 and h < 1.2:
			var alt := position.y; position.y += minf(.5, (R - d) / n.y); stoff = w.stoff(p - n * (d + .15)); steht = true; _seh = clampf(_seh - (position.y - alt), 1.1, 1.5)
			if Welt.kann(stoff, Welt.GUMMI) and v.y < -2.0: spur["Gummi"] = zeit; v.y = minf(15.5, -v.y * .72 + 5.4); steht = false; if Welt.kann(stoff, Welt.WOLKE): schwebe = 3.2; ruck = .7; Sfx.play("boing", -4, clampf(1.5 - v.y * .05, .6, 1.4)); return
			if Welt.kann(stoff, Welt.WOLKE): spur["Wolke"] = zeit; schwebe = 3.2; if v.y < 1: v.y = 6.5; steht = false; Sfx.play("boing", -12, 1.7); return
			if Welt.kann(stoff, Welt.SEIFE): v = v.slide(n) if v.dot(n) < 0 else v
			else: v.y = maxf(v.y, -.5 if v.y > -1 else 0)
		else: _haelt = .15; position += n * (R - d); wand = maxi(wand, 0) if h > 1.2 else w.stoff(p - n * (d + .15)); var k := v.dot(n); if k < 0: v -= n * k

func _honig() -> void:
	if Welt.kann(wand, Welt.HONIG) and will.y > .2: v.y = maxf(v.y, 4.4); _luft = .12; spur["Honig"] = zeit
	wand = 0
func _mitfahren(dt: float) -> void:
	var alt := faehrt.gier; faehrt.schritt(dt, will.y, will.x); dreh = wrapf(dreh + (faehrt.gier - alt), -PI, PI); position = position.lerp(faehrt.sitz(), minf(1, dt * 22)); v = Vector3.ZERO; steht = false; schwimmt = false; ruck = maxf(faehrt.rumms * .5, ruck - dt * 3); hoehe = position.y; sprung_ab = position.y
	rotation.y = dreh; cam.position.y = 1.5 + sin(Time.get_ticks_msec() * .03) * .006 * minf(1, absf(faehrt.tempo) * .3) - ruck * .12; cam.rotation = Vector3(neig, 0, clampf(-will.x * faehrt.tempo * .004, -.08, .08)); geraet.position = Vector3(links * (.34 if cam.fov < 80 else .24), -.3 - ruck * .03 - (1 - zeigt) * .5, -.6 + ruck * .05)
