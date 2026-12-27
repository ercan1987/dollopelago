class_name Hud
extends Control
## Anzeige: Auftrag, Wegweiser, Material- und Formenwahl, Mischer, Fingersteuerung. Alles rund
var g: Spiel
var fett: Font = load("res://assets/fonts/titel.woff2")
var text: Font = load("res://assets/fonts/text.woff2")
var safe_k := 1.0
var alt := false
var neu_t := 0.0
var blitz := 0.0
var _sag := ""
var _sag_t := 0.0
var _plus: Array = []
var neu_form := 0.0
var funk_t := 99.0                 # seit wann die Funktionsleiste offen ist
var stoff_t := 9.0                 # seit dem letzten Wechsel des Stoffs: dann stehen am Rechner kurz alle da
var fein_t := 0.0
var _pok := ""
var _pok_t := 0.0
var _bild := 0
var buch_tab := 0
var _kart := 70.0                  # Unterkante der Auftragskarte
var _kn := {}
var pult := Pult.new()             # Anzeige am Handy
const HELL := Color("fff6ec")
const TIN := Color("2b2640")
const KOR := Color("ff7a5c")
const GELB := Color("ffc53d")
const TUE := Color("2fa9a0")
func _ready() -> void:
	pult.h = self; pult.g = g
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; zeichen_orte(); var bo: Image = load("res://assets/ui/zeichen.res").duplicate(); bo.generate_mipmaps(); _scheibe = ImageTexture.create_from_image(bo); texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	ruhig.set_anchors_and_offsets_preset(PRESET_FULL_RECT); ruhig.mouse_filter = MOUSE_FILTER_IGNORE; ruhig.show_behind_parent = true; ruhig.draw.connect(_ruhig_malen); add_child(ruhig)
func sage(s: String) -> void: _sag = s; _sag_t = 3.4
func plus(a: String) -> void: _plus.append([a, 0.0]); sage({"pilz": "Leuchtpilz!", "saft": "Blubberbeere!", "glut": "Glutstein! Heiß!", "honig": "Honig!", "watte": "Wolkenwatte! Määh!"}[a] + " Ab damit in den Mischer")
func _process(dt: float) -> void:
	_sag_t -= dt; neu_t += dt; blitz = maxf(0, blitz - dt * 1.4); neu_form -= dt; funk_t += dt; fein_t += dt; stoff_t += dt; _pok_t -= dt; _fu_t -= dt; vorhang = maxf(0, vorhang - dt * 1.6); treffer = maxf(0, treffer - dt * 1.8); if vorhang <= 0: vorhang_t = "Gute Reise!"
	_bild += 1
	if _bild % 2 and g._lupe <= .024: return      # 30 Bilder je Sekunde reichen der Anzeige
	queue_redraw(); ruhig.visible = g.stand == "spiel"; if not ruhig.visible: _rk = 0; return
	if g.hand(): pult.schritt(dt * 2)
	var k := _schluessel(); if k != _rk: _rk = k; ruhig.queue_redraw()
## Werkzeuge, Stoffe, Knöpfe und Karten ändern sich selten. Sie liegen auf einer eigenen Schicht und werden nur neu gemalt, wenn sich etwas daran ändert
var ruhig := Control.new()
var _rk := 0
var _kn_r := {}
func _schluessel() -> int:
	var fo := g.fo; var n := g.nacht_; var x := g.texte()
	return hash([size, x.wer, x.t, x.tipp, int(x.k * 200), minf(1, neu_t * 2), g.form, fo.wahl.get(g.form, 0), funk_t < 6.0, stoff_t < 2.5, fo.fein, fo.fest.is_empty(), fo.last.is_empty(), fo.mass, g.mat, g.lager, g.vorlage_i, g.vorlagen.size(), g.moebel_i, g.saugen, g.spruehen, n.visier != null, g.sp.faehrt != null, g._nah, g._nah_f != null, g.rennen.an, g.w.rueck.size() > 0, Sfx.on, g.einst, int(g.t * 15) if neu_form > 0 else 0, n.visible, n.stufe, n.satt, n.murmeln, n.ecken, n.eckig, n.laeuft, n.warnt(), int(g.tageszeit), int(n.leben), g.besuch, pult.schluessel() if g.hand() else []])
func _ruhig_malen() -> void:
	if g.stand != "spiel": return
	var alt := _kn; _kn = {}; _zi = ruhig; var a := flaeche(); var hoch := size.x < size.y; var x := g.texte()
	if g.hand(): pult.ruhig(a, hoch, x); _texte_raus(); _zi = self; _kn_r = _kn; _kn = alt; return
	_auftrag(a, x); _klecks(a, hoch); _formen(a, hoch)
	var m := Vector2(a.end.x - 28, a.position.y + 28); _kn["ton"] = Rect2(m - Vector2.ONE * 24, Vector2.ONE * 48); kreis(m, 19, Color(TIN, .75)); zei("ton_an" if Sfx.on else "ton_aus", m, 12, HELL); var bu := m + Vector2(0, 48); _kn["buch"] = Rect2(bu - Vector2.ONE * 24, Vector2.ONE * 48); kreis(bu, 19, Color(TIN, .75)); _stern(bu, 11, GELB)
	if g.w.rueck.size() and g.fo.fest.is_empty(): var zu := bu + Vector2(0, 48); _kn["zurueck"] = Rect2(zu - Vector2.ONE * 24, Vector2.ONE * 48); kreis(zu, 19, Color(TIN, .75)); zei("zurueck", zu, 17, HELL); kreis(zu + Vector2(-15, 13), 8, TIN); tx(text, zu + Vector2(-23, 17), "Z", 11, HELL, HORIZONTAL_ALIGNMENT_CENTER, 16)
	var L := []; if g._nah: L.append(["misch", "E: Mischen", GELB])
	if g.sp.faehrt: L.append(["steig", "F: Aussteigen", HELL])
	elif g._nah_f: L.append(["steig", "F: Einsteigen", Color("9fe0c8")])
	if g.sp.faehrt:      # beim Fahren am Rand, damit die Sicht frei bleibt
		var y := maxf(a.position.y + (108 if g.w.rueck.is_empty() else 156), _kl.end.y + 10 if _kl.size.x and _kl.end.x > a.end.x - 130 else 0.0)
		for e: Array in L: var b := breit(fett, e[1], 15) + 30; _knopf(e[0], Rect2(a.end.x - b - 8, y, b, 38), e[1], e[2], 15); y += 48
	else:
		var bs := 0.0
		for e: Array in L: bs += breit(fett, e[1], 18) + 44
		var bx := size.x / 2 - bs / 2
		for e: Array in L: var b := breit(fett, e[1], 18) + 36; _knopf(e[0], Rect2(bx, a.end.y - (238 if _wahl() else 90), b, 46), e[1], e[2], 18); bx += b + 8
	_texte_raus(); _zi = self; _kn_r = _kn; _kn = alt
func gr() -> float: return 1.22 if g.einst.gross else 1.0
func pokal(n: String) -> void: _pok = n; _pok_t = 4.0
func flaeche() -> Rect2: var i := g.info; return Rect2(Vector2(i.get("l", 0.0), i.get("t", 0.0)) * safe_k, size - Vector2(float(i.get("l", 0.0)) + float(i.get("r", 0.0)), float(i.get("t", 0.0)) + float(i.get("b", 0.0)) * .7) * safe_k)
## Kreise und runde Kästen kommen aus einer einzigen Scheiben-Textur, Texte werden gesammelt und nach Schrift sortiert.
## So braucht die ganze Anzeige nur eine Handvoll Zeichenaufrufe statt 150
var _scheibe: ImageTexture
var _tl := {}
var _zi: CanvasItem = self         # worauf gerade gemalt wird: die Anzeige selbst oder ihre ruhige Schicht
## Alle Zeichen liegen mit der Scheibe auf einem Bogen, gemalt von tools/zeichen.gd
const KLEIN := ["minus", "plus", "kreuz", "rechts", "links", "hoch", "runter", "lachen", "ringdick", "ringduenn", "voll1", "voll2", "voll3", "voll4", "voll5", "voll6", "voll7", "voll8", "voll9", "voll10", "voll11", "voll12", "voll13", "voll14", "voll15", "voll16"]
static var _orte := {}
static func zeichen_orte() -> Dictionary:
	if _orte: return _orte
	var P := []
	for y in 10: for x in 8: if x > 1 or y > 1: P.append(Vector2(x, y) * 128)
	var G: Array = Former.FUNK.keys() + ["stern", "ton_an", "ton_aus", "zurueck", "regler", "helm", "uhr", "saugen", "hopp", "haken"] + Moebel.ARTEN.map(func(e: Array) -> String: return "mo_" + e[0])
	for i in G.size(): _orte[G[i]] = Rect2(P[i], Vector2(128, 128))
	for i in KLEIN.size(): _orte[KLEIN[i]] = Rect2(P[G.size() + i / 4] + Vector2(i % 2, (i / 2) % 2) * 64, Vector2(64, 64))
	return _orte
