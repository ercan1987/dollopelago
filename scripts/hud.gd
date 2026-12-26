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
var fein_t := 0.0
var _pok := ""
var _pok_t := 0.0
var _bild := 0
var buch_tab := 0
var _kart := 70.0                  # Unterkante der Auftragskarte
var _kn := {}
const HELL := Color("fff6ec")
const TIN := Color("2b2640")
const KOR := Color("ff7a5c")
const GELB := Color("ffc53d")
const TUE := Color("2fa9a0")
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; _mach_scheibe()
func sage(s: String) -> void: _sag = s; _sag_t = 3.4
func plus(a: String) -> void: _plus.append([a, 0.0]); sage({"pilz": "Leuchtpilz!", "saft": "Blubberbeere!", "glut": "Glutstein! Heiß!", "honig": "Honig!", "watte": "Wolkenwatte! Määh!"}[a] + " Ab damit in den Mischer")
func _process(dt: float) -> void:
	_sag_t -= dt; neu_t += dt; blitz = maxf(0, blitz - dt * 1.4); neu_form -= dt; funk_t += dt; fein_t += dt; _pok_t -= dt; _fu_t -= dt; vorhang = maxf(0, vorhang - dt * 1.6); treffer = maxf(0, treffer - dt * 1.8); if vorhang <= 0: vorhang_t = "Gute Reise!"
	_bild += 1
	if _bild % 2 == 0 or g._lupe > .024: queue_redraw()      # 30 Bilder je Sekunde reichen der Anzeige
func gr() -> float: return 1.22 if g.einst.gross else 1.0
func mehr() -> float: return (gr() - 1.0) * 190.0
func pokal(n: String) -> void: _pok = n; _pok_t = 4.0
func flaeche() -> Rect2: var i := g.info; return Rect2(Vector2(i.get("l", 0.0), i.get("t", 0.0)) * safe_k, size - Vector2(float(i.get("l", 0.0)) + float(i.get("r", 0.0)), float(i.get("t", 0.0)) + float(i.get("b", 0.0)) * .7) * safe_k)
## Kreise und runde Kästen kommen aus einer einzigen Scheiben-Textur, Texte werden gesammelt und nach Schrift sortiert.
## So braucht die ganze Anzeige nur eine Handvoll Zeichenaufrufe statt 150
var _scheibe: ImageTexture
var _tl := {}
func _mach_scheibe() -> void:
	var m := Image.create_empty(256, 256, false, Image.FORMAT_RGBA8); m.fill(Color(1, 1, 1, 0))
	for y in 256:
		var h := 126.0 * 126.0 - (y - 127.5) * (y - 127.5); if h < 0: continue
		var w := sqrt(h); m.fill_rect(Rect2i(ceili(127.5 - w) + 2, y, maxi(0, int(w * 2) - 4), 1), Color.WHITE)
		for x in range(maxi(0, int(127.5 - w) - 14), 128):
			var a := clampf(126.5 - Vector2(x - 127.5, y - 127.5).length(), 0, 1)
			if a > 0 and a < 1 or x < ceili(127.5 - w) + 3: m.set_pixel(x, y, Color(1, 1, 1, a)); m.set_pixel(255 - x, y, Color(1, 1, 1, a))
	m.generate_mipmaps(); _scheibe = ImageTexture.create_from_image(m); texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
func kasten(r: Rect2, c: Color, rad := 18) -> void:
	var e := minf(rad, minf(r.size.x, r.size.y) / 2); if e <= 0: return
	var X := [r.position.x, r.position.x + e, r.end.x - e, r.end.x]; var Y := [r.position.y, r.position.y + e, r.end.y - e, r.end.y]
	for ij in 9:
		var i := ij % 3; var j := ij / 3; var q := Rect2(X[i], Y[j], X[i + 1] - X[i], Y[j + 1] - Y[j])
		if q.size.x > 0 and q.size.y > 0: draw_texture_rect_region(_scheibe, q, Rect2(2 if i == 0 else 128 if i == 2 else 120, 2 if j == 0 else 128 if j == 2 else 120, 126 if i != 1 else 8, 126 if j != 1 else 8), c)
func kreis(p: Vector2, r: float, c: Color) -> void: r *= 128.0 / 126.0; draw_texture_rect(_scheibe, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, c)
func tx(f: Font, p: Vector2, s: String, z: int, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT, b := -1.0) -> void:
	var k := [f, z, 0]
	if not _tl.has(k): _tl[k] = []
	_tl[k].append([p, s, al, b, c])
func rand(f: Font, p: Vector2, s: String, al: int, b: float, z: int, d: int, c: Color) -> void:
	var k := [f, z, d]
	if not _tl.has(k): _tl[k] = []
	_tl[k].append([p, s, al, b, c])
func _texte_raus() -> void:
	for k: Array in _tl: if k[2]: for e: Array in _tl[k]: draw_string_outline(k[0], e[0], e[1], e[2], e[3], k[1], k[2], e[4])      # Ränder zuerst
	for k: Array in _tl: if not k[2]: for e: Array in _tl[k]: draw_string(k[0], e[0], e[1], e[2], e[3], k[1], e[4])
	_tl.clear()
