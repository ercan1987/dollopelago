class_name Pult
extends RefCounted
## Die Anzeige am Handy: wenig, groß und unter den Daumen. Rechts Bauen, Saugen, Hopp, Stoff.
## Unten steht immer dieselbe Reihe mit sieben Gruppen. Antippen klappt die Formen darüber auf, eine Form antippen stellt sie sofort hin.
## Dazu die Auswahl am Rechner (Q), die alles auf einmal zeigt
const STOFFE := 9                  # aufgeklappt: Stoffe
const KURZ := {"wendel": "Wendel", "zinnen": "Zinnen", "bogenwand": "Bogen", "ring": "Ring", "tor": "Tor"}      # auf den kleinen Kacheln
const MASSE := 8                   # aufgeklappt: Regler für das Stück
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
var offen := -1                    # welche Gruppe gerade aufgeklappt ist, sonst STOFFE oder MASSE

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
	if g.sp.faehrt or offen == MASSE and g.fo.fest.is_empty(): offen = -1
func schluessel() -> Array:
	return [auf_t > 0, h.funk_t < 7.0, g.hd.tritt, g.fo.fest.size(), int(g.fo.plan.get("k", 0)) if g.fo.fest else 0, g.fo.ok, offen, g.fo.wahl, g.fo.last.is_empty()]

# ---------- Ruhige Schicht ----------
func ruhig(a: Rect2, hoch: bool, x: Dictionary) -> void:
	_menue(a)
	_karte(a, x, hoch)
	_chip(a, hoch)
	var oben := h._kart + 8
	if hoch and h._kl.size.x: oben = h._kl.end.y
	var unten := a.end.y - 70
	if g.sp.faehrt: _pedale(a)
	else:
		if g.fo.fest: _einstellen(a)
		else: _knoepfe(a)
		_stoffknopf(a)
		unten = _reihe(a, hoch)
		if offen >= 0: unten = _klapp(a, hoch, unten)
		elif g.fo.fest.is_empty(): unten = _groesse(a, hoch, unten)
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
func _stoffknopf(a: Rect2) -> void:
	var k := h.gr()
	var p := e(142 * k, 134 * k, a)
	var r := 25 * k
	h._kn["stoffe"] = Rect2(p - Vector2.ONE * (r + 7), Vector2.ONE * (r + 7) * 2)
	h.kreis(p, r + (6.0 if offen == STOFFE else 3.0), TIN)
	if offen == STOFFE: h.kreis(p, r + 4, GELB)
	h._stoff(p, r - 5, g.mat)
	if Spiel.werk: return
	var fu := minf(1, g.lager.get(g.mat, 0) / float(g.tank()))
	if fu > .03: h.zei("voll%d" % ceili(fu * 16), p, r / .92, GELB if fu >= 1 else TUE)
	var t := str(g.lager.get(g.mat, 0))
	h.rand(h.text, p + Vector2(-30, r + 9), t, HORIZONTAL_ALIGNMENT_CENTER, 60, 13, 5, TIN)
	h.tx(h.text, p + Vector2(-30, r + 9), t, 13, HELL, HORIZONTAL_ALIGNMENT_CENTER, 60)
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
## Die sieben Gruppen, immer am selben Platz. Jede zeigt die Form, die man darin zuletzt hatte
func _reihe(a: Rect2, hoch: bool) -> float:
	var m := _mitte(a, hoch)
	var F := range(Former.WAFFEN.size()).filter(g.form_da)
	var s := minf(66, (m.y - m.x) / F.size())
	var r := minf(24, s * .42)
	var y := a.end.y - (46.0 if not hoch else 264.0 * h.gr())
	var x0 := (m.x + m.y) / 2 - (F.size() - 1) * s / 2
	if not g.viele(): return a.end.y - 70
	h.kasten(Rect2(x0 - s / 2 - 4, y - r - 7, s * F.size() + 8, r * 2 + 28), Color(TIN, .55), 24)
	for j in F.size():
		var i: int = F[j]
		var p := Vector2(x0 + j * s, y)
		var an := i == offen or offen < 0 and i == g.form
		h._kn["fa%d" % i] = Rect2(p - Vector2(s / 2, r + 10), Vector2(s, r * 2 + 32))
		h.kreis(p, r, GELB if an else HELL)
		h._fb(g.fo.funk_in(i), p, r)
		h.tx(h.text, p + Vector2(-s / 2, r + 14), Former.WAFFEN[i][1], 13 if s > 52 else 11, GELB if an else HELL, HORIZONTAL_ALIGNMENT_CENTER, s)
	return y - r - 12