func zei(n: String, p: Vector2, r: float, c := Color.WHITE) -> void: r *= 64.0 / 60.0; _zi.draw_texture_rect_region(_scheibe, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), _orte[n], c)
func _stern(p: Vector2, r: float, c: Color) -> void: zei("stern", p, r * 1.18, c)
func kasten(r: Rect2, c: Color, rad := 18) -> void:
	var e := minf(rad, minf(r.size.x, r.size.y) / 2); if e <= 0: return
	var X := [r.position.x, r.position.x + e, r.end.x - e, r.end.x]; var Y := [r.position.y, r.position.y + e, r.end.y - e, r.end.y]
	for ij in 9:
		var i := ij % 3; var j := ij / 3; var q := Rect2(X[i], Y[j], X[i + 1] - X[i], Y[j + 1] - Y[j])
		if q.size.x > 0 and q.size.y > 0: _zi.draw_texture_rect_region(_scheibe, q, Rect2(2 if i == 0 else 128 if i == 2 else 120, 2 if j == 0 else 128 if j == 2 else 120, 126 if i != 1 else 8, 126 if j != 1 else 8), c)
func kreis(p: Vector2, r: float, c: Color) -> void: r *= 128.0 / 126.0; _zi.draw_texture_rect_region(_scheibe, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), Rect2(0, 0, 256, 256), c)
func tx(f: Font, p: Vector2, s: String, z: int, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT, b := -1.0) -> void:
	var k := [f, z, 0]
	if not _tl.has(k): _tl[k] = []
	_tl[k].append([p, s, al, b, c])
func rand(f: Font, p: Vector2, s: String, al: int, b: float, z: int, d: int, c: Color) -> void:
	var k := [f, z, d]
	if not _tl.has(k): _tl[k] = []
	_tl[k].append([p, s, al, b, c])
func _texte_raus() -> void:
	for k: Array in _tl: if k[2]: for e: Array in _tl[k]: _zi.draw_string_outline(k[0], e[0], e[1], e[2], e[3], k[1], k[2], e[4])      # Ränder zuerst
	for k: Array in _tl: if not k[2]: for e: Array in _tl[k]: _zi.draw_string(k[0], e[0], e[1], e[2], e[3], k[1], e[4])
	_tl.clear()
func breit(f: Font, s: String, z: int) -> float: return f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
func _draw() -> void:
	_kn.clear(); var a := flaeche(); var hoch := size.x < size.y
	if g.stand != "spiel":
		match g.stand:
			"titel": _titel(a, hoch)
			"misch": _mischer(a, hoch)
			"buch": _buch(a, hoch)
			"kiste": pult.palette(a)
			"lern": pult.lern(a, hoch)
		_texte_raus(); return
	_kn.merge(_kn_r); var x := g.texte(); _blasen(); _wegweiser(a, x); _rotpfeil(a); if g.hand(): pult.lebendig(a)
	_kreuz()
	if g.sp.faehrt: var t := "%d km/h" % int(absf(g.sp.faehrt.tempo) * 3.6); rand(fett, Vector2(size.x / 2 - 100, a.end.y - (118 if not g.hand() else 72 if not hoch else 276)), t, HORIZONTAL_ALIGNMENT_CENTER, 200, 24, 8, TIN); tx(fett, Vector2(size.x / 2 - 100, a.end.y - (118 if not g.hand() else 72 if not hoch else 276)), t, 24, GELB, HORIZONTAL_ALIGNMENT_CENTER, 200)
	if g.rennen.an:
		var y := a.position.y + (_kart + 40 if hoch else 40.0); var cx := size.x / 2 if hoch or g.hand() else (a.position.x + 10 + minf(a.size.x - 76, 470) + a.end.x - 56) / 2; var u := g.rennen.uhr(g.rennen.zeit); var t2 := "Tor %d von %d" % [g.rennen.i + 1, g.rennen.tore().size()] + ("   Bestzeit " + g.rennen.uhr(g.rennen.best.zeit) if g.rennen.hier() else "")
		for e: Array in [[fett, u, 30, 9, GELB, 0.0], [text, t2, 14, 6, HELL, 20.0]]: rand(e[0], Vector2(cx - 150, y + e[5]), e[1], HORIZONTAL_ALIGNMENT_CENTER, 300, e[2], e[3], TIN); tx(e[0], Vector2(cx - 150, y + e[5]), e[1], e[2], e[4], HORIZONTAL_ALIGNMENT_CENTER, 300)
	_texte_raus()
	if _pok_t > 0 and (g.wild.titel_t > 0 or _fu_t > 0): _pok_t = 4.0      # erst der Inselname, dann der Erfolg
	elif _pok_t > 0: var k := minf(1, (4 - _pok_t) * 4) * minf(1, _pok_t * 3); var b := breit(fett, _pok, 22) + 90; var p := Vector2(size.x / 2 - b / 2, size.y * .22 - (1 - k) * 60); kasten(Rect2(p + Vector2(0, 4), Vector2(b, 56)), Color(TIN, k), 28); kasten(Rect2(p, Vector2(b, 56)), Color(GELB, k), 28); _stern(p + Vector2(32, 28), 15, Color(HELL, k)); tx(text, p + Vector2(58, 21), "Erfolg", 13, Color(TIN, k * .7)); tx(fett, p + Vector2(58, 43), _pok, 22, Color(TIN, k))
	_texte_raus(); _fund(a); _inselname(a, hoch); _texte_raus(); _meldung(a, hoch); _texte_raus()
	if vorhang > 0: _zi.draw_rect(Rect2(Vector2.ZERO, size), Color(HELL, minf(1, vorhang))); tx(fett, Vector2(0, size.y / 2), vorhang_t, 34, Color(KOR, minf(1, vorhang)), HORIZONTAL_ALIGNMENT_CENTER, size.x); _texte_raus()
	if treffer > 0: for i in 5: _zi.draw_rect(Rect2(Vector2.ONE * (i * 9 + 4), size - Vector2.ONE * (i * 18 + 8)), Color(KOR, treffer * (.75 - i * .14)), false, 9)      # eckiger Rahmen
	if blitz > 0: _zi.draw_rect(Rect2(Vector2.ZERO, size), Color(1, .95, .85, blitz))
var sag_ort := Rect2()             # wo die Meldung zuletzt wirklich gemalt wurde, für die Tests
func _meldung(a: Rect2, hoch: bool) -> void:
	sag_ort = Rect2(); if _sag_t <= 0: return
	var li := 0.0; var mx := size.x / 2 + li / 2; var z := 20 if not g.hand() else 17; while breit(text, _sag, z) > a.size.x - 50 - li and z > 12: z -= 1
	var b := breit(text, _sag, z) + 34; var al := minf(1, _sag_t * 3); var y := size.y * (.36 if hoch else .34)
	if g.hand(): y = maxf(pult.frei.position.y + 2, size.y * (.27 if hoch else .24))
	sag_ort = Rect2(mx - b / 2, y, b, 40); kasten(sag_ort, Color(TIN, .85 * al), 20); tx(text, Vector2(mx - b / 2 + 17, y + 27), _sag, z, Color(HELL, al))
