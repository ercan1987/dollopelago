class_name Pult
extends RefCounted
## Die Anzeige am Handy: wenig, groß und unter den Daumen. Rechts Bauen, Saugen, Hopp, Zurück. Unten der Gürtel mit den Lieblingswerkzeugen.
## Alles andere liegt in der Werkzeugkiste
const KISTE := [
	["Häuser", ["kuppel", "kuppel_tuer", "haus", "zelt", "turm", "wendel", "saeule", "pilz", "kegel", "schale", "kugel", "platte"]],
	["Wände", ["wand", "bogenwand", "ring", "zinnen", "tor", "zaun", "weg", "bruecke", "rampe", "treppe", "roehre", "rutsche"]],
	["Formen", ["strang", "glaetten", "ebnen", "heben", "senken", "faerben", "tuer", "fenster", "loch", "kappen", "tunnel", "graben"]],
	["Dinge", ["versetzen", "kopieren", "stempel", "fahrzeug", "moebel"]],
	["Stoffe", []]]
const GURT := ["strang", "kuppel_tuer", "wand", "treppe", "tuer"]
const HELL := Color("fff6ec")
const TIN := Color("2b2640")
const KOR := Color("ff7a5c")
const GELB := Color("ffc53d")
const TUE := Color("2fa9a0")
var h: Hud
var g: Spiel
var frei := Rect2()                # hier stehen keine Knöpfe: Platz für Sprechblasen und Pfeile
var auf_t := 0.0                   # so lange bleibt die Auftragskarte aufgeklappt
var _alt := ""
var seite := 0                     # offene Seite der Kiste
var _takt := {}                    # wann ein Werkzeug zuletzt in der Hand war
var _nr := 0
var _platz := 5

func e(dx: float, dy: float, a: Rect2) -> Vector2:
	return Vector2(a.end.x - dx if not g.einst.links else a.position.x + dx, a.end.y - dy)
func innen(d: float) -> Rect2:
	var r := frei.grow(-d)
	return Rect2(r.position, r.size.max(Vector2.ONE))
func schritt(dt: float) -> void:
	auf_t -= dt
	var x := g.texte()
	if x.t != _alt:
		_alt = x.t
		auf_t = 9.0
	merke(g.fo.form())
## Der Gürtel merkt sich, was man benutzt: Neues ersetzt das am längsten Unbenutzte
func gurt() -> Array:
	if not g.einst.has("gurt"): g.einst.gurt = GURT.duplicate()
	return g.einst.gurt
func merke(f: String) -> void:
	var L := gurt()
	var sicht := L.slice(0, _platz)
	if not f in sicht:
		var alt := 0
		for i in sicht.size(): if _takt.get(L[i], -1) < _takt.get(L[alt], -1): alt = i
		if f in L: L[L.find(f)] = L[alt]
		L[alt] = f
	if _takt.get(f, -1) != _nr:
		_nr += 1
		_takt[f] = _nr
func schluessel() -> Array:
	return [auf_t > 0, h.funk_t < 7.0, g.hd.tritt, g.fo.fest.size(), int(g.fo.plan.get("k", 0)) if g.fo.fest else 0, g.fo.ok, _platz, g.fo.last.is_empty()]

# ---------- Ruhige Schicht ----------
func ruhig(a: Rect2, hoch: bool, x: Dictionary) -> void:
	_menue(a)
	_karte(a, x, hoch)
	_chip(a, hoch)
	var oben := h._kart + 8
	if hoch and h._kl.size.x: oben = h._kl.end.y
	var unten := a.end.y - 70
	if g.sp.faehrt: _pedale(a)
	elif g.fo.fest: unten = _einstellen(a, hoch)
	else:
		_knoepfe(a)
		unten = _guertel(a, hoch)
	_anlass(a, hoch, unten)
	frei = Rect2(a.position.x + 10, oben + 6, a.size.x - 20, maxf(60, unten - oben - 60))
	if not hoch:      # neben der Knopfsäule bleibt es auch frei
		frei.size.x -= 92
		if g.einst.links: frei.position.x += 92