## Was es gerade zum Aufklappen gibt: [Knopf, Name, gewählt]
func _inhalt(i: int) -> Array:
	if i == STOFFE: return g.vorrat().map(func(m: int) -> Array: return ["kt%d" % m, Welt.NAME[m], m == g.mat])
	if Former.WAFFEN[i][0] == "moebel": return range(Moebel.ARTEN.size()).map(func(j: int) -> Array: return ["km%d" % j, Moebel.ARTEN[j][1], g.fo.form() == "moebel" and j == g.moebel_i])
	return Former.WAFFEN[i][2].filter(func(f: String) -> bool: return f != "stempel" or g.vorlagen.size() > 0).map(func(f: String) -> Array: return ["kw" + f, KURZ.get(f, Former.FUNK[f][0]), f == g.fo.form()])
func klappe(n: String) -> int: return STOFFE if n == "stoffe" else MASSE if n == "masse" else int(n.substr(2))
func _klapp(a: Rect2, hoch: bool, unten: float) -> float:
	var m := _mitte(a, hoch)
	if offen == MASSE: return _regler(m, unten)
	var L := _inhalt(offen)
	var bw := minf(m.y - m.x, 520)
	var ze := maxi(1, ceili(L.size() * 52.0 / bw))
	while ze * 62 > unten - h._kart - 30 and ze > 1: ze -= 1
	var sp := ceili(L.size() / float(ze))
	var w := minf(86, bw / sp)
	var hh := 64.0
	var q := Rect2((m.x + m.y) / 2 - sp * w / 2 - 5, unten - 6 - ze * hh - 10, sp * w + 10, ze * hh + 10)
	h._kn["kasten"] = q
	h.kasten(q, Color(TIN, .9), 24)
	for i in L.size(): _kachel(L[i], Rect2(q.position + Vector2(5 + (i % sp) * w, 5 + (i / sp) * hh), Vector2(w, hh)), true)
	return q.position.y
## Eine Kachel: Bild und Name, gewählt ist sie gelb
func _kachel(e_: Array, q: Rect2, dunkel: bool) -> void:
	var n: String = e_[0]
	var an: bool = e_[2]
	h._kn[n] = q
	var r := minf(22, minf(q.size.x * .4, (q.size.y - 20) / 2))
	var p := q.position + Vector2(q.size.x / 2, r + 3)
	if an: h.kasten(q.grow(-2), GELB, 16)
	elif not dunkel and q.has_point(h.get_global_mouse_position()): h.kasten(q.grow(-2), Color(TIN, .13), 16)
	if n.begins_with("kt"): h._stoff(p, r - 2, int(n.substr(2)))
	else:
		h.kreis(p, r, HELL)
		if not dunkel: h.zei("ringduenn", p, r / .86, Color(TIN, .25))
		if n.begins_with("kw"): h._fb(n.substr(2), p, r)
		else: h.zei("mo_" + Moebel.ARTEN[int(n.substr(2))][0], p, r)
	var z := 13
	while h.breit(h.text, e_[1], z) > q.size.x - 4 and z > 7: z -= 1
	h.tx(h.text, Vector2(q.position.x, q.end.y - (7 if q.size.y > 50 else 5)), e_[1], z, TIN if an or not dunkel else HELL, HORIZONTAL_ALIGNMENT_CENTER, q.size.x)