func _knopf(n: String, r: Rect2, t: String, c: Color, z: int) -> void: _kn[n] = r.grow(6); kasten(Rect2(r.position + Vector2(0, 4), r.size), TIN, 23); kasten(r, c, 23); tx(fett, r.position + Vector2(0, r.size.y / 2 + z * .37), t, z, TIN, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
## Sprechblasen über den Bewohnern
func _blasen() -> void:
	var a := flaeche(); var hoch := size.x < size.y; var R := pult.frei
	if not g.hand(): R = Rect2(a.position + Vector2(8, _kart + (14 if size.y > 480 else 62) + (62 if g.rennen.an and hoch else 44 if hoch else 0)), Vector2.ZERO); R.end = Vector2(a.end.x - (8 if hoch else 60), a.end.y - 200.0)
	var alt: Array[Rect2] = []; var my := size.y * (.36 if hoch else .34) if not g.hand() else maxf(R.position.y + 2, size.y * (.27 if hoch else .24))      # die Meldung in der Mitte bleibt lesbar
	for x in g.leute:
		if x.satz_t <= 0 or x.position.distance_to(g.sp.position) > 14: continue
		var o: Vector3 = x.position + Vector3(0, 1.55 * x.scale.y, 0); if g.sp.cam.is_position_behind(o): continue
		var p := g.sp.cam.unproject_position(o); if p.x < 0 or p.x > size.x or p.y < R.position.y - 40 or p.y > R.end.y + 90: continue
		var z := 15; while breit(text, x.satz, z) + 24 > R.size.x and z > 11: z -= 1
		var b := breit(text, x.satz, z) + 24; var k := minf(1, x.satz_t * 4); var q := Rect2(clampf(p.x - b / 2, R.position.x, maxf(R.position.x, R.end.x - b)), clampf(p.y - 46, R.position.y, R.end.y - 32), b, 32)
		if _sag_t > 0 and q.end.y > my - 4 and q.position.y < my + 44: q.position.y = my - 40 if my - 40 >= R.position.y else my + 48
		if alt.any(func(e: Rect2) -> bool: return e.intersects(q)): continue
		alt.append(q)
		if absf(p.x - q.get_center().x) < b / 2 - 14 and absf(p.y - 46 - q.position.y) < 4: _zi.draw_colored_polygon(PackedVector2Array([Vector2(p.x - 7, q.end.y - 2), Vector2(p.x + 7, q.end.y - 2), Vector2(p.x, q.end.y + 9)]), Color(HELL, k))
		kasten(q, Color(HELL, k), 16); tx(text, q.position + Vector2(12, 21), x.satz, z, Color(TIN, k))
func _kreuz() -> void:
	var c := size / 2 if not g.hand() else pult.kreuz(); var fo := g.fo; var k := g.nacht_.visier; var f := KOR if g.saugen or k or not fo.ok else Color(Welt.FARBE[g.mat]); var r := 11.0 + (sin(g.t * 30) * 2 if g.saugen or g.spruehen else 0.0) + (4.0 if k else 0.0)
	if not g.hand() or g.hd.zeig == null and fo.fest.is_empty(): zei("ringdick", c, r / .8, Color(TIN, .55)); zei("ringduenn", c, r / .8, KOR if k or not fo.ok else HELL); kreis(c, 3.4, TIN); kreis(c, 2.4, f)
	if k:      # Kante im Visier: wie rund ist sie schon?
		var b := 74.0; var p := c + Vector2(-b / 2, 26); kasten(Rect2(p - Vector2(3, 3), Vector2(b + 6, 14)), Color(TIN, .85), 7); kasten(Rect2(p, Vector2(b, 8)), Color(HELL, .25), 4); kasten(Rect2(p, Vector2(maxf(8, b * k.leben / k.voll), 8)), KOR, 4); return
	# Was entsteht hier gerade, oder was könnte man einsaugen?
	var s := fo.text; var gut := fo.ok; if s == "" and not g.spruehen and not (g.sp.faehrt and not g.saugen): s = g.gegenname(); gut = true
	if s == "": return
	var ko: int = fo.plan.get("k", 0) if fo.text != "" and gut else 0; var z := 15; var li := 6.0; while breit(text, s, z) + (52 + breit(text, str(ko), z) if ko else 26.0) > size.x - li - 8 and z > 11: z -= 1
	var b := breit(text, s, z) + 26 + (breit(text, str(ko), z) + 26 if ko else 0.0); var p := Vector2(clampf(c.x - b / 2, li, maxf(li, size.x - b - 6)), c.y - 54 if not g.hand() and size.y < 490 else c.y + 26); kasten(Rect2(p, Vector2(b, 28)), Color(TIN if gut else Color("8f2a24"), .82), 14); tx(text, p + Vector2(13, 19), s, z, HELL)
	if ko: var q := p + Vector2(b - 19 - breit(text, str(ko), z), 14); kreis(q, 6, Color(Welt.FARBE[g.mat])); tx(text, q + Vector2(10, 5), str(ko), z, GELB)
## Woher die Kanten kommen
func _rotpfeil(a: Rect2) -> void:
	var n := g.nacht_; if not n.warnt() and not (n.laeuft and n.kanten.is_empty()): return
	var o := n.tor() + Vector3(0, 2.5, 0); var c := g.sp.cam; var hinten := c.is_position_behind(o); var p := c.unproject_position(o); var r := a.grow(-54); var ob := maxf(90, _kart + 40); r.position += Vector2(52, ob); r.size -= Vector2(78, 130 + ob)
	if g.hand(): r = pult.innen(24)
	if hinten or not r.has_point(p): var q := (p - size / 2) * (-1.0 if hinten else 1.0); q = q.normalized() * size.length(); p = (size / 2 + q).clamp(r.position, r.end)
	var w := 15 + sin(g.t * 6) * 2.5; _zi.draw_rect(Rect2(p - Vector2.ONE * (w + 3), Vector2.ONE * (w + 3) * 2), HELL); _zi.draw_rect(Rect2(p - Vector2.ONE * w, Vector2.ONE * w * 2), Color("e23b2e")); _zi.draw_colored_polygon(PackedVector2Array([p + Vector2(-8, -5), p + Vector2(8, -5), p + Vector2(0, 9)]), HELL)
## Urklecks, Murmeln, Tageszeit und eigene Ecken auf einen Blick
var _kl := Rect2()
func _klecks(a: Rect2, hoch: bool) -> void:
	var n := g.nacht_; _kl = Rect2(); if not n.visible or not g.au.vorbei(1) or g.rennen.an: return
	var b := 256.0; var h := 38.0; var p := a.position + Vector2(10, _kart + 12); if not hoch: p = Vector2(maxf(a.position.x + 10 + minf(a.size.x - 76, 470) + 10, a.end.x - 60 - b), a.position.y + 10); if p.x + b > a.end.x - 56: p = a.position + Vector2(10, _kart + 12)
	_kl = Rect2(p, Vector2(b, h)); kasten(Rect2(p + Vector2(0, 3), _kl.size), Color(TIN, .5), 19); kasten(_kl, HELL, 19)
	# Uhr: gelber Bogen für den Tag, dunkler für die Nacht
	var m := p + Vector2(20, 19); var ge := Nacht.TAG + Nacht.NACHT; var u := g.tageszeit / ge; zei("uhr", m, 13.4); var w := -PI / 2 + TAU * u; kreis(m + Vector2(cos(w), sin(w)) * 11, 4.2, KOR if n.warnt() or n.laeuft else TIN)
	if n.warnt(): tx(text, m + Vector2(-10, 5), str(int(n.bis())), 12, KOR, HORIZONTAL_ALIGNMENT_CENTER, 20)
	# Urklecks: Stufe und wie satt er ist, in der Nacht wie viel Leben er noch hat
	var q := p + Vector2(54, 19); if n.eckig: _zi.draw_rect(Rect2(q - Vector2(12, 12), Vector2(24, 24)), Color("8d92ac"))
	else: kreis(q, 14, Color("ffb02e")); kreis(q + Vector2(-4, -11), 6, Color("ffc45e"))
	for s: float in [-4.5, 4.5]: kreis(q + Vector2(s, -1), 2, TIN)
	zei("lachen", q + Vector2(0, 5), 5, TIN); var k: float = n.leben / Nacht.LEBEN[n.stufe] if n.laeuft else 1.0 if n.stufe >= 4 else float(n.satt) / n.braucht(); var rr := Rect2(q + Vector2(20, 3), Vector2(62, 8)); tx(text, q + Vector2(20, -2), "Stufe %d" % n.stufe if not n.laeuft else "Leben", 12, TIN); kasten(rr, Color(TIN, .16), 4); if k > .02: kasten(Rect2(rr.position, Vector2(maxf(8, rr.size.x * k), 8)), KOR if n.laeuft else TUE, 4)
	# Murmeln im Beutel
	var mm := p + Vector2(156, 19); kreis(mm, 9, Color("8f7fe0")); kreis(mm + Vector2(2, 2), 4, Color("7ef0c8")); kreis(mm + Vector2(-3, -4), 2.4, Color.WHITE); tx(fett, mm + Vector2(13, 6), str(n.murmeln), 16, TIN)
	for i in 3: var e := p + Vector2(212 + i * 13, 19); if i < n.ecken: _zi.draw_rect(Rect2(e - Vector2(5, 5), Vector2(10, 10)), Color("e23b2e"))
	else: kreis(e, 5, TUE)
func _auftrag(a: Rect2, x: Dictionary) -> void:
	var b := minf(a.size.x - 76, 470); var z := 18 if b > 380 else 16; var zt := 14; var h1 := text.get_multiline_string_size(x.t, HORIZONTAL_ALIGNMENT_LEFT, b - 78, z).y; var h2 := text.get_multiline_string_size(x.tipp, HORIZONTAL_ALIGNMENT_LEFT, b - 78, zt).y; var h := h1 + h2 + 20 + (12 if x.k >= 0 else 0); var k := 1 - pow(1 - minf(1, neu_t * 2), 3); var p := a.position + Vector2(10, 10 - (1 - k) * (h + 30))
	_kart = h + 10
	kasten(Rect2(p + Vector2(0, 3), Vector2(b, h)), Color(TIN, .5), 24); kasten(Rect2(p, Vector2(b, h)), HELL, 24); var m := p + Vector2(34, minf(h / 2, 40)); _kopf(m, x.wer)
	_zi.draw_multiline_string(text, p + Vector2(66, 10 + z), x.t, HORIZONTAL_ALIGNMENT_LEFT, b - 78, z, -1, TIN); _zi.draw_multiline_string(text, p + Vector2(66, 12 + h1 + zt), x.tipp, HORIZONTAL_ALIGNMENT_LEFT, b - 78, zt, -1, Color("8a5f6e"))
	if x.k >= 0: var r := Rect2(p + Vector2(66, h - 15), Vector2(b - 90, 7)); kasten(r, Color(TIN, .14), 4); if x.k > .02: kasten(Rect2(r.position, Vector2(maxf(7, r.size.x * x.k), 7)), TUE, 4)
func _kopf(m: Vector2, wer: String, s := 1.0) -> void:
	var f: Color = {"Rita": Color("ff8a5c"), "Ole": Color("5f8fd0"), "Kiri": Color("7fc7e8"), "Bo": Color("8fcf7a"), "Mina": Color("e8a0d0"), "Frau Asch": Color("d85a6a"), "Bruno": Color("ffc53d"), "Nuri": Color("c9b8f5"), "Urklecks": Color("ffb02e")}.get(wer, KOR); kreis(m, 24 * s, f); kreis(m + Vector2(0, 3) * s, 15 * s, Color("ffd9b8")); for x: float in [-6.0, 6.0]: kreis(m + Vector2(x, 1) * s, 2.4 * s, TIN)
	zei("lachen", m + Vector2(0, 7.5) * s, 6.4 * s, TIN); if wer in ["Rita", "Ole"]: zei("helm", m + Vector2(0, -12) * s, 20 * s)
func _bogen(m: Vector2, r: float, a: float, b: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in 13: var k := lerpf(a, b, i / 12.0); o.append(m + Vector2(cos(k), sin(k)) * r)
	return o
func _wegweiser(a: Rect2, x: Dictionary) -> void:
	var rz: Variant = g.rennen.ziel(); if rz == null and not x.has("ort"): return
	var o: Vector3 = rz if rz != null else x.ort; var d := o.distance_to(g.sp.auge()); var c := g.sp.cam; var hinten := c.is_position_behind(o); var p := c.unproject_position(o); var r := a.grow(-60); var ob := 60.0 if size.x > size.y else maxf(104.0, _kart + 44); r.position.y += ob; r.size.y -= ob + 90; r = pult.innen(22) if g.hand() else r; var drin := not hinten and r.has_point(p)
	if drin and d < 4: return
	if not drin: var q := (p - size / 2) * (-1.0 if hinten else 1.0); q = q.normalized() * size.length(); p = (size / 2 + q).clamp(r.position, r.end)
	else: p.y += sin(g.t * 4) * 5
	kreis(p, 17, HELL); kreis(p, 14, KOR); if drin: _zi.draw_colored_polygon(PackedVector2Array([p + Vector2(-7, 13), p + Vector2(7, 13), p + Vector2(0, 25)]), KOR)
	tx(text, p + Vector2(-17, 5), str(int(d)), 14, HELL, HORIZONTAL_ALIGNMENT_CENTER, 34)
func _blase(p: Vector2, r: float, c: Color, an := false) -> void:
	if an: kreis(p, r + 5, HELL)
	kreis(p, r + 2, TIN); kreis(p, r, c); kreis(p + Vector2(-r * .33, -r * .38), r * .22, Color(1, 1, 1, .55))
## Alle Stoffe in einer Zeile. Sie erscheinen beim Wechseln und beim Saugen
func _vorrat(y: float, bw: float) -> void:
	var L := g.vorrat(); if L.is_empty(): return
	var mx := 14; if L.size() > mx: var i0 := clampi(L.find(g.mat) - mx / 2, 0, L.size() - mx); L = L.slice(i0, i0 + mx)      # nur die Nachbarn des gewählten Stoffs
	var n := L.size(); var s := minf(50.0, bw / n); var rr := minf(17.0, s * .42); var x0 := size.x / 2 - (n - 1) * s / 2
	kasten(Rect2(x0 - s / 2 - 6, y - 27, n * s + 12, 64), Color(TIN, .72), 24)
	for i in n:
		var m: int = L[i]; var p := Vector2(x0 + i * s, y - 4); _stoff(p, rr, m, m == g.mat); var fu := minf(1, g.lager.get(m, 0) / float(g.tank())); if g.besuch == "" and fu > .03: zei("voll%d" % ceili(fu * 16), p, (rr + 2) / .9, GELB if fu >= 1 else TUE)
		_kn["m%d" % m] = Rect2(p - Vector2(s / 2, 23), Vector2(s, 60)); if Spiel.werk: continue
		var q := str(g.lager.get(m, 0)); tx(text, p + Vector2(-23, 34), q, 12, HELL, HORIZONTAL_ALIGNMENT_CENTER, 46)
func _wahl() -> bool: return g.viele() and not g.sp.faehrt
## Am Rechner unten: die sieben Gruppen und der Stoff. Darüber die Formen der Gruppe, darüber Name und Größe
func _formen(a: Rect2, hoch: bool) -> void:
	if g.fo.fest: _feinpult(a, hoch); return
	if g.sp.faehrt: return
	var F := range(Former.WAFFEN.size()).filter(g.form_da) if g.viele() else []; var n := F.size(); var s := minf(64.0, (a.size.x - 20) / (n + 2.2)); var r := s * .34; var y := a.end.y - 46; var x0 := size.x / 2 - (n + 1.2) * s / 2 + s / 2
	kasten(Rect2(x0 - s / 2 - 8, y - r - 9, (n + 1.2) * s + 16, r * 2 + 34), Color(TIN, .72), 26)
	for j in n:
		var i: int = F[j]; var p := Vector2(x0 + j * s, y); var an := i == g.form; _kn["f%d" % i] = Rect2(p - Vector2(s / 2, r + 8), Vector2(s, r * 2 + 32)); if an and neu_form > 0: kreis(p, r + 5 + sin(g.t * 9) * 2, KOR)
		kreis(p, r, GELB if an else HELL); _fb(g.fo.funk_in(i), p, r); tx(text, p + Vector2(-s / 2, r + 16), Former.WAFFEN[i][1], 13 if s > 50 else 10, GELB if an else HELL, HORIZONTAL_ALIGNMENT_CENTER, s); _taste(p + Vector2(-r * .85, -r * .75), str(i + 1))
	var st := Vector2(x0 + (n + .2) * s, y); var fu := minf(1, g.lager.get(g.mat, 0) / float(g.tank())); _kn["st"] = Rect2(st - Vector2(s / 2, r + 8), Vector2(s, r * 2 + 32)); _stoff(st, r - 4, g.mat); if g.besuch == "" and not Spiel.werk and fu > .03: zei("voll%d" % ceili(fu * 16), st, (r - 1) / .9, GELB if fu >= 1 else TUE)
	var na: String = Welt.NAME[g.mat] if Spiel.werk else str(g.lager.get(g.mat, 0)); var zn := 13; while breit(text, na, zn) > s - 2 and zn > 9: zn -= 1
	tx(text, st + Vector2(-s / 2, r + 16), na, zn, HELL, HORIZONTAL_ALIGNMENT_CENTER, s); _taste(st + Vector2(-r * .85, -r * .75), "T")
	var oben := y - r - 9
	if stoff_t < 2.5 or g.saugen or not g.viele(): _vorrat(oben - 42, a.size.x - 40); return
	var f: String = g.fo.form(); var L: Array = g.fo.arten(); var mo := f == "moebel"; var nl := Moebel.ARTEN.size() if mo else L.size()
	# Die Formen der Gruppe. Das Mausrad geht sie durch
	var w := minf(48.0, (a.size.x - 80) / nl); var o := Vector2(size.x / 2 - (nl - 1) * w / 2, oben - 36); kasten(Rect2(o - Vector2(28, 25), Vector2(w * (nl - 1) + 56, 50)), Color(TIN, .6), 25)
	for i in nl:
		var p := o + Vector2(i * w, 0); var an: bool = i == g.moebel_i if mo else L[i] == f; _kn[("km%d" if mo else "u%d") % i] = Rect2(p - Vector2(w / 2, 26), Vector2(w, 52)); kreis(p, w * .42, GELB if an else HELL)
		if mo: zei("mo_" + Moebel.ARTEN[i][0], p, w * .42)
		else: _fb(L[i], p, w * .42)
	var t: String = Moebel.ARTEN[g.moebel_i][1] if mo else g.fo.name_(); var pf := g.fo.hauptmasz() != ""
	if f == "stempel": t = "Noch nichts kopiert" if g.vorlagen.is_empty() else "Kopie %d von %d" % [clampi(g.vorlage_i, 1, g.vorlagen.size()), g.vorlagen.size()]; pf = g.vorlagen.size() > 1
	if pf and f != "stempel": t += "   " + g.fo.vorgabe()
	var b := breit(text, t, 17) + (92 if pf else 44); var q := Rect2(size.x / 2 - b / 2, o.y - 68, b, 36); kasten(q, Color(TIN, .85), 18); tx(text, q.position + Vector2(0, 24), t, 17, HELL, HORIZONTAL_ALIGNMENT_CENTER, b)
	if pf:
		for e in [-1.0, 1.0]:
			var m := q.get_center() + Vector2(e * (b / 2 - 18), 0); _kn["mo-" if e < 0 else "mo+"] = Rect2(m - Vector2(22, 20), Vector2(44, 40))
			if f == "stempel": zei("links" if e < 0 else "rechts", m, 9, GELB)
			else: zei("plus" if e > 0 else "minus", m, 8, GELB)
	# Alles auf einen Blick mit Q, Feinbau mit C
	var kx := q.position.x - 26; _kn["alles"] = Rect2(Vector2(kx - 24, q.position.y - 4), Vector2(46, 44)); kreis(Vector2(kx, q.get_center().y), 19, TIN);
	for dx: float in [-5.0, 5.0]: for dy: float in [-5.0, 5.0]: kasten(Rect2(Vector2(kx + dx - 3.6, q.get_center().y + dy - 3.6), Vector2(7.2, 7.2)), HELL, 2)
	_taste(Vector2(kx - 14, q.position.y + 3), "Q")
	if not g.fo.art() in [Former.MALEN, Former.PINSEL]: var m := Vector2(q.end.x + 26, q.get_center().y); _kn["fein"] = Rect2(m - Vector2(22, 22), Vector2(46, 44)); kreis(m, 19, TIN); kreis(m, 17, GELB if g.fo.fein else HELL); zei("regler", m, 9, TIN); _taste(m + Vector2(14, -14), "C")
func _taste(p: Vector2, t: String) -> void: kreis(p, 8.5, HELL); kreis(p, 7.5, TIN); tx(text, p + Vector2(-8, 4), t, 11, HELL, HORIZONTAL_ALIGNMENT_CENTER, 16)
func _fb(f: String, p: Vector2, r: float) -> void: zei(f, p, r); if f == "faerben": kreis(p + Vector2(0, .12) * r, r * .28, Color(Welt.FARBE[g.mat]))
## Regler für das festgesetzte Stück: am Handy zum Tippen, am Rechner mit Tasten
func _feinpult(a: Rect2, hoch: bool) -> void:
	var fo := g.fo; var L := fo.regler(); var n := L.size(); var sp := 3 if hoch and size.x < 700 else n; var ze := ceili(n / float(sp)); var li := a.size.x - 16.0; var w := minf(134.0, li / sp); var h := 48.0; var y0 := a.end.y - 24.0 - ze * h
	var x0 := size.x / 2 - minf(n, sp) * w / 2; kasten(Rect2(x0 - 6, y0 - 6, minf(n, sp) * w + 12, ze * h + 12), Color(TIN, .82), 26); var tl := "Einstellen, dann links klicken. Rechts verwirft"; rand(text, Vector2(0, y0 - 16), tl, HORIZONTAL_ALIGNMENT_CENTER, size.x, 15, 6, TIN); tx(text, Vector2(0, y0 - 16), tl, 15, HELL, HORIZONTAL_ALIGNMENT_CENTER, size.x)
	var masse := L.filter(func(k: String) -> bool: return k in ["l", "r", "h", "w"])
	for i in n:
		var k: String = L[i]; var q := Rect2(x0 + (i % sp) * w + 3, y0 + (i / sp) * h + 3, w - 6, h - 6); kasten(q, Color(HELL, .13), 21); var c := q.get_center(); var t: String = Former.REGLER[k]
		for e: float in [-1.0, 1.0]: var m := c + Vector2(e * (q.size.x / 2 - 20), 0); kreis(m, 15, HELL); zei("plus" if e > 0 else "minus", m, 7, TIN); _kn[("fe-" if e < 0 else "fe+") + k] = Rect2(Vector2(c.x - (w / 2 if e < 0 else 0.0), c.y - h / 2), Vector2(w / 2, h))
		var hi: String = "Rad" if masse and k == masse[0] else "Umsch. Rad" if masse.size() > 1 and k == masse[1] else {"x": " ", "z": " ", "v": "Umsch.      ", "d": "R", "w": "X"}.get(k, ""); tx(text, Vector2(q.position.x, c.y + (1 if hi else 5)), t, 13, HELL, HORIZONTAL_ALIGNMENT_CENTER, q.size.x); if hi: tx(text, Vector2(q.position.x, c.y + 14), hi, 11, GELB, HORIZONTAL_ALIGNMENT_CENTER, q.size.x)
		if k in ["x", "z", "v"]:      # Pfeiltasten gemalt, die Schrift hat keine
			var m := c + Vector2(17 if k == "v" else 0, 10); for e: float in [-1.0, 1.0]: zei(("links" if e < 0 else "rechts") if k == "x" else "hoch" if e < 0 else "runter", m + (Vector2(e, 0) if k == "x" else Vector2(0, e)) * 5, 5, GELB)
## Welcher Knopf liegt unter dem Finger? Bei Überschneidungen der kleinere, bei gleich großen der nähere
func knopf_bei(p: Vector2) -> String:
	var L := _kn.keys().filter(func(n: String) -> bool: return (_kn[n] as Rect2).has_point(p)); if L.is_empty(): return ""
	var kl := INF; for n: String in L: kl = minf(kl, (_kn[n] as Rect2).get_area())
	var o := ""; var d := INF
	for n: String in L:
		var q: Rect2 = _kn[n]; var w := q.get_center().distance_to(p)
		if q.get_area() < kl * 2.6 and w < d: d = w; o = n
	return o

func _zbild(p: Vector2, z: String, r: float) -> void:
	match z:
		"sand": _blase(p, r, Color(Welt.FARBE[Welt.SAND]))
		"lehm": _blase(p, r, Color(Welt.FARBE[Welt.LEHM]))
		"stein": _blase(p, r, Color(Welt.FARBE[Welt.STEIN]))
		"pilz": kreis(p, r + 2, TIN); kreis(p, r, Color("3f3a5e")); kasten(Rect2(p + Vector2(-r * .13, 0), Vector2(r * .26, r * .6)), HELL, 4); _zi.draw_colored_polygon(_bogen(p + Vector2(0, r * .1), r * .55, PI, TAU), Color(Deko.ZFARBE.pilz))
		"saft": kreis(p, r + 2, TIN); kreis(p, r, Color("ffd6e2")); for q: Vector2 in [Vector2(-.25, .15), Vector2(.28, .1), Vector2(0, -.25)]: kreis(p + q * r, r * .32, Color(Deko.ZFARBE.saft))
		"honig": kreis(p, r + 2, TIN); kreis(p, r, Color("8a4f2a")); for q: Vector2 in [Vector2(0, -.38), Vector2(-.34, .16), Vector2(.34, .16)]: _zi.draw_colored_polygon(_sechs(p + q * r, r * .36), Color(Deko.ZFARBE.honig))
		"watte": kreis(p, r + 2, TIN); kreis(p, r, Color("8fb8e0")); for q: Vector2 in [Vector2(-.36, .1), Vector2(.36, .1), Vector2(0, -.18), Vector2(0, .2)]: kreis(p + q * r, r * .36, Color(Deko.ZFARBE.watte))
		"glut": kreis(p, r + 2, TIN); kreis(p, r, Color("4a2f3f")); _zi.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r * .65), p + Vector2(r * .35, r * .1), p + Vector2(r * .18, r * .55), p + Vector2(-r * .18, r * .55), p + Vector2(-r * .35, r * .1)]), Color(Deko.ZFARBE.glut))
