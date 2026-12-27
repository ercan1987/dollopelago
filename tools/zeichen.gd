extends Node
## Malt alle Zeichen der Anzeige einmal groß und legt sie als einen Bogen nach assets/ui/zeichen.res.
## So braucht die Anzeige im Spiel fast nur noch eine Textur.  Aufruf: tools/zeichen.sh
const HELL := Hud.HELL
const TIN := Hud.TIN
const KOR := Hud.KOR
const GELB := Hud.GELB
const SS := 4      # vierfach groß malen, dann verkleinern
var _scheibe: ImageTexture
var B := Control.new()
func _ready() -> void:
	_mach_scheibe(); var v := SubViewport.new(); v.size = Vector2i(1024, 1280) * SS; v.transparent_bg = true; v.disable_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v); v.add_child(B); B.scale = Vector2.ONE * SS; B.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; B.draw.connect(_malen)
	for k in 4: await RenderingServer.frame_post_draw
	var m := v.get_texture().get_image(); m.convert(Image.FORMAT_RGBA8); var k := SS
	while k > 1: m.shrink_x2(); k /= 2
	for y in 1280: for x in 1024:      # auf durchsichtigem Grund gemalt: Farbe wieder durch die Deckkraft teilen
		var c := m.get_pixel(x, y); if c.a > 0 and c.a < 1: m.set_pixel(x, y, Color(minf(1, c.r / c.a), minf(1, c.g / c.a), minf(1, c.b / c.a), c.a))
	var weiss := _scheibe.get_image(); weiss.clear_mipmaps(); m.blit_rect(weiss, Rect2i(0, 0, 256, 256), Vector2i.ZERO)
	for y in 1280: for x in 1024: var c := m.get_pixel(x, y); if c.a == 0: m.set_pixel(x, y, _nachbar(m, x, y))
	m.save_png("/tmp/zeichen.png"); DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/ui")); print("Info gespeichert: ", ResourceSaver.save(m, "res://assets/ui/zeichen.res", ResourceSaver.FLAG_COMPRESS)); get_tree().quit()
## Durchsichtige Punkte bekommen die Farbe ihres Nachbarn, sonst gibt es dunkle Säume
func _nachbar(m: Image, x: int, y: int) -> Color:
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var q := Vector2i(x, y) + d; if q.x < 0 or q.y < 0 or q.x > 1023 or q.y > 1279: continue
		var c := m.get_pixelv(q); if c.a > .02: return Color(c.r, c.g, c.b, 0)
	return Color(1, 1, 1, 0)