func breit(f: Font, s: String, z: int) -> float: return f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
func _draw() -> void:
	_kn.clear(); var a := flaeche(); var hoch := size.x < size.y
	if g.stand != "spiel":
		match g.stand:
			"titel": _titel(a, hoch)
			"misch": _mischer(a, hoch)
			"buch": _buch(a, hoch)
		_texte_raus(); return
	var x := g.texte(); _blasen(); _wegweiser(a, x); _rotpfeil(a); _auftrag(a, x, hoch); _klecks(a, hoch); _kreuz(); _formen(a, hoch); if (not g.sp.faehrt or not hoch) and g.fo.fest.is_empty(): _vorrat(a, hoch)
	if g.hand(): _finger(a, hoch)
	var m := Vector2(a.end.x - 28, a.position.y + 28); _kn["ton"] = Rect2(m - Vector2.ONE * 24, Vector2.ONE * 48); kreis(m, 19, Color(TIN, .75)); _ton(m); var bu := m + Vector2(0, 48); _kn["buch"] = Rect2(bu - Vector2.ONE * 24, Vector2.ONE * 48); kreis(bu, 19, Color(TIN, .75)); _stern(bu, 11, GELB)
	var L := []; if g._nah: L.append(["misch", "Mischen" if g.hand() else "E: Mischen", GELB])
	if g.sp.faehrt: L.append(["steig", "Aussteigen" if g.hand() else "F: Aussteigen", HELL])
	elif g._nah_f: L.append(["steig", "Einsteigen" if g.hand() else "F: Einsteigen", Color("9fe0c8")])
	if g.sp.faehrt:      # beim Fahren am Rand, damit die Sicht frei bleibt
		var y := a.position.y + 108
		for e: Array in L: var b := breit(fett, e[1], 15) + 30; _knopf(e[0], Rect2(a.end.x - b - 8, y, b, 38), e[1], e[2], 15); y += 48
	else:
		var bs := 0.0
		for e: Array in L: bs += breit(fett, e[1], 18) + 44
		var bx := size.x / 2 - bs / 2
		for e: Array in L: var b := breit(fett, e[1], 18) + 36; _knopf(e[0], Rect2(bx, a.end.y - (158 if not hoch or not g.hand() else 344 + mehr()) - (18 if _wahl() else 0) - (50 if not g.hand() and _wahl() and g.fo.arten().size() > 1 else 0), b, 46), e[1], e[2], 18); bx += b + 8
	if g.sp.faehrt: var t := "%d km/h" % int(absf(g.sp.faehrt.tempo) * 3.6); rand(fett, Vector2(size.x / 2 - 100, a.end.y - (118 if not hoch or not g.hand() else 250 + mehr())), t, HORIZONTAL_ALIGNMENT_CENTER, 200, 24, 8, TIN); tx(fett, Vector2(size.x / 2 - 100, a.end.y - (118 if not hoch or not g.hand() else 250 + mehr())), t, 24, GELB, HORIZONTAL_ALIGNMENT_CENTER, 200)
	if g.rennen.an:
		var y := a.position.y + (_kart + 40 if hoch else 40.0); var cx := size.x / 2 if hoch else (a.position.x + 10 + minf(a.size.x - 76, 470) + a.end.x - 56) / 2; var u := g.rennen.uhr(g.rennen.zeit); var t2 := "Tor %d von %d" % [g.rennen.i + 1, g.rennen.tore().size()] + ("   Bestzeit " + g.rennen.uhr(g.rennen.best.zeit) if g.rennen.hier() else "")
		for e: Array in [[fett, u, 30, 9, GELB, 0.0], [text, t2, 14, 6, HELL, 20.0]]: rand(e[0], Vector2(cx - 150, y + e[5]), e[1], HORIZONTAL_ALIGNMENT_CENTER, 300, e[2], e[3], TIN); tx(e[0], Vector2(cx - 150, y + e[5]), e[1], e[2], e[4], HORIZONTAL_ALIGNMENT_CENTER, 300)
	_texte_raus()
	if _pok_t > 0 and (g.wild.titel_t > 0 or _fu_t > 0): _pok_t = 4.0      # erst der Inselname, dann der Erfolg
	elif _pok_t > 0: var k := minf(1, (4 - _pok_t) * 4) * minf(1, _pok_t * 3); var b := breit(fett, _pok, 22) + 90; var p := Vector2(size.x / 2 - b / 2, size.y * .22 - (1 - k) * 60); kasten(Rect2(p + Vector2(0, 4), Vector2(b, 56)), Color(TIN, k), 28); kasten(Rect2(p, Vector2(b, 56)), Color(GELB, k), 28); _stern(p + Vector2(32, 28), 15, Color(HELL, k)); tx(text, p + Vector2(58, 21), "Erfolg", 13, Color(TIN, k * .7)); tx(fett, p + Vector2(58, 43), _pok, 22, Color(TIN, k))
	_texte_raus(); _fund(a); _inselname(a, hoch); _texte_raus(); _meldung(a, hoch); _texte_raus()
	if vorhang > 0: draw_rect(Rect2(Vector2.ZERO, size), Color(HELL, minf(1, vorhang))); tx(fett, Vector2(0, size.y / 2), vorhang_t, 34, Color(KOR, minf(1, vorhang)), HORIZONTAL_ALIGNMENT_CENTER, size.x); _texte_raus()
	if treffer > 0: for i in 5: draw_rect(Rect2(Vector2.ONE * (i * 9 + 4), size - Vector2.ONE * (i * 18 + 8)), Color(KOR, treffer * (.75 - i * .14)), false, 9)      # eckiger Rahmen
	if blitz > 0: draw_rect(Rect2(Vector2.ZERO, size), Color(1, .95, .85, blitz))
func _meldung(a: Rect2, hoch: bool) -> void:
	if _sag_t <= 0: return
	var li := 58.0 if hoch and g.viele() and not g.sp.faehrt else 0.0; var mx := size.x / 2 + li / 2; var z := 20; while breit(text, _sag, z) > a.size.x - 50 - li and z > 12: z -= 1
	var b := breit(text, _sag, z) + 34; var al := minf(1, _sag_t * 3); var y := size.y * (.36 if hoch else .34); if size.y <= 480 and g.hand() and funk_t < 6.0 and g.stand == "spiel" and not g.sp.faehrt: y = a.end.y - 160; kasten(Rect2(mx - b / 2, y, b, 40), Color(TIN, .85 * al), 20); tx(text, Vector2(mx - b / 2 + 17, y + 27), _sag, z, Color(HELL, al))
func _ton(m: Vector2) -> void:
	draw_colored_polygon(PackedVector2Array([m + Vector2(-9, -4), m + Vector2(-5, -4), m + Vector2(1, -9), m + Vector2(1, 9), m + Vector2(-5, 4), m + Vector2(-9, 4)]), HELL)
	if Sfx.on: draw_arc(m + Vector2(2, 0), 6, -.9, .9, 8, HELL, 2.4, true)
	else: draw_line(m + Vector2(4, -4), m + Vector2(11, 4), KOR, 3, true); draw_line(m + Vector2(11, -4), m + Vector2(4, 4), KOR, 3, true)