func _rund(n: String, p: Vector2, r: float, c: Color, bild: String, wort: String, an: bool, tint := Color.WHITE) -> void:
	h._kn[n] = Rect2(p - Vector2.ONE * (r + 9), Vector2.ONE * (r + 9) * 2)
	h.kreis(p + Vector2(0, 3), r + 3, TIN)
	h.kreis(p, r + 3, TIN)
	h.kreis(p, r * (.9 if an else 1.0), c)
	h.zei(bild, p - Vector2(0, r * .17 if wort else 0.0), r * (.6 if wort else .66), tint)
	if wort: h.tx(h.text, p + Vector2(-r, r * .74), wort, int(clampf(r * .33, 12, 16)), TIN if c != TUE else HELL, HORIZONTAL_ALIGNMENT_CENTER, r * 2)
func _knoepfe(a: Rect2) -> void:
	var k := h.gr()
	var f: String = g.fo.form()
	var w: String = {"strang": "Sprühen", "weg": "Ziehen", "zaun": "Ziehen", "moebel": "Stellen", "stempel": "Stellen", "kopieren": "Kopie", "fahrzeug": "Räder", "tuer": "Schnitt", "fenster": "Schnitt", "loch": "Schnitt", "kappen": "Schnitt", "tunnel": "Bohren", "graben": "Graben"}.get(f, "Kneten" if g.fo.art() == Former.PINSEL else "Bauen")
	if f == "versetzen": w = "Ablegen" if g.fo.last else "Nehmen"
	if g.nacht_.visier: w = "Sprühen"
	var p := e(66 * k, 68 * k, a)
	var r := 46 * k
	_rund("spr", p, r, Color(Welt.FARBE[g.mat]), "voll16", w, g.spruehen, Color(1, 1, 1, 0))
	h.kreis(p - Vector2(0, r * .17), r * .58, HELL)
	h._fb(f, p - Vector2(0, r * .17), r * .5)
	_rund("sau", e(166 * k, 50 * k, a), 37 * k, KOR, "saugen" if g.fo.last.is_empty() else "zurueck", "Saugen" if g.fo.last.is_empty() else "Zurück", g.saugen, TIN)
	_rund("hopp", e(52 * k, 170 * k, a), 31 * k, HELL, "hopp", "Hopp", false, TIN)
	if g.w.rueck.size(): _rund("zurueck", e(140 * k, 132 * k, a), 22 * k, Color(TIN, .8), "zurueck", "", false, HELL)
func _pedale(a: Rect2) -> void:
	var k := h.gr()
	_rund("gas", e(66 * k, 74 * k, a), 48 * k, TUE, "hoch", "Gas", g.hd.tritt > 0, HELL)
	_rund("brems", e(172 * k, 52 * k, a), 38 * k, KOR, "runter", "Bremse", g.hd.tritt < 0, TIN)
	_rund("hopp", e(52 * k, 180 * k, a), 31 * k, HELL, "hopp", "Hopp" if g.sp.faehrt.art == "flitzer" else "Hupe", false, TIN)
## Raum in der Mitte unten: im Querformat zwischen Stick und Knöpfen, im Hochformat die ganze Breite darüber
func _mitte(a: Rect2, hoch: bool) -> Vector2:
	if hoch: return Vector2(a.position.x + 8, a.end.x - 8)
	var li := 150.0
	var re := 216.0 * h.gr()
	return Vector2(a.position.x + li, a.end.x - re) if not g.einst.links else Vector2(a.position.x + re, a.end.x - li)