func _malen() -> void:
	for n: String in Hud.zeichen_orte():
		var q: Rect2 = Hud.zeichen_orte()[n]; var p := q.get_center(); var r := q.size.x * 60 / 128
		match n:
			"stern": _stern(p, r * .92, Color.WHITE)
			"ton_an", "ton_aus": B.draw_set_transform(p, 0, Vector2.ONE * 5.0); _ton(Vector2.ZERO, n == "ton_an"); B.draw_set_transform(Vector2.ZERO)
			"zurueck": var e := r * .92; B.draw_arc(p + Vector2(4, 4), e * .55, -2.4, 1.6, 40, Color.WHITE, 11, true); B.draw_colored_polygon(PackedVector2Array([p + Vector2(-e * .72, -e * .03), p + Vector2(-e * .64, -e * .74), p + Vector2(-e * .02, -e * .38)]), Color.WHITE)
			"minus": K_(p + Vector2(-r, -r * .24), Vector2(r * 2, r * .48), Color.WHITE, r * .23)
			"plus": K_(p + Vector2(-r, -r * .24), Vector2(r * 2, r * .48), Color.WHITE, r * .23); K_(p + Vector2(-r * .24, -r), Vector2(r * .48, r * 2), Color.WHITE, r * .23)
			"kreuz": for w: float in [PI / 4, -PI / 4]: B.draw_set_transform(p, w); K_(Vector2(-r, -r * .26), Vector2(r * 2, r * .52), Color.WHITE, r * .25); B.draw_set_transform(Vector2.ZERO)
			"regler": for e: Array in [[-.7, .35], [0.0, -.4], [.7, .1]]: K_(p + Vector2(-r, e[0] * r - r * .1), Vector2(r * 2, r * .2), Color.WHITE, 6); kreis(p + Vector2(e[1] * r, e[0] * r), r * .29, Color.WHITE)
			"rechts", "links", "hoch", "runter": var d := Vector2.RIGHT.rotated({"rechts": 0.0, "links": PI, "hoch": -PI / 2, "runter": PI / 2}[n]); var u := d.orthogonal(); B.draw_colored_polygon(PackedVector2Array([p + d * r * .8, p - d * r * .55 + u * r * .85, p - d * r * .55 - u * r * .85]), Color.WHITE); B.draw_polyline(PackedVector2Array([p + d * r * .8, p - d * r * .55 + u * r * .85, p - d * r * .55 - u * r * .85, p + d * r * .8, p - d * r * .55 + u * r * .85]), Color.WHITE, r * .16, true)
			"ringdick": B.draw_arc(p, r * .8, 0, TAU, 80, Color.WHITE, r * .4, true)
			"ringduenn": B.draw_arc(p, r * .8, 0, TAU, 80, Color.WHITE, r * .2, true)
			"lachen": B.draw_arc(p - Vector2(0, r * .3), r * .8, .35, PI - .35, 30, Color.WHITE, r * .34, true); for s: float in [-1.0, 1.0]: kreis(p - Vector2(0, r * .3) + Vector2(cos(.35) * s, sin(.35)) * r * .8, r * .17, Color.WHITE)
			"helm": B.draw_colored_polygon(_bogen(p + Vector2(0, r * .3), r * .84, PI, TAU), GELB); K_(p + Vector2(-r, r * .2), Vector2(r * 2, r * .22), GELB, 6)
			"saugen":      # Trichter, in den Kugeln fallen
				_weiss(p, r, [-.86, -.1, .86, -.1, .3, .46, .3, .95, -.3, .95, -.3, .46])
				for e: Array in [[-.5, -.44, .17], [.08, -.72, .2], [.52, -.4, .14]]: kreis(p + Vector2(e[0], e[1]) * r, r * e[2], Color.WHITE)
			"hopp":
				_weiss(p, r, [0, -.9, .8, -.06, -.8, -.06]); K_(p + Vector2(-.27, -.12) * r, Vector2(.54, .52) * r, Color.WHITE, 3); K_(p + Vector2(-.62, .62) * r, Vector2(1.24, .24) * r, Color.WHITE, 7)
			"haken": B.draw_polyline(PackedVector2Array([p + Vector2(-.78, .06) * r, p + Vector2(-.22, .62) * r, p + Vector2(.8, -.58) * r]), Color.WHITE, r * .36, true); for u: Vector2 in [Vector2(-.78, .06), Vector2(-.22, .62), Vector2(.8, -.58)]: kreis(p + u * r, r * .18, Color.WHITE)
			"uhr": var ge := Nacht.TAG + Nacht.NACHT; var w := TAU * Nacht.TAG / ge; B.draw_arc(p, r * .82, -PI / 2, -PI / 2 + w, 60, GELB, 20, true); B.draw_arc(p, r * .82, -PI / 2 + w, PI * 1.5, 40, Color("4a4f8a"), 20, true)
			_:
				if n.begins_with("voll"): var k := int(n.substr(4)); B.draw_arc(p, r * .9, -PI / 2, -PI / 2 + TAU * k / 16.0, 40, Color.WHITE, r * .147, true)
				else: _funkbild(n, p, r)