## Sprühen und Kneten: die Größe, kurz nach dem Wählen
func _groesse(a: Rect2, hoch: bool, unten: float) -> float:
	var f: String = g.fo.form()
	var t := ""
	var pf := "minus"
	if f == "stempel" and g.vorlagen.size() > 1:
		t = "Kopie %d von %d" % [clampi(g.vorlage_i, 1, g.vorlagen.size()), g.vorlagen.size()]
		pf = "links"
	elif g.fo.art() in [Former.MALEN, Former.PINSEL] or not g.fo.fein and g.fo.hauptmasz() != "": t = "%s  %s" % [g.fo.name_(), g.fo.vorgabe()]
	if t == "" or not g.viele() or pf == "minus" and h.funk_t > 7.0: return unten
	var m := _mitte(a, hoch)
	var b := h.breit(h.text, t, 15) + 112
	var q := Rect2((m.x + m.y) / 2 - b / 2, unten - 46, b, 40)
	h.kasten(q, Color(TIN, .85), 20)
	h.tx(h.text, q.position + Vector2(0, 26), t, 15, HELL, HORIZONTAL_ALIGNMENT_CENTER, b)
	_schritt(q, "mo", pf)
	return unten - 50
## Minus und Plus an den Enden eines Kastens
func _schritt(q: Rect2, n: String, bild: String, k := "") -> void:
	for d: float in [-1.0, 1.0]:
		var m := q.get_center() + Vector2(d * (q.size.x / 2 - q.size.y / 2), 0)
		h._kn[n + ("-" if d < 0 else "+") + k] = Rect2(m - Vector2(q.size.y / 2 + 4, q.size.y / 2 + 5), Vector2(q.size.y + 12, q.size.y + 10))
		h.kreis(m, q.size.y / 2 - 4, HELL)
		h.zei(({"minus": "plus", "links": "rechts"}[bild]) if d > 0 else bild, m, 8, TIN)
## Das Stück steht zur Einstellung: großer Haken, Weg und Maße
func _einstellen(a: Rect2) -> void:
	var k := h.gr()
	_rund("spr", e(68 * k, 72 * k, a), 50 * k, TUE if g.fo.ok else Color("9a93a8"), "haken", "Fertig", g.spruehen, HELL)
	_rund("sau", e(172 * k, 50 * k, a), 37 * k, KOR, "kreuz", "Weg", g.saugen, TIN)
	_rund("masse", e(52 * k, 180 * k, a), 31 * k, GELB if offen == MASSE else HELL, "regler", "Maße", false, TIN)
func _regler(m: Vector2, unten: float) -> float:
	var L := g.fo.regler().filter(func(r: String) -> bool: return not r in ["x", "z"])
	var sp := 2 if (m.y - m.x) / L.size() < 112 else L.size()
	var ze := ceili(L.size() / float(sp))
	var w := minf(172, (m.y - m.x) / sp)
	var y0 := unten - 6 - ze * 50
	for i in L.size():
		var q := Rect2((m.x + m.y) / 2 - sp * w / 2 + (i % sp) * w + 3, y0 + (i / sp) * 50 + 3, w - 6, 44)
		h.kasten(q, Color(TIN, .88), 22)
		h.tx(h.text, q.position + Vector2(0, 27), Former.REGLER[L[i]], 14, HELL, HORIZONTAL_ALIGNMENT_CENTER, q.size.x)
		_schritt(q, "fe", "minus", L[i])
	return y0
func _anlass(a: Rect2, hoch: bool, unten: float) -> void:
	var L := []
	if g._nah: L.append(["misch", "Mischen", GELB])
	if g.sp.faehrt: L.append(["steig", "Aussteigen", HELL])
	elif g._nah_f: L.append(["steig", "Einsteigen", Color("9fe0c8")])
	if L.is_empty() or g.fo.fest or offen >= 0: return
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
	if g.w.rueck.size() and g.fo.fest.is_empty(): _rund("zurueck", m + Vector2(0, 54), 19, Color(TIN, .8), "zurueck", "", false, HELL)