func _guertel(a: Rect2, hoch: bool) -> float:
	var m := _mitte(a, hoch)
	var L := gurt()
	var n := clampi(int((m.y - m.x) / 54) - 2, 2, L.size())
	_platz = n
	var s := minf(60, (m.y - m.x) / (n + 2))
	var r := minf(25, s * .44)
	var y := a.end.y - (44.0 if not hoch else 246.0 * h.gr())
	var x0 := (m.x + m.y) / 2 - (n + 1) * s / 2
	var jetzt: String = g.fo.form()
	for i in n:
		var p := Vector2(x0 + i * s, y)
		var an: bool = L[i] == jetzt
		h._kn["gu%d" % i] = Rect2(p - Vector2(s / 2, 31), Vector2(s, 62))
		h.kreis(p, r + (5.0 if an else 2.0), TIN)
		h.kreis(p, r + (3.0 if an else 0.0), GELB if an else HELL)
		h._fb(L[i], p, r)
	var p := Vector2(x0 + n * s, y)
	h._kn["kiste"] = Rect2(p - Vector2(s / 2, 31), Vector2(s, 62))
	h.kreis(p, r + 2, TIN)
	h.zei("kiste", p, r * .66, HELL)
	p.x += s
	h._kn["stoffe"] = Rect2(p - Vector2(s / 2, 31), Vector2(s, 62))
	h.kreis(p, r + 2, TIN)
	h._stoff(p, r - 5, g.mat)
	var fu := minf(1, g.lager.get(g.mat, 0) / float(g.tank())) if not Spiel.werk else 1.0
	if fu > .03: h.zei("voll%d" % ceili(fu * 16), p, r / .92, GELB if fu >= 1 else TUE)
	if not Spiel.werk:
		var t := str(g.lager.get(g.mat, 0))
		h.rand(h.text, p + Vector2(-30, r + 11), t, HORIZONTAL_ALIGNMENT_CENTER, 60, 13, 5, TIN)
		h.tx(h.text, p + Vector2(-30, r + 11), t, 13, HELL, HORIZONTAL_ALIGNMENT_CENTER, 60)
	var oben := y - r - 8
	# Werkzeuge ohne Einstellen danach bekommen ihre Größe hier
	var f: String = g.fo.form()
	var t := ""
	var pf := "minus"
	if f == "moebel":
		t = Moebel.ARTEN[g.moebel_i][1]
		pf = "links"
	elif f == "stempel" and g.vorlagen.size() > 1:
		t = "Kopie %d von %d" % [clampi(g.vorlage_i, 1, g.vorlagen.size()), g.vorlagen.size()]
		pf = "links"
	elif g.fo.art() in [Former.MALEN, Former.PINSEL] or not g.fo.fein and g.fo.hauptmasz() != "": t = "%s  %s" % [g.fo.name_(), g.fo.vorgabe()]
	if t != "" and g.viele() and (pf == "links" or h.funk_t < 7.0):      # die Größe nur nach dem Wählen, noch mal antippen zeigt sie wieder
		var b := h.breit(h.text, t, 15) + 112
		var q := Rect2((m.x + m.y) / 2 - b / 2, oben - 42, b, 40)
		h.kasten(q, Color(TIN, .85), 20)
		h.tx(h.text, q.position + Vector2(0, 26), t, 15, HELL, HORIZONTAL_ALIGNMENT_CENTER, b)
		_schritt(q, "mo", pf)
		oben -= 46
	return oben
## Minus und Plus an den Enden eines Kastens
func _schritt(q: Rect2, n: String, bild: String, k := "") -> void:
	for d: float in [-1.0, 1.0]:
		var m := q.get_center() + Vector2(d * (q.size.x / 2 - q.size.y / 2), 0)
		h._kn[n + ("-" if d < 0 else "+") + k] = Rect2(m - Vector2(q.size.y / 2 + 4, q.size.y / 2 + 5), Vector2(q.size.y + 12, q.size.y + 10))
		h.kreis(m, q.size.y / 2 - 4, HELL)
		h.zei(({"minus": "plus", "links": "rechts"}[bild]) if d > 0 else bild, m, 8, TIN)
## Das Stück steht zur Einstellung: großer Haken, Weg, und nur die Regler, die Finger nicht können
func _einstellen(a: Rect2, hoch: bool) -> float:
	var k := h.gr()
	var p := e(68 * k, 72 * k, a)
	_rund("spr", p, 50 * k, TUE if g.fo.ok else Color("9a93a8"), "haken", "Fertig", g.spruehen, HELL)
	_rund("sau", e(172 * k, 50 * k, a), 37 * k, KOR, "kreuz", "Weg", g.saugen, TIN)
	_rund("hopp", e(52 * k, 180 * k, a), 31 * k, HELL, "hopp", "Hopp", false, TIN)
	var m := _mitte(a, hoch)
	var L := g.fo.regler().filter(func(r: String) -> bool: return not r in ["x", "z"])
	var sp := 2 if hoch or (m.y - m.x) / L.size() < 112 else L.size()
	var ze := ceili(L.size() / float(sp))
	var w := minf(172, (m.y - m.x) / sp)
	var y0 := a.end.y - 8 - ze * 50 if not hoch else a.end.y - 222 * k - ze * 50
	for i in L.size():
		var q := Rect2((m.x + m.y) / 2 - sp * w / 2 + (i % sp) * w + 3, y0 + (i / sp) * 50 + 3, w - 6, 44)
		h.kasten(q, Color(TIN, .85), 22)
		h.tx(h.text, q.position + Vector2(0, 27), Former.REGLER[L[i]], 14, HELL, HORIZONTAL_ALIGNMENT_CENTER, q.size.x)
		_schritt(q, "fe", "minus", L[i])
	return y0