func _knopf(n: String, r: Rect2, t: String, c: Color, z: int) -> void: _kn[n] = r.grow(6); kasten(Rect2(r.position + Vector2(0, 4), r.size), TIN, 23); kasten(r, c, 23); tx(fett, r.position + Vector2(0, r.size.y / 2 + z * .37), t, z, TIN, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
func _stern(p: Vector2, r: float, c: Color) -> void:
	var o := PackedVector2Array()
	for i in 10: var w := -PI / 2 + i * PI / 5; o.append(p + Vector2(cos(w), sin(w)) * (r if i % 2 == 0 else r * .5))
	draw_colored_polygon(o, c); o.append(o[0]); draw_polyline(o, c, 2.5, true)
## Sprechblasen über den Bewohnern
func _blasen() -> void:
	var a := flaeche(); var hoch := size.x < size.y; var spalte := g.viele() and size.y > 480 and not (g.sp.faehrt and hoch); var R := Rect2(a.position + Vector2(66 if spalte else 8, _kart + (14 if size.y > 480 else 62) + (62 if g.rennen.an and hoch else 44 if hoch else 0)), Vector2.ZERO); R.end = Vector2(a.end.x - (8 if hoch else 60), a.end.y - ((306 + mehr() if hoch else 120.0) if g.hand() else 120.0))
	var alt: Array[Rect2] = []; var my := size.y * (.36 if hoch else .34)      # die Meldung in der Mitte bleibt lesbar
	for x in g.leute:
		if x.satz_t <= 0 or x.position.distance_to(g.sp.position) > 14: continue
		var o: Vector3 = x.position + Vector3(0, 1.55 * x.scale.y, 0); if g.sp.cam.is_position_behind(o): continue
		var p := g.sp.cam.unproject_position(o); if p.x < 0 or p.x > size.x or p.y < R.position.y - 40 or p.y > R.end.y + 90: continue
		var z := 15; while breit(text, x.satz, z) + 24 > R.size.x and z > 11: z -= 1
		var b := breit(text, x.satz, z) + 24; var k := minf(1, x.satz_t * 4); var q := Rect2(clampf(p.x - b / 2, R.position.x, maxf(R.position.x, R.end.x - b)), clampf(p.y - 46, R.position.y, R.end.y - 32), b, 32)
		if _sag_t > 0 and q.end.y > my - 4 and q.position.y < my + 44: q.position.y = my - 40 if my - 40 >= R.position.y else my + 48
		if alt.any(func(e: Rect2) -> bool: return e.intersects(q)): continue
		alt.append(q)
		if absf(p.x - q.get_center().x) < b / 2 - 14 and absf(p.y - 46 - q.position.y) < 4: draw_colored_polygon(PackedVector2Array([Vector2(p.x - 7, q.end.y - 2), Vector2(p.x + 7, q.end.y - 2), Vector2(p.x, q.end.y + 9)]), Color(HELL, k))
		kasten(q, Color(HELL, k), 16); tx(text, q.position + Vector2(12, 21), x.satz, z, Color(TIN, k))
func _kreuz() -> void:
	var c := size / 2; var fo := g.fo; var k := g.nacht_.visier; var f := KOR if g.saugen or k or not fo.ok else Color(Welt.FARBE[g.mat]); var r := 11.0 + (sin(g.t * 30) * 2 if g.saugen or g.spruehen else 0.0) + (4.0 if k else 0.0)
	draw_arc(c, r, 0, TAU, 32, Color(TIN, .5), 5, true); draw_arc(c, r, 0, TAU, 32, KOR if k or not fo.ok else HELL, 2.5, true); kreis(c, 3.4, TIN); kreis(c, 2.4, f)
	if k:      # Kante im Visier: wie rund ist sie schon?
		var b := 74.0; var p := c + Vector2(-b / 2, 26); kasten(Rect2(p - Vector2(3, 3), Vector2(b + 6, 14)), Color(TIN, .85), 7); kasten(Rect2(p, Vector2(b, 8)), Color(HELL, .25), 4); kasten(Rect2(p, Vector2(maxf(8, b * k.leben / k.voll), 8)), KOR, 4); return
	# Was entsteht hier gerade, oder was könnte man einsaugen?
	var s := fo.text; var gut := fo.ok; if s == "" and not g.spruehen and not (g.sp.faehrt and not g.saugen): s = g.gegenname(); gut = true
	if s == "": return
	var ko: int = fo.plan.get("k", 0) if fo.text != "" and gut else 0; var z := 15; var li := 62.0 if size.x < size.y and g.viele() and (fo.fest.is_empty() or not g.hand()) else 6.0; while breit(text, s, z) + (52 + breit(text, str(ko), z) if ko else 26.0) > size.x - li - 8 and z > 11: z -= 1
	var b := breit(text, s, z) + 26 + (breit(text, str(ko), z) + 26 if ko else 0.0); var p := Vector2(clampf(c.x - b / 2, li, maxf(li, size.x - b - 6)), c.y + 26); kasten(Rect2(p, Vector2(b, 28)), Color(TIN if gut else Color("8f2a24"), .82), 14); tx(text, p + Vector2(13, 19), s, z, HELL)
	if ko: var q := p + Vector2(b - 19 - breit(text, str(ko), z), 14); kreis(q, 6, Color(Welt.FARBE[g.mat])); tx(text, q + Vector2(10, 5), str(ko), z, GELB)
## Woher die Kanten kommen
func _rotpfeil(a: Rect2) -> void:
	var n := g.nacht_; if not n.warnt() and not (n.laeuft and n.kanten.is_empty()): return
	var o := n.tor() + Vector3(0, 2.5, 0); var c := g.sp.cam; var hinten := c.is_position_behind(o); var p := c.unproject_position(o); var r := a.grow(-54); r.position += Vector2(34, maxf(90, _kart + 40)); r.size -= Vector2(60, 130 + maxf(90, _kart + 40))
	if hinten or not r.has_point(p): var q := (p - size / 2) * (-1.0 if hinten else 1.0); q = q.normalized() * size.length(); p = (size / 2 + q).clamp(r.position, r.end)
	var w := 15 + sin(g.t * 6) * 2.5; draw_rect(Rect2(p - Vector2.ONE * (w + 3), Vector2.ONE * (w + 3) * 2), HELL); draw_rect(Rect2(p - Vector2.ONE * w, Vector2.ONE * w * 2), Color("e23b2e")); draw_colored_polygon(PackedVector2Array([p + Vector2(-8, -5), p + Vector2(8, -5), p + Vector2(0, 9)]), HELL)
## Urklecks, Murmeln, Tageszeit und eigene Ecken auf einen Blick
var _kl := Rect2()
func _klecks(a: Rect2, hoch: bool) -> void:
	var n := g.nacht_; _kl = Rect2(); if not n.visible or not g.au.vorbei(1) or g.rennen.an: return
	var b := 256.0; var h := 38.0; var p := a.position + Vector2(66, _kart + 12); if not hoch: p = Vector2(maxf(a.position.x + 10 + minf(a.size.x - 76, 470) + 10, a.end.x - 60 - b), a.position.y + 10); if p.x + b > a.end.x - 56: p = a.position + Vector2(66 if size.y > 480 else 10, _kart + (12 if size.y > 480 else 58))
	_kl = Rect2(p, Vector2(b, h)); kasten(Rect2(p + Vector2(0, 3), _kl.size), Color(TIN, .5), 19); kasten(_kl, HELL, 19)
	# Uhr: gelber Bogen für den Tag, dunkler für die Nacht
	var m := p + Vector2(20, 19); var ge := Nacht.TAG + Nacht.NACHT; var u := g.tageszeit / ge; draw_arc(m, 11, -PI / 2, -PI / 2 + TAU * Nacht.TAG / ge, 24, GELB, 4, true); draw_arc(m, 11, -PI / 2 + TAU * Nacht.TAG / ge, PI * 1.5, 14, Color("4a4f8a"), 4, true); var w := -PI / 2 + TAU * u; kreis(m + Vector2(cos(w), sin(w)) * 11, 4.2, KOR if n.warnt() or n.laeuft else TIN)
	if n.warnt(): tx(text, m + Vector2(-10, 5), str(int(n.bis())), 12, KOR, HORIZONTAL_ALIGNMENT_CENTER, 20)
	# Urklecks: Stufe und wie satt er ist, in der Nacht wie viel Leben er noch hat
	var q := p + Vector2(54, 19); if n.eckig: draw_rect(Rect2(q - Vector2(12, 12), Vector2(24, 24)), Color("8d92ac"))
	else: kreis(q, 14, Color("ffb02e")); kreis(q + Vector2(-4, -11), 6, Color("ffc45e"))
	for s: float in [-4.5, 4.5]: kreis(q + Vector2(s, -1), 2, TIN)
	draw_arc(q + Vector2(0, 3), 4, .4, PI - .4, 7, TIN, 1.6, true); var k: float = n.leben / Nacht.LEBEN[n.stufe] if n.laeuft else 1.0 if n.stufe >= 4 else float(n.satt) / n.braucht(); var rr := Rect2(q + Vector2(20, 3), Vector2(62, 8)); tx(text, q + Vector2(20, -2), "Stufe %d" % n.stufe if not n.laeuft else "Leben", 12, TIN); kasten(rr, Color(TIN, .16), 4); if k > .02: kasten(Rect2(rr.position, Vector2(maxf(8, rr.size.x * k), 8)), KOR if n.laeuft else TUE, 4)
	# Murmeln im Beutel
	var mm := p + Vector2(156, 19); kreis(mm, 9, Color("8f7fe0")); kreis(mm + Vector2(2, 2), 4, Color("7ef0c8")); kreis(mm + Vector2(-3, -4), 2.4, Color.WHITE); tx(fett, mm + Vector2(13, 6), str(n.murmeln), 16, TIN)
	for i in 3: var e := p + Vector2(212 + i * 13, 19); if i < n.ecken: draw_rect(Rect2(e - Vector2(5, 5), Vector2(10, 10)), Color("e23b2e"))
	else: kreis(e, 5, TUE)
func _auftrag(a: Rect2, x: Dictionary, hoch: bool) -> void:
	var b := minf(a.size.x - 76, 470); var z := 18 if b > 380 else 16; var zt := 14; var h1 := text.get_multiline_string_size(x.t, HORIZONTAL_ALIGNMENT_LEFT, b - 78, z).y; var h2 := text.get_multiline_string_size(x.tipp, HORIZONTAL_ALIGNMENT_LEFT, b - 78, zt).y; var h := h1 + h2 + 20 + (12 if x.k >= 0 else 0); var k := 1 - pow(1 - minf(1, neu_t * 2), 3); var p := a.position + Vector2(10, 10 - (1 - k) * (h + 30))
	_kart = h + 10
	kasten(Rect2(p + Vector2(0, 3), Vector2(b, h)), Color(TIN, .5), 24); kasten(Rect2(p, Vector2(b, h)), HELL, 24); var m := p + Vector2(34, minf(h / 2, 40)); _kopf(m, x.wer)
	draw_multiline_string(text, p + Vector2(66, 10 + z), x.t, HORIZONTAL_ALIGNMENT_LEFT, b - 78, z, -1, TIN); draw_multiline_string(text, p + Vector2(66, 12 + h1 + zt), x.tipp, HORIZONTAL_ALIGNMENT_LEFT, b - 78, zt, -1, Color("8a5f6e"))
	if x.k >= 0: var r := Rect2(p + Vector2(66, h - 15), Vector2(b - 90, 7)); kasten(r, Color(TIN, .14), 4); if x.k > .02: kasten(Rect2(r.position, Vector2(maxf(7, r.size.x * x.k), 7)), TUE, 4)
func _kopf(m: Vector2, wer: String) -> void:
	var f: Color = {"Rita": Color("ff8a5c"), "Ole": Color("5f8fd0"), "Kiri": Color("7fc7e8"), "Bo": Color("8fcf7a"), "Mina": Color("e8a0d0"), "Frau Asch": Color("d85a6a"), "Bruno": Color("ffc53d"), "Nuri": Color("c9b8f5"), "Urklecks": Color("ffb02e")}.get(wer, KOR); kreis(m, 24, f); kreis(m + Vector2(0, 3), 15, Color("ffd9b8")); for s in [-6, 6]: kreis(m + Vector2(s, 1), 2.4, TIN)
	draw_arc(m + Vector2(0, 5), 5, .3, PI - .3, 8, TIN, 1.8, true); if wer in ["Rita", "Ole"]: draw_colored_polygon(_bogen(m + Vector2(0, -6), 17, PI, TAU), GELB); draw_line(m + Vector2(-20, -6), m + Vector2(20, -6), GELB, 4, true)
func _bogen(m: Vector2, r: float, a: float, b: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in 13: var k := lerpf(a, b, i / 12.0); o.append(m + Vector2(cos(k), sin(k)) * r)
	return o
func _wegweiser(a: Rect2, x: Dictionary) -> void:
	var rz: Variant = g.rennen.ziel(); if rz == null and not x.has("ort"): return
	var o: Vector3 = rz if rz != null else x.ort; var d := o.distance_to(g.sp.auge()); var c := g.sp.cam; var hinten := c.is_position_behind(o); var p := c.unproject_position(o); var r := a.grow(-60); r.position.y += 60; r.size.y -= 150; var drin := not hinten and r.has_point(p)
	if drin and d < 4: return
	if not drin: var q := (p - size / 2) * (-1.0 if hinten else 1.0); q = q.normalized() * size.length(); p = (size / 2 + q).clamp(r.position, r.end)
	else: p.y += sin(g.t * 4) * 5
	kreis(p, 17, HELL); kreis(p, 14, KOR); if drin: draw_colored_polygon(PackedVector2Array([p + Vector2(-7, 13), p + Vector2(7, 13), p + Vector2(0, 25)]), KOR)
	tx(text, p + Vector2(-17, 5), str(int(d)), 14, HELL, HORIZONTAL_ALIGNMENT_CENTER, 34)
func _blase(p: Vector2, r: float, c: Color, an := false) -> void:
	if an: kreis(p, r + 5, HELL)
	kreis(p, r + 2, TIN); kreis(p, r, c); kreis(p + Vector2(-r * .33, -r * .38), r * .22, Color(1, 1, 1, .55))
func _vorrat(a: Rect2, hoch: bool) -> void:
	var L := g.vorrat(); if L.is_empty(): return
	var hand := g.hand(); var mx := 8 if hoch or hand else 12
	if L.size() > mx: var i0 := clampi(L.find(g.mat) - mx / 2, 0, L.size() - mx); L = L.slice(i0, i0 + mx)      # nur die Nachbarn des gewählten Stoffs
	var n := L.size(); var s := minf(50.0 if not hand else 46.0, (a.size.x - 30 if hoch or not hand else a.size.x - 420 - (gr() - 1) * 520) / n); var rr := minf(17.0, s * .42); var x0 := size.x / 2 - (n - 1) * s / 2; var y := a.end.y - 40
	if hoch and hand: y = a.end.y - 236 - mehr()
	for i in n:
		var m: int = L[i]; var p := Vector2(x0 + i * s, y - (6 if m == g.mat else 0)); _stoff(p, rr, m, m == g.mat); var fu := minf(1, g.lager.get(m, 0) / float(g.tank())); if g.besuch == "": draw_arc(p, rr + 2, -PI / 2, -PI / 2 + TAU * fu, 20, GELB if fu >= 1 else TUE, 2.6, true)
		_kn["m%d" % m] = Rect2(p - Vector2(s / 2, 25), Vector2(s, 56)); if Spiel.werk: continue
		var q := str(g.lager.get(m, 0)); rand(text, p + Vector2(-23, 33), q, HORIZONTAL_ALIGNMENT_CENTER, 46, 12, 5, TIN); tx(text, p + Vector2(-23, 33), q, 12, HELL, HORIZONTAL_ALIGNMENT_CENTER, 46)
	if _wahl(): return
	var na: String = Welt.NAME[g.mat]; rand(text, Vector2(size.x / 2 - 100, y - 32), na, HORIZONTAL_ALIGNMENT_CENTER, 200, 15, 6, TIN); tx(text, Vector2(size.x / 2 - 100, y - 32), na, 15, HELL, HORIZONTAL_ALIGNMENT_CENTER, 200)
## Beschriftung mit Pfeilen für Größe, Möbelstück oder Kopie
func _wahl() -> bool: return g.viele() and not g.sp.faehrt
func _formen(a: Rect2, hoch: bool) -> void:
	if g.sp.faehrt and hoch: return
	var gross := size.y > 480; var F := range(Former.WAFFEN.size()).filter(g.form_da); var n := F.size(); var x := a.position.x + (32.0 if gross else 34.0); var y := a.position.y + _kart + (36.0 if gross else 28.0); var platz := (a.end.y - y - (200 + mehr() if g.hand() else 90.0)) if gross else minf(520.0, a.size.x - 120); var schmal := hoch and g.hand(); if schmal: platz = a.end.y - y - 290 - mehr()
	var s := minf(54.0 if gross else 46.0, platz / (maxi(n - 1, 1) if schmal else n + 1)); var r := s * .40; var fest := not g.fo.fest.is_empty(); var L: Array = g.fo.arten(); var fu: int = g.fo.wahl.get(g.form, 0) % L.size()
	if n > 1 and not (fest and g.hand()):
		for j in n:
			var i: int = F[j]; var p := Vector2(x + (0.0 if gross else j * s), y + (j * s if gross else 0.0)); _kn["f%d" % i] = Rect2(p - Vector2.ONE * s / 2, Vector2.ONE * s); var an := i == g.form; if an and neu_form > 0: kreis(p, r + 6 + sin(g.t * 9) * 3, KOR)
			kreis(p, r + 2, TIN); kreis(p, r, GELB if an else HELL); _funkbild(["strang", "kuppel", "wand", "bruecke", "turm", "roehre", "tuer", "glaetten", "versetzen", "moebel"][i], p, r)
			if not g.hand(): kreis(p + Vector2(r * .8, -r * .8), 8, TIN); tx(text, p + Vector2(r * .8 - 8, -r * .8 + 4), str((i + 1) % 10), 11, HELL, HORIZONTAL_ALIGNMENT_CENTER, 16)
		if g.hand() and L.size() > 1 and funk_t < 6.0 and not fest:      # am Handy klappen die Funktionen neben dem Aufsatz auf
			var j := F.find(g.form); var o := Vector2(x + s * .5 + 30, y + j * s) if gross else Vector2(x + 4, y + 48); var w := minf(48.0, (a.end.x - o.x - 24) / L.size()); kasten(Rect2(o - Vector2(26, 25), Vector2(w * (L.size() - 1) + 52, 50)), Color(TIN, .85), 25)
			for i in L.size(): _funkknopf(i, L[i], o + Vector2(i * w, 0), minf(20, w * .43), i == fu, w)
	if g.w.rueck.size() and not fest:
		var i := n if n > 1 else 0; var p := Vector2(x + (0.0 if gross else i * s + 6), y + (i * s + 4 if gross else 0.0)); if schmal: r = 19; s = 48; p = Vector2(a.end.x - 28, a.position.y + 124)
		_kn["zurueck"] = Rect2(p - Vector2.ONE * s / 2, Vector2.ONE * s); kreis(p, r, Color(TIN, .75)); draw_arc(p + Vector2(1, 1), r * .48, -2.4, 1.6, 14, HELL, 3, true); draw_colored_polygon(PackedVector2Array([p + Vector2(-r * .62, -r * .05), p + Vector2(-r * .55, -r * .62), p + Vector2(-r * .05, -r * .35)]), HELL)
	if fest: _feinpult(a, hoch); return
	if not _wahl(): return
	var f: String = g.fo.form(); var t: String = g.fo.name_(); var pf := true
	if f == "moebel": t = "%s aus %s" % [Moebel.ARTEN[g.moebel_i][1], Welt.NAME[g.mat]]
	elif f == "stempel": t = "Noch nichts kopiert" if g.vorlagen.is_empty() else "Kopie %d von %d" % [clampi(g.vorlage_i, 1, g.vorlagen.size()), g.vorlagen.size()]; pf = g.vorlagen.size() > 1
	elif f in ["versetzen", "kopieren", "fahrzeug"]: pf = false
	else:
		if not g.fo.art() in [Former.LOCH, Former.BOHR] and (g.fo.art() != Former.PINSEL or f == "faerben") and f != "graben": t += " aus " + Welt.NAME[g.mat]
		t += "   " + g.fo.vorgabe()
	var rand_ := 118.0 if schmal else 0.0; var z := 17; while breit(text, t, z) + (84 if pf else 40) > a.size.x - rand_ and z > 12: z -= 1
	var b := maxf(190.0, breit(text, t, z) + (84 if pf else 40)); var q := Rect2(size.x / 2 - b / 2, a.end.y - (116 if not schmal else 306 + mehr()), b, 36); kasten(q, Color(TIN, .85), 18); tx(text, q.position + Vector2(0, 24), t, z, HELL, HORIZONTAL_ALIGNMENT_CENTER, b)
	if pf:
		for e in [-1.0, 1.0]:
			var m := q.get_center() + Vector2(e * (b / 2 - 18), 0); _kn["mo-" if e < 0 else "mo+"] = Rect2(m - Vector2(24, 24), Vector2(48, 48))
			if f in ["moebel", "stempel"]: draw_colored_polygon(PackedVector2Array([m + Vector2(e * 7, 0), m + Vector2(-e * 4, -8), m + Vector2(-e * 4, 8)]), GELB)
			else: _strich(m, 7, e > 0, GELB)
	# Feinbau an oder aus
	var m := Vector2(q.end.x + 27, q.get_center().y); if g.fo.art() in [Former.MALEN, Former.PINSEL]: m.x = -99
	if m.x > 0: _kn["fein"] = Rect2(m - Vector2(25, 25), Vector2(50, 50)); kreis(m, 20, TIN); kreis(m, 18, GELB if g.fo.fein else HELL); _regler(m, 9, TIN); if not g.hand(): kreis(m + Vector2(14, -14), 8, TIN); tx(text, m + Vector2(6, -10), "C", 11, HELL, HORIZONTAL_ALIGNMENT_CENTER, 16)
	# Am Rechner stehen alle Funktionen des Aufsatzes über der Beschriftung
	if not g.hand() and L.size() > 1:
		var w := 48.0; var o := Vector2(size.x / 2 - (L.size() - 1) * w / 2, q.position.y - 30); kasten(Rect2(o - Vector2(28, 25), Vector2(w * (L.size() - 1) + 56, 50)), Color(TIN, .6), 25)
		for i in L.size(): _funkknopf(i, L[i], o + Vector2(i * w, 0), 20, i == fu, w)
		var k := o + Vector2(L.size() * w - 8, 0); kreis(k, 11, TIN); tx(text, k + Vector2(-11, 5), "Q", 13, HELL, HORIZONTAL_ALIGNMENT_CENTER, 22)
func _funkknopf(i: int, f: String, p: Vector2, r: float, an: bool, w: float) -> void: _kn["u%d" % i] = Rect2(p - Vector2(w / 2, 26), Vector2(w, 52)); kreis(p, r, GELB if an else HELL); _funkbild(f, p, r)
func _strich(m: Vector2, r: float, plus_: bool, c: Color) -> void: draw_line(m - Vector2(r, 0), m + Vector2(r, 0), c, 3.4, true); if plus_: draw_line(m - Vector2(0, r), m + Vector2(0, r), c, 3.4, true)
func _regler(m: Vector2, r: float, c: Color) -> void: for e: Array in [[-.7, .35], [0.0, -.4], [.7, .1]]: draw_line(m + Vector2(-r, e[0] * r), m + Vector2(r, e[0] * r), c, 2, true); kreis(m + Vector2(e[1] * r, e[0] * r), r * .3, c)
## Regler für das festgesetzte Stück: am Handy zum Tippen, am Rechner mit Tasten
func _feinpult(a: Rect2, hoch: bool) -> void:
	var fo := g.fo; var L := fo.regler(); var hand := g.hand(); var n := L.size(); var sp := 3 if hoch and (hand or size.x < 700) else 4 if hand else n; var ze := ceili(n / float(sp)); var li := (a.size.x - 340) if hand and not hoch else a.size.x - 16.0; var w := minf(134.0, li / sp); var h := 48.0; var y0 := a.end.y - (24.0 if not hand else 12.0) - ze * h; if hand and hoch: y0 = a.end.y - 206 - mehr() - ze * h
	var x0 := size.x / 2 - minf(n, sp) * w / 2; kasten(Rect2(x0 - 6, y0 - 6, minf(n, sp) * w + 12, ze * h + 12), Color(TIN, .82), 26); var tl := "Einstellen, dann Bauen" if hand else "Einstellen, dann links klicken. Rechts verwirft"; rand(text, Vector2(0, y0 - 16), tl, HORIZONTAL_ALIGNMENT_CENTER, size.x, 15, 6, TIN); tx(text, Vector2(0, y0 - 16), tl, 15, HELL, HORIZONTAL_ALIGNMENT_CENTER, size.x)
	var masse := L.filter(func(k: String) -> bool: return k in ["l", "r", "h", "w"])
	for i in n:
		var k: String = L[i]; var q := Rect2(x0 + (i % sp) * w + 3, y0 + (i / sp) * h + 3, w - 6, h - 6); kasten(q, Color(HELL, .13), 21); var c := q.get_center(); var t: String = Former.REGLER[k]
		for e: float in [-1.0, 1.0]: var m := c + Vector2(e * (q.size.x / 2 - 20), 0); kreis(m, 15, HELL); _strich(m, 6, e > 0, TIN); _kn[("fe-" if e < 0 else "fe+") + k] = Rect2(Vector2(c.x - (w / 2 if e < 0 else 0.0), c.y - h / 2), Vector2(w / 2, h))
		var hi: String = "" if hand else "Rad" if masse and k == masse[0] else "Umsch. Rad" if masse.size() > 1 and k == masse[1] else {"x": " ", "z": " ", "v": "Umsch.      ", "d": "R", "w": "X"}.get(k, ""); tx(text, Vector2(q.position.x, c.y + (1 if hi else 5)), t, 13, HELL, HORIZONTAL_ALIGNMENT_CENTER, q.size.x); if hi: tx(text, Vector2(q.position.x, c.y + 14), hi, 11, GELB, HORIZONTAL_ALIGNMENT_CENTER, q.size.x)
		if not hand and k in ["x", "z", "v"]:      # Pfeiltasten gemalt, die Schrift hat keine
			var m := c + Vector2(17 if k == "v" else 0, 10); for e: float in [-1.0, 1.0]: var d := Vector2(e, 0) if k == "x" else Vector2(0, e); var u := d.orthogonal(); draw_colored_polygon(PackedVector2Array([m + d * 7, m + d * 2 + u * 4.5, m + d * 2 - u * 4.5]), GELB)
func _punkte(p: Vector2, r: float, L: Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in range(0, L.size(), 2): o.append(p + Vector2(L[i], L[i + 1]) * r)
	return o
func _zug(p: Vector2, r: float, L: Array, b: float) -> void: draw_polyline(_punkte(p, r, L), TIN, r * b, true)
func _flaeche(p: Vector2, r: float, L: Array, c := TIN) -> void: draw_colored_polygon(_punkte(p, r, L), c)
## Kleine Zeichen für jede Funktion der Pistole
func _funkbild(f: String, p: Vector2, r: float) -> void:
	var c := TIN; var K := func(x: float, y: float, b: float, h: float, e := 4) -> void: kasten(Rect2(p + Vector2(x, y) * r, Vector2(b, h) * r), c, e)
	match f:
		"strang": draw_polyline(_welle(p, r * .55), c, r * .22, true)
		"weg": _flaeche(p, r, [-.6, .6, -.18, -.6, .18, -.6, .6, .6]); for y: float in [.3, -.15, -.45]: draw_line(p + Vector2(0, y) * r, p + Vector2(0, y - .16) * r, HELL, r * .1)
		"zaun": K.call(-.65, 0.0, 1.3, .34); _zug(p, r, [-.7, .5, .7, .5], .12)
		"kuppel": draw_arc(p + Vector2(0, r * .35), r * .55, PI, TAU, 16, c, r * .22, true); _zug(p, r, [-.7, .38, .7, .38], .16)
		"kuppel_tuer": draw_colored_polygon(_bogen(p + Vector2(0, r * .45), r * .68, PI, TAU), c); draw_colored_polygon(_bogen(p + Vector2(0, r * .15), r * .22, PI, TAU), HELL); draw_rect(Rect2(p + Vector2(-.22, .14) * r, Vector2(.44, .33) * r), HELL)
		"haus": draw_colored_polygon(_bogen(p + Vector2(0, -r * .02), r * .72, PI, TAU), c); K.call(-.55, -.1, 1.1, .68, 2); draw_rect(Rect2(p + Vector2(-.16, .14) * r, Vector2(.32, .45) * r), HELL); for x: float in [-.36, .36]: kreis(p + Vector2(x, .16) * r, r * .1, HELL)
		"zelt": _flaeche(p, r, [-.7, .5, 0, -.68, .7, .5]); _flaeche(p, r, [-.2, .5, 0, .02, .2, .5], HELL)
		"schale": draw_colored_polygon(_bogen(p + Vector2(0, -r * .15), r * .66, 0, PI), c); draw_colored_polygon(_bogen(p + Vector2(0, -r * .16), r * .4, 0, PI), HELL)
		"kugel": kreis(p, r * .56, c); kreis(p + Vector2(-.2, -.2) * r, r * .13, HELL)
		"wand": K.call(-.55, -.4, 1.1, .8, 5)
		"bogenwand": draw_arc(p + Vector2(0, r * .45), r * .72, PI + .25, TAU - .25, 16, c, r * .3, true); kreis(p + Vector2(0, .4) * r, r * .13, c)
		"ring": draw_arc(p, r * .56, 0, TAU, 24, c, r * .2, true); kreis(p, r * .13, c)
		"zinnen": K.call(-.62, -.15, 1.24, .62, 3); for x: float in [-.44, 0, .44]: kreis(p + Vector2(x, -.26) * r, r * .2, c)
		"tor": draw_arc(p + Vector2(0, -r * .08), r * .46, PI, TAU, 16, c, r * .24, true); for x: float in [-.46, .46]: draw_line(p + Vector2(x, -.1) * r, p + Vector2(x, .6) * r, c, r * .24)
		"bruecke": draw_arc(p + Vector2(0, r * .75), r * .8, PI + .5, TAU - .5, 14, c, r * .22, true)
		"rampe": _flaeche(p, r, [-.68, .45, .62, -.4, .62, .45])
		"treppe": _zug(p, r, [-.65, .5, -.65, .2, -.22, .2, -.22, -.12, .2, -.12, .2, -.45, .65, -.45], .2)
		"platte": K.call(-.68, -.22, 1.36, .28, 6); K.call(-.4, .34, .8, .1, 2)
		"turm": K.call(-.28, -.6, .56, 1.2); K.call(-.42, -.66, .84, .24, 3)
		"wendel": _zug(p, r, [0, -.68, 0, .68], .14); for y: float in [-.4, 0, .4]: _zug(p, r, [-.5, y + .14, .5, y - .14], .16)
		"saeule": K.call(-.18, -.5, .36, 1.0, 2); for y: float in [-.66, .46]: K.call(-.42, y, .84, .2, 3)
		"pilz": draw_colored_polygon(_bogen(p + Vector2(0, r * .05), r * .66, PI, TAU), c); K.call(-.16, .0, .32, .62, 3)
		"kegel": _flaeche(p, r, [-.6, .5, 0, -.66, .6, .5])
		"roehre": draw_arc(p, r * .45, 0, TAU, 20, c, r * .24, true)
		"rutsche": _zug(p, r, [-.62, -.55, -.3, .1, .1, .42, .68, .46], .26); kreis(p + Vector2(.02, -.12) * r, r * .16, c)
		"tunnel": draw_colored_polygon(_bogen(p + Vector2(0, r * .45), r * .78, PI, TAU), c); draw_colored_polygon(_bogen(p + Vector2(0, r * .45), r * .4, PI, TAU), HELL)
		"graben": _zug(p, r, [-.75, -.2, -.4, -.2, -.28, .35, .28, .35, .4, -.2, .75, -.2], .2)
		"tuer": draw_colored_polygon(_bogen(p + Vector2(0, -r * .1), r * .5, PI, TAU), c); K.call(-.5, -.15, 1.0, .72, 2); draw_colored_polygon(_bogen(p + Vector2(0, -r * .02), r * .27, PI, TAU), HELL); draw_rect(Rect2(p + Vector2(-r * .27, -r * .04), Vector2(r * .54, r * .62)), HELL)
		"fenster": draw_arc(p, r * .5, 0, TAU, 22, c, r * .18, true); _zug(p, r, [-.5, 0, .5, 0], .12); _zug(p, r, [0, -.5, 0, .5], .12)
		"loch": K.call(-.6, -.5, 1.2, 1.0, 5); kreis(p + Vector2(.24, -.2) * r, r * .42, HELL)
		"kappen": K.call(-.5, .05, 1.0, .5, 3); _flaeche(p, r, [-.2, -.55, .2, -.55, 0, -.28]); for x: float in [-.55, -.1, .35]: _zug(p, r, [x, -.12, x + .22, -.12], .1)
		"glaetten": draw_polyline(_welle(p + Vector2(0, -r * .28), r * .5), c, r * .13, true); _zug(p, r, [-.6, .32, .6, .32], .24)
		"ebnen": _zug(p, r, [-.65, .4, .65, .4], .24); for x: float in [-.3, .3]: _zug(p, r, [x, -.6, x, -.1], .13); _flaeche(p, r, [x - .2, -.2, x + .2, -.2, x, .14])
		"heben": draw_colored_polygon(_bogen(p + Vector2(0, r * .6), r * .55, PI, TAU), c); _zug(p, r, [0, -.05, 0, -.4], .16); _flaeche(p, r, [-.26, -.34, .26, -.34, 0, -.74])
		"senken": _zug(p, r, [-.7, .1, -.42, .14, -.2, .5, .2, .5, .42, .14, .7, .1], .2); _zug(p, r, [0, -.72, 0, -.3], .16); _flaeche(p, r, [-.26, -.34, .26, -.34, 0, .06])
		"faerben": _flaeche(p, r, [0, -.72, .34, -.12, -.34, -.12]); kreis(p + Vector2(0, .12) * r, r * .42, c); kreis(p + Vector2(0, .12) * r, r * .28, Color(Welt.FARBE[g.mat]))
		"versetzen": for i in 4: var d := Vector2.UP.rotated(i * PI / 2); var q := d.orthogonal(); draw_line(p, p + d * r * .5, c, r * .16); draw_colored_polygon(PackedVector2Array([p + d * r * .78, p + (d * .44 + q * .22) * r, p + (d * .44 - q * .22) * r]), c)
		"kopieren": kasten(Rect2(p + Vector2(-r * .55, -r * .55), Vector2(r * .75, r * .75)), Color(c, .45), 5); K.call(-.2, -.2, .75, .75, 5)
		"stempel": K.call(-.55, -.5, 1.1, 1.0, 6); _strich(p, r * .3, true, HELL)
		"fahrzeug": K.call(-.6, -.3, 1.2, .5, 6); K.call(-.32, -.58, .64, .5, 5); for s: float in [-.34, .34]: kreis(p + Vector2(r * s, r * .3), r * .24, c); kreis(p + Vector2(r * s, r * .3), r * .1, HELL)
		"moebel": K.call(-.4, -.05, .8, .25); K.call(-.42, -.55, .24, .7); for s: float in [-.3, .3]: draw_line(p + Vector2(r * s, r * .1), p + Vector2(r * s, r * .55), c, 3, true)
func _welle(p: Vector2, r: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in 13: o.append(p + Vector2(lerpf(-r, r, i / 12.0), sin(i * .52) * r * .6))
	return o
func _finger(a: Rect2, hoch: bool) -> void:
	var k := gr(); var li: bool = g.einst.links; var o := g.stick_o if g._finger.values().has("stick") else Vector2(a.position.x + 86 if not li else a.end.x - 86, a.end.y - 92); kreis(o, 52, Color(TIN, .28)); draw_arc(o, 52, 0, TAU, 40, Color(HELL, .6), 3, true); kreis(o + Vector2(g.stick.x, -g.stick.y) * 34, 23, Color(HELL, .85))
	var f: String = g.fo.form(); var fest := not g.fo.fest.is_empty(); var st: String = "Bauen"
	if g.nacht_.visier: st = "Sprühen"
	elif fest: st = "Bauen"
	elif f == "versetzen": st = "Absetzen" if g.fo.last else "Nehmen"
	else: st = {"strang": "Sprühen", "weg": "Ziehen", "zaun": "Ziehen", "moebel": "Stellen", "stempel": "Stellen", "kopieren": "Kopieren", "fahrzeug": "Räder", "tuer": "Schnitt", "fenster": "Schnitt", "loch": "Schnitt", "kappen": "Schnitt", "tunnel": "Bohren", "graben": "Graben"}.get(f, "Kneten" if g.fo.art() == Former.PINSEL else "Bauen")
	for e: Array in [["spr", Vector2(-62, -72), 42.0, Color(Welt.FARBE[g.mat]), st, g.spruehen], ["sau", Vector2(-150, -50), 33.0, KOR, "Weg" if fest else "Zurück" if g.fo.last else "Saugen", g.saugen], ["hopp", Vector2(-52, -160), 27.0, HELL, "Hupe" if g.sp.faehrt and g.sp.faehrt.art != "flitzer" else "Hopp", false]]:
		var v: Vector2 = e[1] * k; var p := Vector2(a.end.x + v.x if not li else a.position.x - v.x, a.end.y + v.y); var r: float = e[2] * k; _kn[e[0]] = Rect2(p - Vector2.ONE * (r + 6), Vector2.ONE * (r + 6) * 2); kreis(p, r + 3, TIN); kreis(p, r * (.92 if e[5] else 1.0), e[3]); var z := int((14 if e[2] > 30 else 12) * k); tx(text, p + Vector2(-r, z * .36), e[4], z, TIN, HORIZONTAL_ALIGNMENT_CENTER, r * 2)
func knopf_bei(p: Vector2) -> String:
	for n: String in ["spr", "sau", "hopp", "u0", "u1", "u2", "u3", "u4", "u5"] + _kn.keys(): if _kn.has(n) and (_kn[n] as Rect2).has_point(p): return n
	return ""

func _zbild(p: Vector2, z: String, r: float) -> void:
	match z:
		"sand": _blase(p, r, Color(Welt.FARBE[Welt.SAND]))
		"lehm": _blase(p, r, Color(Welt.FARBE[Welt.LEHM]))
		"stein": _blase(p, r, Color(Welt.FARBE[Welt.STEIN]))
		"pilz": kreis(p, r + 2, TIN); kreis(p, r, Color("3f3a5e")); kasten(Rect2(p + Vector2(-r * .13, 0), Vector2(r * .26, r * .6)), HELL, 4); draw_colored_polygon(_bogen(p + Vector2(0, r * .1), r * .55, PI, TAU), Color(Deko.ZFARBE.pilz))
		"saft": kreis(p, r + 2, TIN); kreis(p, r, Color("ffd6e2")); for q: Vector2 in [Vector2(-.25, .15), Vector2(.28, .1), Vector2(0, -.25)]: kreis(p + q * r, r * .32, Color(Deko.ZFARBE.saft))
		"honig": kreis(p, r + 2, TIN); kreis(p, r, Color("8a4f2a")); for q: Vector2 in [Vector2(0, -.38), Vector2(-.34, .16), Vector2(.34, .16)]: draw_colored_polygon(_sechs(p + q * r, r * .36), Color(Deko.ZFARBE.honig))
		"watte": kreis(p, r + 2, TIN); kreis(p, r, Color("8fb8e0")); for q: Vector2 in [Vector2(-.36, .1), Vector2(.36, .1), Vector2(0, -.18), Vector2(0, .2)]: kreis(p + q * r, r * .36, Color(Deko.ZFARBE.watte))
		"glut": kreis(p, r + 2, TIN); kreis(p, r, Color("4a2f3f")); draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r * .65), p + Vector2(r * .35, r * .1), p + Vector2(r * .18, r * .55), p + Vector2(-r * .18, r * .55), p + Vector2(-r * .35, r * .1)]), Color(Deko.ZFARBE.glut))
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
	draw_rect(Rect2(Vector2.ZERO, size), Color(TIN, .45)); var b := minf(a.size.x - 20, 620); var h := minf(a.size.y - 16, 530.0 if hoch else 424.0); var r := Rect2(a.get_center() - Vector2(b, h) / 2, Vector2(b, h)); var o := r.position; kasten(Rect2(o + Vector2(0, 6), r.size), TIN, 34); kasten(r, HELL, 34)
	tx(fett, o + Vector2(0, 40), "Mischtopf" if g.misch_ort.distance_to(g.de.mischer.position) > 3 else "Betonmischer", 26, KOR, HORIZONTAL_ALIGNMENT_CENTER, b); var c := r.end - Vector2(b - (b - 30), h - 30); _kn["zu"] = Rect2(c - Vector2.ONE * 26, Vector2.ONE * 52); kreis(c, 17, TIN); draw_line(c - Vector2(6, 6), c + Vector2(6, 6), HELL, 4, true); draw_line(c + Vector2(-6, 6), c + Vector2(6, -6), HELL, 4, true)
	# Trommel in der Mitte
	var m := Vector2(o.x + b / 2, o.y + 112); var w := g.misch_t; var dr: float = g.t * (12 if w >= 0 else .8); var sh := Vector2(sin(g.t * 60), cos(g.t * 47)) * (3 if w >= 0 else 0); kreis(m + sh, 52, TIN); kreis(m + sh, 48, KOR)
	for i in 6: var q: float = dr + TAU * i / 6; kreis(m + sh + Vector2(cos(q), sin(q)) * 40, 5, HELL)
	kreis(m + sh, 30, TIN)
	if g.ergebnis > 0 and w < 0: var k := minf(1, g.ergebnis_t * 4); _stoff(m, 28 * k, g.ergebnis)
	for i in 2:
		var p := m + Vector2(-108 if i == 0 else 108, 0)
		if i < g.wahl.size(): var k := clampf(w * 2.5, 0, 1) if w >= 0 else 0.0; _zbild(p.lerp(m, k), g.wahl[i], 26 * (1 - k * .6)) if Spiel.ZGRUND.has(g.wahl[i]) else _stoff(p.lerp(m, k), 26 * (1 - k * .6), int(g.wahl[i].substr(1)))
		else: draw_arc(p, 26, 0, TAU, 30, Color(TIN, .25), 3, true); tx(fett, p + Vector2(-26, 9), "?", 24, Color(TIN, .3), HORIZONTAL_ALIGNMENT_CENTER, 52)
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
	if seiten > 1: for e in [-1.0, 1.0]: var q := Vector2(o.x + b / 2 + e * (b / 2 - 28), y - 4); _kn["ms-" if e < 0 else "ms+"] = Rect2(q - Vector2(22, 30), Vector2(44, 60)); draw_colored_polygon(PackedVector2Array([q + Vector2(e * 7, 0), q + Vector2(-e * 5, -9), q + Vector2(-e * 5, 9)]), KOR)
	if _sag_t > 0 and w < 0 and g.ergebnis == 0: tx(text, o + Vector2(0, 66), _sag, 14, KOR, HORIZONTAL_ALIGNMENT_CENTER, b)