func K_(p: Vector2, b: Vector2, c: Color, e: float) -> void: kasten(Rect2(p, b), c, int(e))
func _strich(m: Vector2, r: float, plus_: bool, c: Color) -> void: B.draw_line(m - Vector2(r, 0), m + Vector2(r, 0), c, r * .5, true); if plus_: B.draw_line(m - Vector2(0, r), m + Vector2(0, r), c, r * .5, true)
func _punkte(p: Vector2, r: float, L: Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in range(0, L.size(), 2): o.append(p + Vector2(L[i], L[i + 1]) * r)
	return o
func _zug(p: Vector2, r: float, L: Array, b: float) -> void: B.draw_polyline(_punkte(p, r, L), TIN, r * b, true)
func _weiss(p: Vector2, r: float, L: Array) -> void: B.draw_colored_polygon(_punkte(p, r, L), Color.WHITE)
func _flaeche(p: Vector2, r: float, L: Array, c := TIN) -> void: B.draw_colored_polygon(_punkte(p, r, L), c)
## Kleine Zeichen für jede Funktion der Pistole
func _funkbild(f: String, p: Vector2, r: float) -> void:
	var c := TIN; var K := func(x: float, y: float, b: float, h: float, e := 4) -> void: kasten(Rect2(p + Vector2(x, y) * r, Vector2(b, h) * r), c, e)
	match f:
		"strang": B.draw_polyline(_welle(p, r * .55), c, r * .22, true)
		"weg": _flaeche(p, r, [-.6, .6, -.18, -.6, .18, -.6, .6, .6]); for y: float in [.3, -.15, -.45]: B.draw_line(p + Vector2(0, y) * r, p + Vector2(0, y - .16) * r, HELL, r * .1)
		"zaun": K.call(-.65, 0.0, 1.3, .34); _zug(p, r, [-.7, .5, .7, .5], .12)
		"kuppel": B.draw_arc(p + Vector2(0, r * .35), r * .55, PI, TAU, 16, c, r * .22, true); _zug(p, r, [-.7, .38, .7, .38], .16)
		"kuppel_tuer": B.draw_colored_polygon(_bogen(p + Vector2(0, r * .45), r * .68, PI, TAU), c); B.draw_colored_polygon(_bogen(p + Vector2(0, r * .15), r * .22, PI, TAU), HELL); B.draw_rect(Rect2(p + Vector2(-.22, .14) * r, Vector2(.44, .33) * r), HELL)
		"haus": B.draw_colored_polygon(_bogen(p + Vector2(0, -r * .02), r * .72, PI, TAU), c); K.call(-.55, -.1, 1.1, .68, 2); B.draw_rect(Rect2(p + Vector2(-.16, .14) * r, Vector2(.32, .45) * r), HELL); for x: float in [-.36, .36]: kreis(p + Vector2(x, .16) * r, r * .1, HELL)
		"zelt": _flaeche(p, r, [-.7, .5, 0, -.68, .7, .5]); _flaeche(p, r, [-.2, .5, 0, .02, .2, .5], HELL)
		"schale": B.draw_colored_polygon(_bogen(p + Vector2(0, -r * .15), r * .66, 0, PI), c); B.draw_colored_polygon(_bogen(p + Vector2(0, -r * .16), r * .4, 0, PI), HELL)
		"kugel": kreis(p, r * .56, c); kreis(p + Vector2(-.2, -.2) * r, r * .13, HELL)
		"wand": K.call(-.55, -.4, 1.1, .8, 5)
		"bogenwand": B.draw_arc(p + Vector2(0, r * .45), r * .72, PI + .25, TAU - .25, 16, c, r * .3, true); kreis(p + Vector2(0, .4) * r, r * .13, c)
		"ring": B.draw_arc(p, r * .56, 0, TAU, 24, c, r * .2, true); kreis(p, r * .13, c)
		"zinnen": K.call(-.62, -.15, 1.24, .62, 3); for x: float in [-.44, 0, .44]: kreis(p + Vector2(x, -.26) * r, r * .2, c)
		"tor": B.draw_arc(p + Vector2(0, -r * .08), r * .46, PI, TAU, 16, c, r * .24, true); for x: float in [-.46, .46]: B.draw_line(p + Vector2(x, -.1) * r, p + Vector2(x, .6) * r, c, r * .24)
		"bruecke": B.draw_arc(p + Vector2(0, r * .75), r * .8, PI + .5, TAU - .5, 14, c, r * .22, true)
		"rampe": _flaeche(p, r, [-.68, .45, .62, -.4, .62, .45])
		"treppe": _zug(p, r, [-.65, .5, -.65, .2, -.22, .2, -.22, -.12, .2, -.12, .2, -.45, .65, -.45], .2)
		"platte": K.call(-.68, -.22, 1.36, .28, 6); K.call(-.4, .34, .8, .1, 2)
		"turm": K.call(-.28, -.6, .56, 1.2); K.call(-.42, -.66, .84, .24, 3)
		"wendel": _zug(p, r, [0, -.68, 0, .68], .14); for y: float in [-.4, 0, .4]: _zug(p, r, [-.5, y + .14, .5, y - .14], .16)
		"saeule": K.call(-.18, -.5, .36, 1.0, 2); for y: float in [-.66, .46]: K.call(-.42, y, .84, .2, 3)
		"pilz": B.draw_colored_polygon(_bogen(p + Vector2(0, r * .05), r * .66, PI, TAU), c); K.call(-.16, .0, .32, .62, 3)
		"kegel": _flaeche(p, r, [-.6, .5, 0, -.66, .6, .5])
		"roehre": B.draw_arc(p, r * .45, 0, TAU, 20, c, r * .24, true)
		"rutsche": _zug(p, r, [-.62, -.55, -.3, .1, .1, .42, .68, .46], .26); kreis(p + Vector2(.02, -.12) * r, r * .16, c)
		"tunnel": B.draw_colored_polygon(_bogen(p + Vector2(0, r * .45), r * .78, PI, TAU), c); B.draw_colored_polygon(_bogen(p + Vector2(0, r * .45), r * .4, PI, TAU), HELL)
		"graben": _zug(p, r, [-.75, -.2, -.4, -.2, -.28, .35, .28, .35, .4, -.2, .75, -.2], .2)
		"tuer": B.draw_colored_polygon(_bogen(p + Vector2(0, -r * .1), r * .5, PI, TAU), c); K.call(-.5, -.15, 1.0, .72, 2); B.draw_colored_polygon(_bogen(p + Vector2(0, -r * .02), r * .27, PI, TAU), HELL); B.draw_rect(Rect2(p + Vector2(-r * .27, -r * .04), Vector2(r * .54, r * .62)), HELL)
		"fenster": B.draw_arc(p, r * .5, 0, TAU, 22, c, r * .18, true); _zug(p, r, [-.5, 0, .5, 0], .12); _zug(p, r, [0, -.5, 0, .5], .12)
		"loch": K.call(-.6, -.5, 1.2, 1.0, 5); kreis(p + Vector2(.24, -.2) * r, r * .42, HELL)
		"kappen": K.call(-.5, .05, 1.0, .5, 3); _flaeche(p, r, [-.2, -.55, .2, -.55, 0, -.28]); for x: float in [-.55, -.1, .35]: _zug(p, r, [x, -.12, x + .22, -.12], .1)
		"glaetten": B.draw_polyline(_welle(p + Vector2(0, -r * .28), r * .5), c, r * .13, true); _zug(p, r, [-.6, .32, .6, .32], .24)
		"ebnen": _zug(p, r, [-.65, .4, .65, .4], .24); for x: float in [-.3, .3]: _zug(p, r, [x, -.6, x, -.1], .13); _flaeche(p, r, [x - .2, -.2, x + .2, -.2, x, .14])
		"heben": B.draw_colored_polygon(_bogen(p + Vector2(0, r * .6), r * .55, PI, TAU), c); _zug(p, r, [0, -.05, 0, -.4], .16); _flaeche(p, r, [-.26, -.34, .26, -.34, 0, -.74])
		"senken": _zug(p, r, [-.7, .1, -.42, .14, -.2, .5, .2, .5, .42, .14, .7, .1], .2); _zug(p, r, [0, -.72, 0, -.3], .16); _flaeche(p, r, [-.26, -.34, .26, -.34, 0, .06])
		"faerben": _flaeche(p, r, [0, -.72, .34, -.12, -.34, -.12]); kreis(p + Vector2(0, .12) * r, r * .42, c); kreis(p + Vector2(0, .12) * r, r * .28, HELL)      # die Farbe des Stoffs malt die Anzeige darüber
		"versetzen": for i in 4: var d := Vector2.UP.rotated(i * PI / 2); var q := d.orthogonal(); B.draw_line(p, p + d * r * .5, c, r * .16); B.draw_colored_polygon(PackedVector2Array([p + d * r * .78, p + (d * .44 + q * .22) * r, p + (d * .44 - q * .22) * r]), c)
		"kopieren": kasten(Rect2(p + Vector2(-r * .55, -r * .55), Vector2(r * .75, r * .75)), Color(c, .45), 5); K.call(-.2, -.2, .75, .75, 5)
		"stempel": K.call(-.55, -.5, 1.1, 1.0, 6); _strich(p, r * .3, true, HELL)
		"fahrzeug": K.call(-.6, -.3, 1.2, .5, 6); K.call(-.32, -.58, .64, .5, 5); for s: float in [-.34, .34]: kreis(p + Vector2(r * s, r * .3), r * .24, c); kreis(p + Vector2(r * s, r * .3), r * .1, HELL)
		"moebel": K.call(-.4, -.05, .8, .25); K.call(-.42, -.55, .24, .7); for s: float in [-.3, .3]: B.draw_line(p + Vector2(r * s, r * .1), p + Vector2(r * s, r * .55), c, r * .13, true)
		"mo_bett": K.call(-.7, .0, 1.4, .3, 5); K.call(-.7, -.4, .16, .9, 3); K.call(.56, -.1, .14, .6, 3); K.call(-.46, -.24, .4, .2, 5)
		"mo_tisch": K.call(-.66, -.3, 1.32, .2, 4); for s: float in [-.5, .36]: K.call(s, -.2, .14, .72, 2)
		"mo_hocker": K.call(-.42, -.22, .84, .24, 6); for s: float in [-.34, .2]: K.call(s, -.1, .14, .6, 2)
		"mo_lampe": _flaeche(p, r, [-.42, -.08, -.22, -.62, .22, -.62, .42, -.08]); K.call(-.06, -.08, .12, .6, 2); K.call(-.28, .46, .56, .14, 3)
		"mo_blume": _flaeche(p, r, [-.3, .14, .3, .14, .2, .6, -.2, .6]); for q: Vector2 in [Vector2(-.26, -.2), Vector2(.26, -.2), Vector2(0, -.46)]: kreis(p + q * r, r * .22, c)
		"mo_regal": K.call(-.5, -.62, .12, 1.24, 2); K.call(.38, -.62, .12, 1.24, 2); for y: float in [-.62, -.1, .44]: K.call(-.5, y, 1.0, .13, 2); K.call(-.24, -.38, .16, .28, 2); K.call(.04, .12, .24, .32, 2)
		"mo_teppich": _flaeche(p, r, [-.4, -.3, .4, -.3, .7, .36, -.7, .36]); _zug(p, r, [-.28, -.1, .28, -.1], .08)
		"mo_tuer": kreis(p, r * .62, c); kreis(p, r * .44, HELL); kreis(p + Vector2(.22, 0) * r, r * .1, c)
		"mo_fahne": K.call(-.42, -.66, .12, 1.32, 2); _flaeche(p, r, [-.3, -.62, .58, -.36, -.3, -.04])
		"mo_tor": B.draw_arc(p + Vector2(0, r * .1), r * .56, PI, TAU, 18, c, r * .18, true); for x: float in [-.56, .56]: _zug(p, r, [x, .08, x, .6], .18)
		"mo_topf": K.call(-.5, -.12, 1.0, .62, 8); K.call(-.62, -.26, 1.24, .18, 4); for x: float in [-.2, .1, .3]: kreis(p + Vector2(x, -.46 - absf(x) * .3) * r, r * .1, c)
func _welle(p: Vector2, r: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in 13: o.append(p + Vector2(lerpf(-r, r, i / 12.0), sin(i * .52) * r * .6))
	return o
func _bogen(m: Vector2, r: float, a: float, b: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in 13: var k := lerpf(a, b, i / 12.0); o.append(m + Vector2(cos(k), sin(k)) * r)
	return o
func kasten(r: Rect2, c: Color, rad := 18) -> void:
	var e := minf(rad, minf(r.size.x, r.size.y) / 2); if e <= 0: return
	var X := [r.position.x, r.position.x + e, r.end.x - e, r.end.x]; var Y := [r.position.y, r.position.y + e, r.end.y - e, r.end.y]
	for ij in 9:
		var i := ij % 3; var j := ij / 3; var q := Rect2(X[i], Y[j], X[i + 1] - X[i], Y[j + 1] - Y[j])
		if q.size.x > 0 and q.size.y > 0: B.draw_texture_rect_region(_scheibe, q, Rect2(2 if i == 0 else 128 if i == 2 else 120, 2 if j == 0 else 128 if j == 2 else 120, 126 if i != 1 else 8, 126 if j != 1 else 8), c)
func kreis(p: Vector2, r: float, c: Color) -> void: r *= 128.0 / 126.0; B.draw_texture_rect(_scheibe, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, c)
func _ton(m: Vector2, an: bool) -> void:
	B.draw_colored_polygon(PackedVector2Array([m + Vector2(-9, -4), m + Vector2(-5, -4), m + Vector2(1, -9), m + Vector2(1, 9), m + Vector2(-5, 4), m + Vector2(-9, 4)]), Color.WHITE)
	if an: B.draw_arc(m + Vector2(2, 0), 6, -.9, .9, 8, Color.WHITE, 2.4, true)
	else: B.draw_line(m + Vector2(4, -4), m + Vector2(11, 4), KOR, 3, true); B.draw_line(m + Vector2(11, -4), m + Vector2(4, 4), KOR, 3, true)
func _stern(p: Vector2, r: float, c: Color) -> void:
	var o := PackedVector2Array()
	for i in 10: var w := -PI / 2 + i * PI / 5; o.append(p + Vector2(cos(w), sin(w)) * (r if i % 2 == 0 else r * .5))
	B.draw_colored_polygon(o, c); o.append(o[0]); B.draw_polyline(o, c, 2.5, true)
func _mach_scheibe() -> void:
	var m := Image.create_empty(256, 256, false, Image.FORMAT_RGBA8); m.fill(Color(1, 1, 1, 0))
	for y in 256:
		var h := 126.0 * 126.0 - (y - 127.5) * (y - 127.5); if h < 0: continue
		var w := sqrt(h); m.fill_rect(Rect2i(ceili(127.5 - w) + 2, y, maxi(0, int(w * 2) - 4), 1), Color.WHITE)
		for x in range(maxi(0, int(127.5 - w) - 14), 128):
			var a := clampf(126.5 - Vector2(x - 127.5, y - 127.5).length(), 0, 1)
			if a > 0 and a < 1 or x < ceili(127.5 - w) + 3: m.set_pixel(x, y, Color(1, 1, 1, a)); m.set_pixel(255 - x, y, Color(1, 1, 1, a))
	m.generate_mipmaps(); _scheibe = ImageTexture.create_from_image(m)