func _anlass(a: Rect2, hoch: bool, unten: float) -> void:
	var L := []
	if g._nah: L.append(["misch", "Mischen", GELB])
	if g.sp.faehrt: L.append(["steig", "Aussteigen", HELL])
	elif g._nah_f: L.append(["steig", "Einsteigen", Color("9fe0c8")])
	if L.is_empty() or g.fo.fest: return
	var m := _mitte(a, hoch)
	var b := -8.0
	for q: Array in L: b += h.breit(h.fett, q[1], 18) + 44
	var x := (m.x + m.y) / 2 - b / 2
	var y := unten - 54 if not g.sp.faehrt else a.end.y - (56.0 if not hoch else 260.0)
	for q: Array in L:
		var w := h.breit(h.fett, q[1], 18) + 36
		h._knopf(q[0], Rect2(x, y, w, 46), q[1], q[2], 18)
		x += w + 8
func _menue(a: Rect2) -> void:
	var m := Vector2(a.end.x - 30, a.position.y + 30)
	h._kn["buch"] = Rect2(m - Vector2.ONE * 29, Vector2.ONE * 58)
	h.kreis(m, 22, Color(TIN, .8))
	for y: float in [-7.0, 0.0, 7.0]: h.kasten(Rect2(m + Vector2(-10, y - 1.7), Vector2(20, 3.4)), HELL, 2)
## Auftrag: schmal, nach einer Änderung oder beim Antippen ein paar Sekunden ausführlich
func _karte(a: Rect2, x: Dictionary, hoch: bool) -> void:
	if g.rennen.an:
		h._kart = 8.0
		return
	var b := a.size.x - 76 if hoch else minf(a.size.x * .5, 420)
	var offen := auf_t > 0
	var z := 16
	var bt := b - 62
	var h1 := h.text.get_multiline_string_size(x.t, HORIZONTAL_ALIGNMENT_LEFT, bt, z).y
	if not offen:
		var kurz := h.breit(h.text, x.t, 15)
		z = 15
		if kurz > bt:
			z = 14
			h1 = h.text.get_multiline_string_size(x.t, HORIZONTAL_ALIGNMENT_LEFT, bt, z).y
		else:
			b = kurz + 64
			h1 = h.text.get_height(z)
	var h2 := h.text.get_multiline_string_size(x.tipp, HORIZONTAL_ALIGNMENT_LEFT, bt, 14).y if offen and x.tipp != "" else 0.0
	var ho := maxf(42, h1 + h2 + 18 + (9 if x.k >= 0 and offen else 0))
	var p := a.position + Vector2(8, 8)
	h._kart = ho + 8
	h._kn["karte"] = Rect2(p, Vector2(b, ho))
	h.kasten(Rect2(p + Vector2(0, 3), Vector2(b, ho)), Color(TIN, .5), 21)
	h.kasten(Rect2(p, Vector2(b, ho)), HELL, 21)
	h._kopf(p + Vector2(25, minf(ho / 2, 30)), x.wer, .72)
	h._zi.draw_multiline_string(h.text, p + Vector2(50, (ho - h1 - h2 - (9 if x.k >= 0 and offen else 0)) / 2 + h.text.get_ascent(z)), x.t, HORIZONTAL_ALIGNMENT_LEFT, bt, z, -1, TIN)
	if h2 > 0: h._zi.draw_multiline_string(h.text, p + Vector2(50, 9 + h1 + h.text.get_ascent(14)), x.tipp, HORIZONTAL_ALIGNMENT_LEFT, bt, 14, -1, Color("8a5f6e"))
	if x.k >= 0:
		var q := Rect2(p + Vector2(50, ho - 12), Vector2(b - 68, 6)) if offen else Rect2(p + Vector2(16, ho - 5), Vector2(b - 32, 4))
		h.kasten(q, Color(TIN, .14), 3)
		if x.k > .02: h.kasten(Rect2(q.position, Vector2(maxf(6, q.size.x * x.k), q.size.y)), TUE, 3)