func _buch(a: Rect2, hoch: bool) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(TIN, .5)); var b := minf(a.size.x - 20, 640); var h := minf(a.size.y - 16, 640.0 if hoch else 396.0); var r := Rect2(a.get_center() - Vector2(b, h) / 2, Vector2(b, h)); var o := r.position; kasten(Rect2(o + Vector2(0, 6), r.size), TIN, 32); kasten(r, HELL, 32)
	var c := Vector2(r.end.x - 32, o.y + 34); _kn["zu"] = Rect2(c - Vector2.ONE * 28, Vector2.ONE * 56); kreis(c, 17, TIN); draw_line(c - Vector2(6, 6), c + Vector2(6, 6), HELL, 4, true); draw_line(c + Vector2(-6, 6), c + Vector2(6, -6), HELL, 4, true)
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
		elif g.wild.haeuser.has(q): draw_arc(o + Vector2(0, 3), 6, PI, TAU, 10, TIN, 3, true)
		if g.fahne(q) != null and q != Vector2i.ZERO: draw_line(o + Vector2(rr * .5, 0), o + Vector2(rr * .5, -20), TIN, 2.5, true); kasten(Rect2(o + Vector2(rr * .5, -21), Vector2(15, 10)), KOR, 3)
		if (q == Vector2i.ZERO or g.fahne(q) != null) and Vector2(p.x, p.z).distance_to(I.m) > 60: _kn["k%d,%d" % [q.x, q.y]] = Rect2(o - Vector2.ONE * maxf(rr, 24), Vector2.ONE * maxf(rr, 24) * 2)
		rand(text, o + Vector2(-60, rr + 15), I.name_, HORIZONTAL_ALIGNMENT_CENTER, 120, 12, 4, Color(HELL, .9)); tx(text, o + Vector2(-60, rr + 15), I.name_, 12, TIN, HORIZONTAL_ALIGNMENT_CENTER, 120)
	var d := Vector2(-sin(g.sp.dreh), -cos(g.sp.dreh)); var e := Vector2(-d.y, d.x); draw_colored_polygon(PackedVector2Array([c + d * 14, c - d * 8 + e * 9, c - d * 4, c - d * 8 - e * 9]), TIN); draw_colored_polygon(PackedVector2Array([c + d * 10, c - d * 5.5 + e * 5.5, c - d * 2.5, c - d * 5.5 - e * 5.5]), KOR)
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
	if g.hand(): K.append_array([["e_vibra", "Vibration: " + ("An" if e.vibra else "Aus")], ["e_gross", "Knöpfe: " + ("Groß" if e.gross else "Normal")], ["e_links", "Sprühen mit: " + ("Links" if e.links else "Rechts")]])
	var n := 1 if hoch else 2; var b := (r.size.x - 32 - (n - 1) * 10) / n; var i := 0
	for k: Array in K:
		var q := Rect2(r.position.x + 16, r.position.y + 72, r.size.x - 32, 54) if i == 0 else Rect2(r.position.x + 16 + ((i - 1) % n) * (b + 10), r.position.y + 140 + ((i - 1) / n) * 56, b, 46); _kn[k[0]] = q; kasten(q, k[2] if k.size() > 2 else Color(TIN, .09), 23); tx(text, q.position + Vector2(0, q.size.y / 2 + 6), k[1], 18 if i == 0 else 16, TIN, HORIZONTAL_ALIGNMENT_CENTER, q.size.x); i += 1
	if g.hand(): return
	var L := ["1 bis 0: Aufsatz,  Q: nächste Funktion,  C: Feinbau,  R: drehen,  Z: zurück", "Mausrad: Stoff, beim Drücken die Höhe.  Umschalt und Rad: Größe", "Kopien und Möbel wechseln mit X.  E mischt, F steigt ein"]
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
	elif not g.hand(): var h := "WASD laufen, Leertaste springen, links bauen, rechts saugen, 1 bis 0 und Q: Werkzeug"; var bh := breit(text, h, 15) + 28; kasten(Rect2(size.x / 2 - bh / 2, r.end.y + 16, bh, 30), Color(HELL, .92), 15); tx(text, Vector2(size.x / 2 - bh / 2 + 14, r.end.y + 36), h, 15, TIN)