func _sechs(p: Vector2, r: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in 6: o.append(p + Vector2(cos(i * PI / 3), sin(i * PI / 3)) * r)
	return o
var mseite := 0
func _eigene() -> Array: var L := g.lager.keys().filter(func(m: int) -> bool: return g.lager[m] > 0 and Welt.TEILE[m].size() > 0); L.sort(); return L
## Farbklecks eines Stoffs. Mischungen zeigen ihre Bestandteile als Kleckse ineinander
func _stoff(p: Vector2, r: float, m: int, an := false) -> void:
	_blase(p, r, Color(Welt.FARBE[m]), an); if not Welt.gemischt(m): return
	var T: Array = Welt.TEILE[m]; kreis(p, r, Color(Welt.FARBE[T[0]]))
	for i in range(1, T.size()): var a := i * 2.3 + .4; kreis(p + Vector2(cos(a), sin(a)) * r * .38, r * (.6 if T.size() == 2 else .52), Color(Welt.FARBE[T[i]]))
	kreis(p + Vector2(-r * .33, -r * .42), r * .2, Color(1, 1, 1, .6))
func _mischer(a: Rect2, hoch: bool) -> void:
	_zi.draw_rect(Rect2(Vector2.ZERO, size), Color(TIN, .45)); var b := minf(a.size.x - 20, 620); var h := minf(a.size.y - 16, 530.0 if hoch else 424.0); var r := Rect2(a.get_center() - Vector2(b, h) / 2, Vector2(b, h)); var o := r.position; kasten(Rect2(o + Vector2(0, 6), r.size), TIN, 34); kasten(r, HELL, 34)
	tx(fett, o + Vector2(0, 40), "Mischtopf" if g.misch_ort.distance_to(g.de.mischer.position) > 3 else "Betonmischer", 26, KOR, HORIZONTAL_ALIGNMENT_CENTER, b); var c := r.end - Vector2(b - (b - 30), h - 30); _kn["zu"] = Rect2(c - Vector2.ONE * 26, Vector2.ONE * 52); kreis(c, 17, TIN); zei("kreuz", c, 9, HELL)
	# Trommel in der Mitte
	var m := Vector2(o.x + b / 2, o.y + 112); var w := g.misch_t; var dr: float = g.t * (12 if w >= 0 else .8); var sh := Vector2(sin(g.t * 60), cos(g.t * 47)) * (3 if w >= 0 else 0); kreis(m + sh, 52, TIN); kreis(m + sh, 48, KOR)
	for i in 6: var q: float = dr + TAU * i / 6; kreis(m + sh + Vector2(cos(q), sin(q)) * 40, 5, HELL)
	kreis(m + sh, 30, TIN)
	if g.ergebnis > 0 and w < 0: var k := minf(1, g.ergebnis_t * 4); _stoff(m, 28 * k, g.ergebnis)
	for i in 2:
		var p := m + Vector2(-108 if i == 0 else 108, 0)
		if i < g.wahl.size(): var k := clampf(w * 2.5, 0, 1) if w >= 0 else 0.0; _zbild(p.lerp(m, k), g.wahl[i], 26 * (1 - k * .6)) if Spiel.ZGRUND.has(g.wahl[i]) else _stoff(p.lerp(m, k), 26 * (1 - k * .6), int(g.wahl[i].substr(1)))
		else: _zi.draw_arc(p, 26, 0, TAU, 30, Color(TIN, .25), 3, true); tx(fett, p + Vector2(-26, 9), "?", 24, Color(TIN, .3), HORIZONTAL_ALIGNMENT_CENTER, 52)
	var s := "Wähl zwei Zutaten"; var f := Color("8a5f6e")
	if w >= 0: s = "Rumpel, rumpel ..."
	elif g.ergebnis > 0: s = str(Welt.NAME[g.ergebnis]) + "! " + g.kann_text(g.ergebnis); f = TUE.darkened(.25)
	elif g.ergebnis == -2: s = "Bäh. Matsch. Das passt nicht zusammen."; f = KOR.darkened(.15)
	elif g.ergebnis == -3: s = "Das steckt schon drin. Probier etwas anderes."; f = KOR.darkened(.15)
	elif g.ergebnis == -4: s = "Mehr als drei Stoffe halten nicht zusammen."; f = KOR.darkened(.15)
	var z := 18; while breit(text, s, z) > b - 30 and z > 11: z -= 1
	tx(text, o + Vector2(0, 190), s, z, f, HORIZONTAL_ALIGNMENT_CENTER, b)
	var n := 4 if hoch else 8; var sp := (b - 20) / n
	for i in 8:
		var e: Array = Spiel.ZUTAT[i]; var p := Vector2(o.x + 10 + sp * (i % n + .5), o.y + 236 + (i / n) * 84); var k := g.menge_von(e[0]); var an: bool = e[0] in g.wahl; _kn["z" + e[0]] = Rect2(p - Vector2(sp / 2, 32), Vector2(sp, 80)); if an: kreis(p, 32, GELB)
		_zbild(p, e[0], 24); if k < 1: kreis(p, 26, Color(HELL, .65))
		tx(text, p + Vector2(-sp / 2, 43), e[1], 13 if sp > 78 else 11, TIN if k else Color(TIN, .45), HORIZONTAL_ALIGNMENT_CENTER, sp); kreis(p + Vector2(20, -18), 11, TIN if k else Color("b9b0bd")); tx(text, p + Vector2(9, -14), str(mini(k, 99)), 12, HELL, HORIZONTAL_ALIGNMENT_CENTER, 22)
	# Fertige Stoffe: lassen sich miteinander und mit jeder Zutat verkneten
	var y := r.end.y - 38; var L := _eigene(); var pro := maxi(3, int((b - 84) / 50)); var seiten := maxi(1, ceili(L.size() / float(pro))); mseite = clampi(mseite, 0, seiten - 1)
	kasten(Rect2(o.x + 12, y - 34, b - 24, 64), Color(TIN, .07), 22); tx(text, Vector2(o.x, y - 42), "%d von 231 Stoffen entdeckt" % g.gefunden(), 13, Color("8a5f6e"), HORIZONTAL_ALIGNMENT_CENTER, b)
	if L.is_empty(): tx(text, Vector2(o.x, y + 3), "Hier landen fertige Stoffe. Auch die kannst du mischen!", 13 if b > 420 else 12, Color("8a5f6e"), HORIZONTAL_ALIGNMENT_CENTER, b)
	for i in mini(pro, L.size() - mseite * pro):
		var st: int = L[mseite * pro + i]; var p := Vector2(o.x + b / 2 + (i - (mini(pro, L.size() - mseite * pro) - 1) * .5) * 50, y - 6); var an: bool = ("m%d" % st) in g.wahl; _kn["zm%d" % st] = Rect2(p - Vector2(25, 28), Vector2(50, 62)); if an: kreis(p, 24, GELB)
		_stoff(p, 16, st); if g.menge_von("m%d" % st) < 1: kreis(p, 18, Color(HELL, .6))
		tx(text, p + Vector2(-25, 31), str(g.lager.get(st, 0)), 11, TIN, HORIZONTAL_ALIGNMENT_CENTER, 50)
	if seiten > 1: for e in [-1.0, 1.0]: var q := Vector2(o.x + b / 2 + e * (b / 2 - 28), y - 4); _kn["ms-" if e < 0 else "ms+"] = Rect2(q - Vector2(22, 30), Vector2(44, 60)); _zi.draw_colored_polygon(PackedVector2Array([q + Vector2(e * 7, 0), q + Vector2(-e * 5, -9), q + Vector2(-e * 5, 9)]), KOR)
	if _sag_t > 0 and w < 0 and g.ergebnis == 0: tx(text, o + Vector2(0, 66), _sag, 14, KOR, HORIZONTAL_ALIGNMENT_CENTER, b)
func _buch(a: Rect2, hoch: bool) -> void:
	_zi.draw_rect(Rect2(Vector2.ZERO, size), Color(TIN, .5)); var b := minf(a.size.x - 20, 640); var h := minf(a.size.y - 16, 640.0 if hoch else 396.0); var r := Rect2(a.get_center() - Vector2(b, h) / 2, Vector2(b, h)); var o := r.position; kasten(Rect2(o + Vector2(0, 6), r.size), TIN, 32); kasten(r, HELL, 32)
	var c := Vector2(r.end.x - 32, o.y + 34); _kn["zu"] = Rect2(c - Vector2.ONE * 28, Vector2.ONE * 56); kreis(c, 17, TIN); zei("kreuz", c, 9, HELL)
	var tb := minf(138, (b - 76) / 3 - 6); for i in 3: var q := Rect2(o.x + 14 + i * (tb + 6), o.y + 14, tb, 40); _kn["tab%d" % i] = q; kasten(q, TIN if buch_tab == i else Color(TIN, .09), 20); tx(text, q.position + Vector2(0, 26), ["Karte", "Erfolge", "Optionen"][i], 16 if tb > 110 else 14, HELL if buch_tab == i else TIN, HORIZONTAL_ALIGNMENT_CENTER, tb)
	if buch_tab == 0: _karte(r)
	elif buch_tab == 1: _erfolge(r, hoch)
	else: _optionen(r, hoch)
var vorhang := 0.0
var vorhang_t := "Gute Reise!"
var treffer := 0.0                # gerade von einer Kante erwischt
var _fu := 0
var _fu_s := ""
var _fu_t := 0.0
func fund(m: int, s: String) -> void: _fu = m; _fu_s = s; _fu_t = 5.5
## Gefundener Stoff: Name und was er kann
func _fund(a: Rect2) -> void:
	if _fu_t <= 0: return
	var k := minf(1, (5.5 - _fu_t) * 4) * minf(1, _fu_t * 3); var s2: String = g.kann_text(_fu); var na: String = Welt.NAME[_fu]; var b := minf(a.size.x - 20, maxf(maxf(breit(fett, na, 22), breit(text, s2, 14)), breit(text, _fu_s, 13)) + 100); var p := Vector2(size.x / 2 - b / 2, size.y * .17 - (1 - k) * 50)
	kasten(Rect2(p + Vector2(0, 4), Vector2(b, 78)), Color(TIN, k), 34); kasten(Rect2(p, Vector2(b, 78)), Color(HELL, k), 34); if k > .9: _stoff(p + Vector2(42, 39), 23 + sin(g.t * 6) * 1.5, _fu)
	tx(text, p + Vector2(80, 23), _fu_s, 13, Color(Color("8a5f6e"), k)); tx(fett, p + Vector2(80, 46), na, 22, Color(TIN, k)); tx(text, p + Vector2(80, 65), s2, 14, Color(TUE.darkened(.25), k))
func _inselname(a: Rect2, hoch: bool) -> void:
	var t := g.wild.titel_t; if t <= 0: return
	var k := minf(1, (5 - t) * 2) * minf(1, t); var y := maxf(size.y * .30, _kart + 118); var z := 46; while breit(fett, g.wild.titel, z) > a.size.x - 40: z -= 2
	rand(fett, Vector2(0, y), g.wild.titel, HORIZONTAL_ALIGNMENT_CENTER, size.x, z, 14, Color(TIN, k)); tx(fett, Vector2(0, y), g.wild.titel, z, Color(GELB, k), HORIZONTAL_ALIGNMENT_CENTER, size.x)
	rand(text, Vector2(0, y + 28), g.wild.titel2, HORIZONTAL_ALIGNMENT_CENTER, size.x, 18, 8, Color(TIN, k)); tx(text, Vector2(0, y + 28), g.wild.titel2, 18, Color(HELL, k), HORIZONTAL_ALIGNMENT_CENTER, size.x)
## Seekarte: entdeckte Inseln mit Namen, geahnte als Fragezeichen. Zu Inseln mit Fahne kann man reisen
func _karte(r: Rect2) -> void:
	var f := Rect2(r.position + Vector2(14, 64), r.size - Vector2(28, 100)); kasten(f, Color("8fd3d6"), 22); var p := g.sp.position; var ich := Vector2(p.x, p.z) / 128.0; var s := clampf(f.size.y / 3.4, 66, 104); var c := f.get_center(); var innen := f.grow(-16)
	for z in range(-6, 7): for x in range(-6, 7):
		var q := Vector2i(roundi(ich.x), roundi(ich.y)) + Vector2i(x, z); var I := g.w.arch.insel(q) if g.wild.besucht.has(q) or g.wild.fern.has(q) or q == Vector2i.ZERO else null; if I == null or (I.r <= 0 and q != Vector2i.ZERO): continue
		var m := (I.m / 128.0 if q != Vector2i.ZERO else Vector2.ZERO); var o := c + (m - ich) * s; var rr := (I.r if q != Vector2i.ZERO else 36.0) / 128.0 * s; if not innen.has_point(o): continue
		var da: bool = q == Vector2i.ZERO or g.wild.besucht.has(q)
		if not da: kreis(o, rr * .8, Color(1, 1, 1, .35)); tx(fett, o + Vector2(-20, 7), "?", 20, Color(TIN, .35), HORIZONTAL_ALIGNMENT_CENTER, 40); continue
		kreis(o, rr + 3, Color("f3d69c")); kreis(o, rr, Color(Welt.FARBE[Archipel.ARTEN[I.art][1] if q != Vector2i.ZERO else Welt.GRAS])); kreis(o + Vector2(-rr * .3, -rr * .3), rr * .3, Color(1, 1, 1, .25))
		if q == Vector2i.ZERO: _stern(o, minf(rr * .6, 12), GELB)
		elif g.wild.haeuser.has(q): _zi.draw_arc(o + Vector2(0, 3), 6, PI, TAU, 10, TIN, 3, true)
		if g.fahne(q) != null and q != Vector2i.ZERO: _zi.draw_line(o + Vector2(rr * .5, 0), o + Vector2(rr * .5, -20), TIN, 2.5, true); kasten(Rect2(o + Vector2(rr * .5, -21), Vector2(15, 10)), KOR, 3)
		if (q == Vector2i.ZERO or g.fahne(q) != null) and Vector2(p.x, p.z).distance_to(I.m) > 60: _kn["k%d,%d" % [q.x, q.y]] = Rect2(o - Vector2.ONE * maxf(rr, 24), Vector2.ONE * maxf(rr, 24) * 2)
		rand(text, o + Vector2(-60, rr + 15), I.name_, HORIZONTAL_ALIGNMENT_CENTER, 120, 12, 4, Color(HELL, .9)); tx(text, o + Vector2(-60, rr + 15), I.name_, 12, TIN, HORIZONTAL_ALIGNMENT_CENTER, 120)
	var d := Vector2(-sin(g.sp.dreh), -cos(g.sp.dreh)); var e := Vector2(-d.y, d.x); _zi.draw_colored_polygon(PackedVector2Array([c + d * 14, c - d * 8 + e * 9, c - d * 4, c - d * 8 - e * 9]), TIN); _zi.draw_colored_polygon(PackedVector2Array([c + d * 10, c - d * 5.5 + e * 5.5, c - d * 2.5, c - d * 5.5 - e * 5.5]), KOR)
	var n := g.wild.besucht.size(); var t := ("%d ferne %s entdeckt. Antippen reist nach Hause oder zu einer Insel mit Fahne" if r.size.x > 480 else "%d %s entdeckt. Reise per Tipp: Heimat, Fahnen") % [n, "Insel" if n == 1 else "Inseln"] if n else "Fahr aufs Meer hinaus. Dort sind endlos viele Inseln!"; var z := 14; while breit(text, t, z) > r.size.x - 24 and z > 9: z -= 1
	tx(text, Vector2(r.position.x, r.end.y - 14), t, z, Color("8a5f6e"), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
func _erfolge(r: Rect2, hoch: bool) -> void:
	var sp := 1 if hoch else 2; var ze := ceili(Auftraege.ERFOLGE.size() / float(sp)); var zh := minf(50.0, (r.size.y - 82) / ze); var sb := (r.size.x - 32) / sp
	for i in Auftraege.ERFOLGE.size():
		var e: Array = Auftraege.ERFOLGE[i]; var w: float = g.au.stand.get(e[0], 0); var da: bool = w >= e[3]; var p := r.position + Vector2(16 + (i / ze) * sb, 66 + (i % ze) * zh); _stern(p + Vector2(18, zh / 2), minf(12, zh * .42), GELB if da else Color(TIN, .18))
		var z2 := "geschafft" if da else "%d / %d" % [int(w), e[3]]; var f2 := TUE.darkened(.2) if da else Color("8a5f6e")
		if zh < 34:      # wenig Platz: Name und Erklärung in einer Zeile
			var y := zh * .5 + 5; tx(text, p + Vector2(36, y), e[1], 13, TIN); tx(text, p + Vector2(0, y), z2, 11, f2, HORIZONTAL_ALIGNMENT_RIGHT, sb - 14); var pl := sb - 14 - 140 - breit(text, z2, 11) - 6; var q := 11; while breit(text, e[2], q) > pl and q > 8: q -= 1
			tx(text, p + Vector2(140, y), e[2], q, Color("8a5f6e")); continue
		tx(text, p + Vector2(40, zh * .42), e[1], 16, TIN); tx(text, p + Vector2(40, zh * .42 + 15), e[2], 12, Color("8a5f6e")); tx(text, p + Vector2(0, zh * .42), z2, 12, f2, HORIZONTAL_ALIGNMENT_RIGHT, sb - 14)
func _optionen(r: Rect2, hoch: bool) -> void:
	var e := g.einst; var K := [["heim", "Zurück zu meiner Insel", GELB] if g.besuch != "" else ["teile", "Insel als Link teilen", GELB], ["e_grafik", "Grafik: " + ["Auto", "Schön", "Schnell"][e.grafik]], ["e_blick", "Umschauen: " + ["Langsam", "Normal", "Schnell"][e.blick]], ["e_musik", "Musik: " + ("An" if e.musik else "Aus")], ["e_friedlich", "Kanten: " + ("Aus, nur bauen" if e.friedlich else "An")]]
	if Spiel.werk: K[0] = ["werkzu", "Werkstatt verlassen", GELB]; K[4] = ["kanten", "Drei Kanten rufen"]
	if g.hand(): K.append_array([["e_lern", "Steuerung ansehen"], ["ton", "Ton: " + ("An" if Sfx.on else "Aus")], ["e_stellen", "Erst einstellen: " + ("An" if e.get("stellen", true) else "Aus")], ["e_selbst", "Selbst hüpfen: " + ("An" if e.get("selbst", true) else "Aus")], ["e_vibra", "Vibration: " + ("An" if e.vibra else "Aus")], ["e_gross", "Knöpfe: " + ("Groß" if e.gross else "Normal")], ["e_links", "Bauen mit: " + ("Links" if e.links else "Rechts")]])
	var n := (1 if hoch else 2) if not g.hand() else 2 if hoch else 3; var b := (r.size.x - 32 - (n - 1) * 10) / n; var i := 0; var za := 56 if not g.hand() else 52
	for k: Array in K:
		var q := Rect2(r.position.x + 16, r.position.y + 72, r.size.x - 32, 54) if i == 0 else Rect2(r.position.x + 16 + ((i - 1) % n) * (b + 10), r.position.y + (140 if not g.hand() else 134) + ((i - 1) / n) * za, b, 46)
		var zz := 18 if i == 0 else 16
		while breit(text, k[1], zz) > q.size.x - 12 and zz > 10: zz -= 1
		_kn[k[0]] = q; kasten(q, k[2] if k.size() > 2 else Color(TIN, .09), 23); tx(text, q.position + Vector2(0, q.size.y / 2 + 6), k[1], zz, TIN, HORIZONTAL_ALIGNMENT_CENTER, q.size.x); i += 1
	if g.hand(): return
	var L := ["1 bis 7: was du baust,  Mausrad: welche Form,  Q: alles auf einen Blick,  T: Stoff", "C: Feinbau,  R: drehen,  Z: zurück.  Umschalt und Rad: Größe, beim Drücken die Höhe", "Kopien und Möbel wechseln mit X.  E mischt, F steigt ein"]
	for j in L.size():
		var z := 14; while breit(text, L[j], z) > r.size.x - 40 and z > 9: z -= 1
		tx(text, Vector2(r.position.x, r.end.y - 62 + j * 20), L[j], z, Color("8a5f6e"), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
func _titel(a: Rect2, hoch: bool) -> void:
	var z := int(minf(a.size.x * (.21 if hoch else .115), a.size.y * .3)); var s := "DOLLOPELAGO"; var y := a.position.y + a.size.y * (.27 if hoch else .36); var x := 0.0
	for i in 11:      # im Hochformat zwei Zeilen: DOLLO und PELAGO
		if i == 0 or hoch and i == 5: x = size.x / 2 - breit(fett, (s.left(5) if i == 0 else s.substr(5)) if hoch else s, z) / 2; y += z * .88 if i else -z * .88 if hoch else 0.0
		var c := s[i]; var f := [KOR, GELB, TUE, Color("f0688f"), Color("8f7fe0")][i % 5] as Color; var p := Vector2(x, y + sin(g.t * 1.6 + i * .9) * z * .045); rand(fett, p + Vector2(0, z * .05), c, HORIZONTAL_ALIGNMENT_LEFT, -1, z, int(z * .22), TIN); rand(fett, p, c, HORIZONTAL_ALIGNMENT_LEFT, -1, z, int(z * .16), HELL); tx(fett, p, c, z, f); x += breit(fett, c, z)
	var u := "Eine Welt ohne Ecken. Form sie dir." if g.link_fehler == "" and g.besuch == "" else g.link_fehler if g.link_fehler != "" else "Du besuchst die Insel von %s" % g.besuch; var bu := breit(text, u, 20) + 36; kasten(Rect2(size.x / 2 - bu / 2, y + z * .28, bu, 40), Color(TIN, .85), 20); tx(text, Vector2(size.x / 2 - bu / 2 + 18, y + z * .28 + 27), u, 20, HELL)
	var r := Rect2(size.x / 2 - 130, a.end.y - (130 if not hoch else 210), 260, 64); _kn["start"] = r.grow(20); kasten(Rect2(r.position + Vector2(0, 5), r.size), TIN, 32); kasten(r, GELB, 32); tx(fett, r.position + Vector2(0, 42), "Weiter" if alt else "Besuchen" if g.besuch != "" else "Los!", 28, TIN, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	if g.besuch == "":      # alles ausprobieren, ohne den Spielstand anzufassen
		var wb := 260.0; var q := Rect2(size.x / 2 - wb / 2, r.position.y - 56, wb, 40); _kn["werk"] = q.grow(5); kasten(Rect2(q.position + Vector2(0, 4), q.size), TIN, 20); kasten(q, Color("9fe0c8"), 20); tx(text, q.position + Vector2(0, 26), "Werkstatt: alles testen", 17, TIN, HORIZONTAL_ALIGNMENT_CENTER, wb)
	if alt: var q := Rect2(size.x / 2 - 90, r.end.y + 14, 180, 36); _kn["neu"] = q.grow(4); kasten(q, Color(HELL, .92), 18); tx(text, q.position + Vector2(0, 24), "Neue Insel", 16, TIN, HORIZONTAL_ALIGNMENT_CENTER, 180)
	elif g.hand() and hoch: var h := "Quer halten: mehr Sicht, mehr Platz"; var bh := breit(text, h, 16) + 30; kasten(Rect2(size.x / 2 - bh / 2, r.end.y + 16, bh, 32), Color(HELL, .92), 16); tx(text, Vector2(size.x / 2 - bh / 2 + 15, r.end.y + 38), h, 16, TIN)
	elif not g.hand(): var h := "WASD laufen, Leertaste springen, links bauen, rechts saugen, 1 bis 7 und Mausrad: aussuchen"; var bh := breit(text, h, 15) + 28; kasten(Rect2(size.x / 2 - bh / 2, r.end.y + 16, bh, 30), Color(HELL, .92), 15); tx(text, Vector2(size.x / 2 - bh / 2 + 14, r.end.y + 36), h, 15, TIN)
func tippe(p: Vector2) -> bool:
	var n := knopf_bei(p)
	if n == "": return false
	if pult.tippe(n): return true
	match n:
		"ton": Sfx.toggle()
		"start": Sfx.play("klick"); g.los()
		"neu": g.neu()
		"zu":
			if g.stand == "buch": g.buch_zu()
			else: g.mische_zu()
		"buch": g.buch_auf()
		"steig": g.steig()
		"zurueck": g.zurueck()
		"mo-": g.moebel_wechsel(-1)
		"mo+": g.moebel_wechsel(1)
		"fein": g.fein()
		"alles": g.wahl_auf()
		"st": g.mat_wahl(1)
		"werk": Sfx.play("klick"); g.werkstatt(true)
		"werkzu": Sfx.play("klick"); g.werkstatt(false)
		"kanten": g.kanten_rufen()
		"tab0", "tab1", "tab2": buch_tab = int(n[3]); Sfx.play("klick")
		"teile": Sfx.play("klick"); g.teile()
		"heim": g.heim()
		"e_grafik", "e_blick", "e_musik", "e_friedlich", "e_links", "e_gross", "e_vibra", "e_stellen", "e_selbst": g.stelle_ein(n.substr(2))
		"misch": g.mische_auf()
		_:
			if n.begins_with("fe"): g.fo.stell(n.substr(3), 1 if n[2] == "+" else -1)
			elif n[0] == "u": g.hol(g.fo.arten()[int(n.substr(1))]); Sfx.play("klick")
			elif n.begins_with("ms"): mseite += 1 if n == "ms+" else -1; Sfx.play("klick")
			elif n[0] == "z": g.zutat(n.substr(1))
			elif n[0] == "k": var q := n.substr(1).split(","); g.reise_zu(Vector2i(int(q[0]), int(q[1])))
			elif n[0] == "f" and n.length() == 2:
				g.form_wahl(int(n[1]))
			elif n[0] == "m": g.mat = int(n.substr(1)); Sfx.play("klick", -6)
	return true