## Tageszeit, Urklecks und Murmeln, klein
func _chip(a: Rect2, hoch: bool) -> void:
	var n := g.nacht_
	h._kl = Rect2()
	if not n.visible or not g.au.vorbei(1) or g.rennen.an: return
	var b := 134.0 + n.ecken * 12
	var p := Vector2(a.end.x - 62 - b, a.position.y + 12) if not hoch else a.position + Vector2(8, h._kart + 8)
	h._kl = Rect2(p, Vector2(b, 36))
	h.kasten(Rect2(p + Vector2(0, 3), h._kl.size), Color(TIN, .5), 18)
	h.kasten(h._kl, HELL, 18)
	var m := p + Vector2(19, 18)
	var u := g.tageszeit / (Nacht.TAG + Nacht.NACHT)
	var w := -PI / 2 + TAU * u
	h.zei("uhr", m, 12.6)
	h.kreis(m + Vector2(cos(w), sin(w)) * 10.4, 4, KOR if n.warnt() or n.laeuft else TIN)
	if n.warnt(): h.tx(h.text, m + Vector2(-10, 5), str(int(n.bis())), 12, KOR, HORIZONTAL_ALIGNMENT_CENTER, 20)
	var q := p + Vector2(56, 18)
	if n.eckig: h._zi.draw_rect(Rect2(q - Vector2(11, 11), Vector2(22, 22)), Color("8d92ac"))
	else: h.kreis(q, 12, Color("ffb02e"))
	for s: float in [-4.0, 4.0]: h.kreis(q + Vector2(s, -1), 1.8, TIN)
	h.zei("lachen", q + Vector2(0, 5), 4.4, TIN)
	var k: float = n.leben / Nacht.LEBEN[n.stufe] if n.laeuft else 1.0 if n.stufe >= 4 else float(n.satt) / n.braucht()
	if k > .03: h.zei("voll%d" % ceili(clampf(k, 0, 1) * 16), q, 15.6 / .9, KOR if n.laeuft else TUE)
	var mm := p + Vector2(92, 18)
	h.kreis(mm, 8, Color("8f7fe0"))
	h.kreis(mm + Vector2(2, 2), 3.4, Color("7ef0c8"))
	h.kreis(mm + Vector2(-3, -3), 2.2, Color.WHITE)
	h.tx(h.fett, mm + Vector2(12, 6), str(n.murmeln), 16, TIN)
	for i in n.ecken: h._zi.draw_rect(Rect2(p + Vector2(126 + i * 12, 13), Vector2(9, 9)), Color("e23b2e"))

# ---------- Jedes Bild ----------
func lebendig(a: Rect2) -> void:
	# Stick: ruht unten, springt unter den Daumen
	var an := g.hd.hat("stick")
	var o := g.stick_o if an else Vector2(a.position.x + 78 if not g.einst.links else a.end.x - 78, a.end.y - 80)
	h.kreis(o, Hand.RADIUS, Color(TIN, .34 if an else .22))
	h.zei("ringduenn", o, Hand.RADIUS / .8 * .9, Color(HELL, .75 if an else .5))
	h.kreis(o + Vector2(g.stick.x, -g.stick.y) * 34, 25, Color(HELL, .95 if an else .75))
	var L := g.hd.griffe_da()
	for q: Array in L:
		var zieht: bool = g.hd.finger("stueck").get("griff", {}).get("teil", "") == q[0]
		var r := (24.0 if q[0] == "m" else 19.0) * (1.15 if zieht else 1.0)
		h.kreis(q[1], r + 3, TIN)
		h.kreis(q[1], r, GELB if zieht else HELL)
		if q[0] == "m": h.zei("versetzen", q[1], r * .9)
		else: h.kreis(q[1], 6, TIN)
	var wart := g.hd.finger("blick")
	if wart and not wart.zog and wart.t > .14 and g.fo.fest.is_empty(): h.zei("voll%d" % clampi(ceili((wart.t - .14) / (Hand.LANG - .14) * 16), 1, 16), wart.p, 58, HELL)
	if g.hd.hat("halt"):      # wo der Finger liegt, sieht man sonst nichts
		var p: Vector2 = g.hd.finger("halt").p
		h.zei("ringduenn", p, 58 + sin(g.t * 14) * 3, Color(KOR if g.saugen else HELL, .9))