func tippe(p: Vector2) -> bool:
	var n := ""
	for k: String in ["ton", "neu", "start", "zu", "steig", "misch", "u0", "u1", "u2", "u3", "u4", "u5", "mo-", "mo+", "fein", "tab0", "tab1", "tab2"] + _kn.keys(): if _kn.has(k) and (_kn[k] as Rect2).has_point(p): n = k; break
	if n == "": return false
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
		"werk": Sfx.play("klick"); g.werkstatt(true)
		"werkzu": Sfx.play("klick"); g.werkstatt(false)
		"kanten": g.kanten_rufen()
		"tab0", "tab1", "tab2": buch_tab = int(n[3]); Sfx.play("klick")
		"teile": Sfx.play("klick"); g.teile()
		"heim": g.heim()
		"e_grafik", "e_blick", "e_musik", "e_friedlich", "e_links", "e_gross", "e_vibra": g.stelle_ein(n.substr(2))
		"misch": g.mische_auf()
		_:
			if n.begins_with("fe"): g.fo.stell(n.substr(3), 1 if n[2] == "+" else -1)
			elif n[0] == "u": funk_t = 0.0; g.funk_wahl(int(n[1]))
			elif n.begins_with("ms"): mseite += 1 if n == "ms+" else -1; Sfx.play("klick")
			elif n[0] == "z": g.zutat(n.substr(1))
			elif n[0] == "k": var q := n.substr(1).split(","); g.reise_zu(Vector2i(int(q[0]), int(q[1])))
			elif n[0] == "f" and n.length() == 2:
				if g.hand() and int(n[1]) == g.form and funk_t > 6.0 and g.fo.fest.is_empty(): funk_t = 0.0; Sfx.play("klick")
				else: g.form_wahl(int(n[1]))
			elif n[0] == "m": g.mat = int(n.substr(1)); Sfx.play("klick", -6)
	return true