## Auftrag: schmal, nach einer Änderung oder beim Antippen ein paar Sekunden ausführlich
func _karte(a: Rect2, x: Dictionary, hoch: bool) -> void:
	if g.rennen.an:
		h._kart = 8.0
		return
	var b := a.size.x - 76 if hoch else minf(a.size.x * .5, 420)
	var offen_ := auf_t > 0 and g.fo.fest.is_empty() and offen < 0
	var z := 16
	var bt := b - 62
	var h1 := h.text.get_multiline_string_size(x.t, HORIZONTAL_ALIGNMENT_LEFT, bt, z).y
	if not offen_:
		var kurz := h.breit(h.text, x.t, 15)
		z = 15
		if kurz > bt:
			z = 14
			h1 = h.text.get_multiline_string_size(x.t, HORIZONTAL_ALIGNMENT_LEFT, bt, z).y
		else:
			b = kurz + 64
			h1 = h.text.get_height(z)
	var h2 := h.text.get_multiline_string_size(x.tipp, HORIZONTAL_ALIGNMENT_LEFT, bt, 14).y if offen_ and x.tipp != "" else 0.0
	var ho := maxf(42, h1 + h2 + 18 + (9 if x.k >= 0 and offen_ else 0))
	var p := a.position + Vector2(8, 8)
	h._kart = ho + 8
	h._kn["karte"] = Rect2(p, Vector2(b, ho))
	h.kasten(Rect2(p + Vector2(0, 3), Vector2(b, ho)), Color(TIN, .5), 21)
	h.kasten(Rect2(p, Vector2(b, ho)), HELL, 21)
	h._kopf(p + Vector2(25, minf(ho / 2, 30)), x.wer, .72)
	h._zi.draw_multiline_string(h.text, p + Vector2(50, (ho - h1 - h2 - (9 if x.k >= 0 and offen_ else 0)) / 2 + h.text.get_ascent(z)), x.t, HORIZONTAL_ALIGNMENT_LEFT, bt, z, -1, TIN)
	if h2 > 0: h._zi.draw_multiline_string(h.text, p + Vector2(50, 9 + h1 + h.text.get_ascent(14)), x.tipp, HORIZONTAL_ALIGNMENT_LEFT, bt, 14, -1, Color("8a5f6e"))
	if x.k >= 0:
		var q := Rect2(p + Vector2(50, ho - 12), Vector2(b - 68, 6)) if offen_ else Rect2(p + Vector2(16, ho - 5), Vector2(b - 32, 4))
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
		if q[0] in ["g", "h"] and not zieht:      # Linie zum Teil, damit klar ist, wozu der Griff gehört
			for e_: Array in L: if e_[0] == "m": h._zi.draw_line(e_[1], q[1], Color(HELL, .5), 3)
		h.kreis(q[1], r + 3, TIN)
		h.kreis(q[1], r, GELB if zieht else HELL)
		if q[0] == "m": h.zei("versetzen", q[1], r * .9)
		elif q[0] == "g": for z: String in ["links", "rechts"]: h.zei(z, q[1] + Vector2(-7 if z == "links" else 7, 0), 6, TIN)
		elif q[0] == "h": for z: String in ["hoch", "runter"]: h.zei(z, q[1] + Vector2(0, -7 if z == "hoch" else 7), 6, TIN)
		elif q[0] == "d": h.zei("zurueck", q[1], r * .75, TIN)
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