## Mitte des Zeichens, unter dem steht, was entsteht
func kreuz() -> Vector2:
	if g.fo.fest:
		for q: Array in g.hd.griffe_da(): if q[0] == "m": return q[1] + Vector2(0, 6 if q[1].y < frei.end.y - 30 else -88)
	if g.hd.zeig != null: return g.hd.zeig + Vector2(0, -112)
	return h.size / 2

# ---------- Werkzeugkiste ----------
func auf(s := -1) -> void:
	if s >= 0: seite = s
	else:
		for i in 4: if g.fo.form() in KISTE[i][1]: seite = i
	g.hd.los()
	g.stand = "kiste"
	Sfx.play("tuer")
func zu() -> void:
	g.stand = "spiel"
	Sfx.play("klick")
func kiste(a: Rect2, hoch: bool) -> void:
	h._zi.draw_rect(Rect2(Vector2.ZERO, h.size), Color(TIN, .5))
	h._kn["zu"] = Rect2(Vector2.ZERO, h.size)
	var b := minf(a.size.x - 12, 760)
	var ho := minf(a.size.y - 12, 356.0 if not hoch else 560.0)
	var r := Rect2(a.get_center().x - b / 2, a.end.y - ho - 6 if hoch else a.get_center().y - ho / 2, b, ho)
	h._kn["kasten"] = r
	h.kasten(Rect2(r.position + Vector2(0, 5), r.size), TIN, 28)
	h.kasten(r, HELL, 28)
	var tb := (b - 20 - (0.0 if hoch else 56.0)) / 5
	for i in 5:
		var q := Rect2(r.position.x + 10 + i * tb, r.position.y + 9, tb - 5, 46)
		h._kn["ks%d" % i] = q
		h.kasten(q, TIN if seite == i else Color(TIN, .1), 23)
		h.tx(h.text, q.position + Vector2(0, 29), KISTE[i][0], 16 if tb > 80 else 14, HELL if seite == i else TIN, HORIZONTAL_ALIGNMENT_CENTER, q.size.x)
	if not hoch:
		var c := Vector2(r.end.x - 32, r.position.y + 32)
		h._kn["zu2"] = Rect2(c - Vector2.ONE * 27, Vector2.ONE * 54)
		h.kreis(c, 18, TIN)
		h.zei("kreuz", c, 9, HELL)
	var feld := Rect2(r.position + Vector2(8, 62), r.size - Vector2(16, 70))
	if seite == 4: _stoffe(feld, hoch)
	else:
		var L: Array = KISTE[seite][1]
		var gross := L.size() < 6      # viel Platz: gleich dazuschreiben, wie es geht
		var sp := 3 if hoch else 6
		var ze := 4 if hoch else 2
		if gross:
			sp = 1 if hoch else L.size()
			ze = L.size() if hoch else 1
		var w := feld.size.x / sp
		var hh := feld.size.y / ze
		for i in L.size():
			var f: String = L[i]
			var da := _da(f)
			var q := Rect2(feld.position + Vector2((i % sp) * w + 4, (i / sp) * hh + 4), Vector2(w - 8, hh - 8))
			var jetzt: bool = g.fo.form() == f
			if da: h._kn["kw" + f] = q
			h.kasten(q, GELB if jetzt else Color(TIN, .07), 20)
			var rr := minf(34, minf(q.size.x * .3, q.size.y * .32))
			var m := q.position + Vector2(q.size.x / 2, q.size.y / 2 - 11)
			if gross:
				m = q.position + (Vector2(52, q.size.y / 2) if hoch else Vector2(q.size.x / 2, 62))
				var wo := Rect2(q.position + Vector2(100, 0), q.size - Vector2(108, 0)) if hoch else Rect2(q.position + Vector2(6, 108), q.size - Vector2(12, 108))
				var al := HORIZONTAL_ALIGNMENT_LEFT if hoch else HORIZONTAL_ALIGNMENT_CENTER
				h.tx(h.text, wo.position + Vector2(0, q.size.y / 2 - 6 if hoch else 18), Former.FUNK[f][0], 17, TIN, al, wo.size.x)
				h._zi.draw_multiline_string(h.text, wo.position + Vector2(0, q.size.y / 2 + 15 if hoch else 42), g.fo.info_hand(f), al, wo.size.x, 14, 4, Color("8a5f6e"))
				h.kreis(m, rr + 2, TIN)
				h.kreis(m, rr, HELL)
				h._fb(f, m, rr)
				continue
			h.kreis(m, rr + 2, TIN if da else Color(TIN, .25))
			h.kreis(m, rr, HELL)
			h._fb(f, m, rr)
			var na: String = Former.FUNK[f][0]
			var z := 15
			while h.breit(h.text, na, z) > q.size.x - 6 and z > 11: z -= 1
			h.tx(h.text, Vector2(q.position.x, q.end.y - 9), na, z, TIN if da else Color(TIN, .4), HORIZONTAL_ALIGNMENT_CENTER, q.size.x)
func _da(f: String) -> bool:
	for i in Former.WAFFEN.size(): if f in Former.WAFFEN[i][2]: return g.form_da(i)
	return false
func _stoffe(feld: Rect2, hoch: bool) -> void:
	var L := g.vorrat()
	var sp := 3 if hoch else 5
	while ceili(L.size() / float(sp)) * (64 if hoch else 56) > feld.size.y and sp < 9: sp += 1
	var ze := maxi(ceili(L.size() / float(sp)), 3 if hoch else 2)
	var w := feld.size.x / sp
	var hh := minf(feld.size.y / ze, 130)
	for i in L.size():
		var m: int = L[i]
		var q := Rect2(feld.position + Vector2((i % sp) * w + 4, (i / sp) * hh + 4), Vector2(w - 8, hh - 8))
		h._kn["kt%d" % m] = q
		h.kasten(q, GELB if m == g.mat else Color(TIN, .07), 20)
		var rr := minf(26, q.size.y * .27)
		h._stoff(q.position + Vector2(q.size.x / 2, 9 + rr), rr, m)
		var na: String = Welt.NAME[m]
		var z := 15
		while h.breit(h.text, na, z) > q.size.x - 6 and z > 10: z -= 1
		h.tx(h.text, Vector2(q.position.x, q.end.y - (24 if q.size.y > 80 and not Spiel.werk else 9)), na, z, TIN, HORIZONTAL_ALIGNMENT_CENTER, q.size.x)
		if q.size.y > 80 and not Spiel.werk: h.tx(h.text, Vector2(q.position.x, q.end.y - 8), str(g.lager.get(m, 0)), 13, Color("8a5f6e"), HORIZONTAL_ALIGNMENT_CENTER, q.size.x)
## Knöpfe, die es nur hier gibt. Rückgabe: war es einer?
func tippe(n: String) -> bool:
	match n:
		"karte": auf_t = 0.0 if auf_t > 0 else 7.0
		"kiste": auf()
		"stoffe": auf(4)
		"zu", "zu2":
			if g.stand != "kiste": return false
			zu()
		"kasten": pass
		"los":
			g.einst.lern = true
			g.stand = "spiel"
			g.sich = maxf(g.sich, 17)
			Sfx.play("klick")
		"e_lern":
			g.stand = "lern"
			Sfx.play("klick")
		_:
			if n.begins_with("gu"): _nimm(gurt()[int(n.substr(2))])
			elif n.begins_with("ks"):
				seite = int(n.substr(2))
				Sfx.play("klick")
			elif n.begins_with("kw"):
				zu()
				_nimm(n.substr(2))
			elif n.begins_with("kt"):
				g.mat = int(n.substr(2))
				zu()
				h.sage("%s: %s" % [Welt.NAME[g.mat], g.kann_text(g.mat)])
			else: return false
	return true
func _nimm(f: String) -> void:
	g.werkzeug(f)
	merke(f)
	Sfx.play("klick")
	h.sage("%s: %s" % [g.fo.name_(), g.fo.info_()])