# ---------- Auswahl am Rechner ----------
## Alles auf einmal: jede Gruppe eine Zeile, darunter die Stoffe. Ein Klick nimmt es in die Hand
func palette(a: Rect2) -> void:
	h._zi.draw_rect(Rect2(Vector2.ZERO, h.size), Color(TIN, .5))
	h._kn["zu"] = Rect2(Vector2.ZERO, h.size)
	var F := range(Former.WAFFEN.size()).filter(g.form_da)
	F.append(STOFFE)
	var b := minf(a.size.x - 16, 1080)
	var li := 104.0 if b > 700 else 64.0
	var sp := 12
	var w := (b - li - 20) / sp
	var Z := F.map(func(i: int) -> int: return maxi(1, ceili(_inhalt(i).size() / float(sp))))
	var zeilen: int = Z.reduce(func(x: int, y: int) -> int: return x + y, 0)
	var hh := minf(74, (a.size.y - 60) / zeilen)
	var ho := zeilen * hh + 44
	var r := Rect2(a.get_center() - Vector2(b, ho) / 2, Vector2(b, ho))
	h._kn["kasten"] = r
	h.kasten(Rect2(r.position + Vector2(0, 6), r.size), TIN, 30)
	h.kasten(r, HELL, 30)
	var c := Vector2(r.end.x - 28, r.position.y + 27)
	h._kn["zu2"] = Rect2(c - Vector2.ONE * 24, Vector2.ONE * 48)
	h.kreis(c, 15, TIN)
	h.zei("kreuz", c, 8, HELL)
	h.tx(h.text, r.position + Vector2(0, 26), "Anklicken und losbauen. Schneller geht es mit den Tasten 1 bis 7 und dem Mausrad", 14 if b > 700 else 11, Color("8a5f6e"), HORIZONTAL_ALIGNMENT_CENTER, b)
	var y := r.position.y + 36
	for j in F.size():
		var i: int = F[j]
		var hz: float = Z[j] * hh
		if j % 2 == 0: h.kasten(Rect2(r.position.x + 8, y, b - 16, hz), Color(TIN, .05), 16)
		h.tx(h.fett, Vector2(r.position.x + 44 if li > 70 else r.position.x + 12, y + hh / 2 + 6), "Stoff" if i == STOFFE else Former.WAFFEN[i][1], 17 if li > 70 else 11, TIN)
		if li > 70:
			h.kreis(Vector2(r.position.x + 28, y + hh / 2), 11, TIN)
			h.tx(h.text, Vector2(r.position.x + 17, y + hh / 2 + 5), "T" if i == STOFFE else str(i + 1), 13, HELL, HORIZONTAL_ALIGNMENT_CENTER, 22)
		var L := _inhalt(i)
		for k in L.size(): _kachel(L[k], Rect2(r.position.x + li + 8 + (k % sp) * w, y + (k / sp) * hh, w, hh), false)
		y += hz
## Knöpfe, die es nur hier gibt. Rückgabe: war es einer?
func tippe(n: String) -> bool:
	match n:
		"karte": auf_t = 0.0 if auf_t > 0 else 7.0
		"zu", "zu2":
			if g.stand != "kiste": return false
			g.wahl_zu()
		"kasten": pass
		"los":
			g.einst.lern = 2
			g.stand = "spiel"
			g.sich = maxf(g.sich, 17)
			Sfx.play("klick")
		"e_lern":
			g.stand = "lern"
			Sfx.play("klick")
		_:
			if n.begins_with("kw"): nimm(n.substr(2))
			elif n.begins_with("km"):
				g.moebel_i = int(n.substr(2))
				nimm("moebel")
			elif n.begins_with("kt"):
				g.mat = int(n.substr(2))
				g.fo._key = ""
				Sfx.play("klick")
				if g.stand == "kiste": g.wahl_zu()
				elif g.fo.fest.is_empty():
					offen = -1
					h.sage("%s: %s" % [Welt.NAME[g.mat], g.kann_text(g.mat)])
			else: return false
	return true
## Gewählt heißt: Es steht sofort da. Nur was erst ein Ziel braucht (Tür, Versetzen, Pinsel), sagt, was zu tun ist
func nimm(f: String) -> void:
	if g.stand == "kiste": g.wahl_zu()
	var steht := g.hol(f, true)
	Sfx.play("klick")
	if g.hand() and steht: return
	offen = -1
	h.sage("%s: %s" % [g.fo.name_(), g.fo.info_()])

# ---------- Einführung ----------
const LERN := [["Laufen", "Linker Daumen"], ["Umsehen", "Rechts wischen"], ["Bauen", "Unten aussuchen, schieben, Fertig"], ["Saugen", "Finger liegen lassen oder Saugen halten"]]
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