# ---------- Einführung ----------
const LERN := [["Laufen", "Linker Daumen"], ["Umsehen", "Rechts wischen"], ["Bauen", "Antippen, schieben, Fertig"], ["Saugen", "Finger liegen lassen oder Saugen halten"]]
func lern(a: Rect2, hoch: bool) -> void:
	h._zi.draw_rect(Rect2(Vector2.ZERO, h.size), Color(TIN, .62))
	var b := minf(a.size.x - 16, 720)
	var ho := minf(a.size.y - 14, 356.0 if not hoch else 620.0)
	var r := Rect2(a.get_center() - Vector2(b, ho) / 2, Vector2(b, ho))
	h.kasten(Rect2(r.position + Vector2(0, 5), r.size), TIN, 30)
	h.kasten(r, HELL, 30)
	h.tx(h.fett, r.position + Vector2(0, 38), "So spielst du", 25, KOR, HORIZONTAL_ALIGNMENT_CENTER, b)
	var sp := 2 if hoch else 4
	var ze := 2 if hoch else 1
	var w := (b - 20) / sp
	var hh := (ho - 54 - 74) / ze
	for i in 4:
		var q := Rect2(r.position + Vector2(10 + (i % sp) * w + 4, 52 + (i / sp) * hh + 4), Vector2(w - 8, hh - 8))
		h.kasten(q, Color(TIN, .07), 20)
		_lernbild(i, q)
		h.tx(h.fett, Vector2(q.position.x, q.end.y - 50), LERN[i][0], 19, TIN, HORIZONTAL_ALIGNMENT_CENTER, q.size.x)
		h._zi.draw_multiline_string(h.text, Vector2(q.position.x + 6, q.end.y - 29), LERN[i][1], HORIZONTAL_ALIGNMENT_CENTER, q.size.x - 12, 14, 2, Color("8a5f6e"))
	var k := Rect2(r.get_center().x - 110, r.end.y - 66, 220, 52)
	h._kn["los"] = k.grow(8)
	h.kasten(Rect2(k.position + Vector2(0, 4), k.size), TIN, 26)
	h.kasten(k, GELB, 26)
	h.tx(h.fett, k.position + Vector2(0, 35), "Alles klar", 23, TIN, HORIZONTAL_ALIGNMENT_CENTER, k.size.x)
func _lernbild(i: int, q: Rect2) -> void:
	var m := Vector2(q.get_center().x, q.position.y + (q.size.y - 66) / 2 + 2)
	var s := minf(1.0, (q.size.y - 70) / 120)
	var t := g.t
	match i:
		0:
			var d := Vector2(sin(t * 1.3) * .5, -.8)
			h.kreis(m, 42 * s, Color(TIN, .2))
			h.kreis(m + d * 24 * s, 21 * s, TIN)
			h.kreis(m + d * 24 * s, 18 * s, GELB)
		1:
			var x := sin(t * 1.6) * 36 * s
			for z: float in [-1.0, 1.0]: h.zei("rechts" if z > 0 else "links", m + Vector2(z * 52 * s, 0), 10 * s, Color(TIN, .45))
			_daumen(m + Vector2(x, 0), s, false)
		2:
			var k := fmod(t, 3.2)
			var da := clampf((k - .5) * 4, 0, 1)
			var o := m + Vector2(-20 * s + smoothstep(1.1, 1.9, k) * 34 * s, 4 * s)
			if da > 0: h.zei("kuppel_tuer", o - Vector2(0, 10 * s), 34 * s * da, Color(1, 1, 1, .55 if k < 2.3 else 1.0))
			if k < 2.1: _daumen(o + Vector2(6, 22) * s, s, k > .35 and k < 2.0)
			elif k > 2.3: h.kreis(m + Vector2(46, 30) * s, 15 * s, TUE)
			if k > 2.3: h.zei("haken", m + Vector2(46, 30) * s, 10 * s, HELL)
		3:
			var k := fmod(t * .8, 1.0)
			for j in 7:
				var w := j * 2.4 + 1
				var u := fmod(k + j / 7.0, 1.0)
				h.kreis(m + Vector2(cos(w), sin(w)) * 50 * s * (1 - u), (7 - u * 3) * s, Color(Welt.FARBE[Welt.LEHM]))
			_daumen(m + Vector2(4, 12) * s, s, true)
func _daumen(p: Vector2, s: float, drueckt: bool) -> void:
	if drueckt: h.zei("ringduenn", p, (26 + sin(g.t * 9) * 3) * s, KOR)
	h.kreis(p, 15 * s, TIN)
	h.kreis(p, 12.5 * s, Color("ffd9b8"))
