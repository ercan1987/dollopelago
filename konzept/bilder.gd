extends Node
## Stellt die beiden Konzeptbilder nach (siehe STAND.md). Zum Benutzen nach tests/ kopieren und eine Szene dazu anlegen
var g: Spiel
const W1 := Color("4a4f78")
const W2 := Color("6a70a0")
func bild(n: String) -> void:
	for i in 4: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/k_%s.png" % n)
func warte(n: int) -> void: for i in n: await get_tree().process_frame
func stell(k: Bau, p := Vector3.ZERO) -> MeshInstance3D: var o := MeshInstance3D.new(); o.mesh = k.mesh(); o.material_override = g.de.mat; o.position = p; g.add_child(o); return o
func schau(p: Vector3) -> void: var d := (p - g.sp.auge()).normalized(); g.sp.dreh = atan2(-d.x, -d.z); g.sp.neig = asin(d.y)
## Ein Kantling: Würfel mit glühenden Augen, hüpft über Eck
func kante(p: Vector3, s: float, zu: Vector3, kipp := 0.0) -> void:
	var k := Bau.new(); var h := s * .5; k.box(Vector3(0, h, 0), Vector3.ONE * s, W1, .02 * s); k.box(Vector3(0, s * 1.02, 0), Vector3(s * .72, s * .1, s * .72), W2, .01)
	for q: float in [-1.0, 1.0]: k.box(Vector3(q * s * .22, s * .62, h), Vector3(s * .2, s * .13, .05 * s), Bau.lampe("ff5a3c"), .005); k.box(Vector3(q * s * .52, s * .3, 0), Vector3(s * .16, s * .3, s * .3), W2, .01)
	k.box(Vector3(0, s * .28, h), Vector3(s * .5, s * .07, .04 * s), Bau.lampe("ff5a3c"), .004)
	var o := stell(k, p); var d := zu - p; o.rotation = Vector3(kipp, atan2(d.x, d.z), 0)
## Angefressener Boden: alles Runde wird zu Klötzen
func klotzig(m: Vector2, r: float, s := 1.0) -> void:
	var k := Bau.new(); var n := int(r / s)
	for x in range(-n, n + 1): for z in range(-n, n + 1):
		var a := m + Vector2(x, z) * s; var d := Vector2(x, z).length() * s; if d > r * (.72 + .28 * absf(sin(x * 2.3 + z * 1.7))): continue
		var y := g.w.boden(a.x, a.y); if y < Welt.WASSER - .8: continue
		var top := ceilf(y / (s * .5)) * s * .5 + .12 + (s * .5 if absf(sin(x * 5.1 + z * 3.3)) > .86 else 0.0); var f := [Color("8d92ac"), Color("7d829e"), Color("9ca1b8")][absi(x * 3 + z * 5) % 3] as Color
		k.box(Vector3(a.x, top - 1.2, a.y), Vector3(s * .985, 2.4, s * .985), f, .02)
	stell(k)
func _ready() -> void:
	RenderingServer.render_loop_enabled = false      # nur mit --fixed-fps, spart das Zeichnen beim Warten
	get_window().size = Vector2i(1280, 720); g = load("res://scenes/main.tscn").instantiate(); add_child(g); await warte(60); g.los(); g.formen_frei = 9; g.auftrag = 19; g.hud.visible = false; await warte(20)

	print("Info Mischer ", g.de.mischer.position)
	var a := OS.get_cmdline_user_args(); var c := Vector2(-6, 10); for x: String in a: if x.begins_with("--ort="): var q := x.substr(6).split(","); c = Vector2(float(q[0]), float(q[1]))
	if "nacht" in a:
		g.tageszeit = 260; g.nacht = 1; g.nacht_soll = 1; g.lager = {Welt.GUMMI: 90000, Welt.HONIG: 90000, Welt.LEUCHT: 90000}
		for e: Dictionary in g.de.dinge: if Vector2(e.p.x, e.p.z).distance_to(c) < 13 and e.p.x > c.x - 5: e.weg = 9999.0; e.k = 0.0; g.de.setze(e)
		var hz := Vector3(c.x, g.w.boden(c.x, c.y), c.y)
		# Mauer im Halbkreis aus Kletterhonig, Leuchtbeton und Gummi
		for i in 9:
			var w0 := -1.35 + i * .3; var w1 := w0 + .3; var R := 5.6; var p0 := Vector3(c.x + cos(w0) * R, 0, c.y + sin(w0) * R); var p1 := Vector3(c.x + cos(w1) * R, 0, c.y + sin(w1) * R); p0.y = g.w.boden(p0.x, p0.z); p1.y = g.w.boden(p1.x, p1.z)
			if i == 4: continue
			g.mat = [Welt.GUMMI, Welt.HONIG, Welt.LEUCHT][i / 3]; g.jobs.append(g._job("wand", p0, p1, .42, 1.25))
		await warte(120)
		var k := Bau.new(); var gelb := Color("ffb02e"); k.ball(Vector3(0, 1.25, 0), Vector3(1.6, 1.4, 1.6), gelb, 30); k.ball(Vector3(.25, 2.65, .1), Vector3(.7, .55, .7), gelb.lightened(.12), 22); k.ball(Vector3(1.1, .5, 1.0), Vector3(.8, .55, .8), gelb.darkened(.05), 20); k.ball(Vector3(1.0, .4, -1.2), Vector3(.6, .42, .6), gelb.darkened(.05), 18)
		for q: Array in [[-.9, 2.2, .75, .2], [-1.38, 1.3, -.7, .24], [-1.45, .9, .55, .17], [-.75, 2.35, -.6, .15], [-.35, 1.9, 1.3, .2], [-1.0, .6, 1.15, .14]]: k.ball(Vector3(q[0], q[1], q[2]), Vector3.ONE * q[3], Bau.lampe("ffe98a"), 12)
		g.de.mischer.position = Vector3(-12, g.w.boden(-12, 14), 14)
		var li := OmniLight3D.new(); li.omni_range = 11; li.light_color = Color("ffc65a"); li.light_energy = 2.6; li.position = hz + Vector3(-.6, 4.2, 0); g.add_child(li)
		stell(k, hz)
		var weg := Vector2(cos(.0), sin(.0)); klotzig(c + weg * 10.5 + Vector2(0, 1), 5.0)
		for e: Array in [[6.0, -.02, .95, -.2], [8.3, -.32, 1.25, -.2], [8.6, .30, 1.15, .15], [10.2, .02, 1.5, .0], [12.0, .36, 1.3, -.25], [12.6, -.30, 1.7, .12], [15.5, .06, 2.9, .0]]:
			var v: Vector2 = weg.rotated(e[1]) * e[0] + c; kante(Vector3(v.x, maxf(g.w.boden(v.x, v.y), Welt.WASSER) + .3, v.y), e[2], hz, e[3])
		var st := c - weg * 4.6 + weg.rotated(PI / 2) * 3.4; g.sp.position = Vector3(st.x, g.w.boden(st.x, st.y) + .1, st.y); g.lager = {Welt.GUMMI: 900}; g.mat = Welt.GUMMI; await warte(30)
		var zz := c + weg * 7.0; schau(Vector3(zz.x, hz.y + 1.5, zz.y)); await warte(30); RenderingServer.render_loop_enabled = true; await bild("nacht")
		g.sp.visible = false; g.tcam.make_current(); g.tcam.fov = 55; var t := c + weg * 5.5; var ab := c - weg * 8.5 + weg.rotated(PI / 2) * 5.0; g.tcam.position = Vector3(ab.x, hz.y + 6.6, ab.y); g.tcam.look_at(Vector3(t.x, hz.y + .5, t.y)); g.himmel.position = g.tcam.position; await bild("nacht2")
	if "turm" in a:
		var f := Vector2i(1, 1); var I := g.w.arch.insel(f); g.w.sofort(Vector3(I.m.x, 8, I.m.y)); g.sp.position = Vector3(I.m.x + 20, 14, I.m.y + 20); await warte(400)
		var p := Vector3(I.m.x, g.w.boden(I.m.x, I.m.y), I.m.y); klotzig(I.m, 13.0, 1.6); var k := Bau.new(); var y := 0.0
		for i in 7: var s := 7.5 - i * .85; k.box(Vector3(sin(i * 2.1) * .9, y + 1.7, cos(i * 1.7) * .9), Vector3(s, 3.5, s), W1 if i % 2 else W2, .03); y += 3.4; if i % 2: for q in 4: var r := Vector3(1, 0, 0).rotated(Vector3.UP, q * PI / 2); k.box(Vector3(sin(i * 2.1) * .9, y - 1.7, cos(i * 1.7) * .9) + r * (s * .5), Vector3(.12 if q % 2 == 0 else 1.6, 1.0, 1.6 if q % 2 == 0 else .12), Bau.lampe("ff5a3c"), .01)
		k.box(Vector3(0, y + 2.6, 0), Vector3.ONE * 3.2, W2, .03, 1, Basis(Vector3(1, 0, 1).normalized(), .95)); for q in 6: k.box(Vector3(cos(q) * 6.5, y - 1 + sin(q * 3.0) * 2.5, sin(q) * 6.5), Vector3.ONE * (.7 + .25 * (q % 3)), W1, .02, 1, Basis(Vector3(1, 1, 0).normalized(), q))
		stell(k, p - Vector3(0, 1, 0))
		for i in 4: var w := .78 + i * .24; var v := I.m + Vector2(cos(w), sin(w)) * (15 + i % 2 * 3); kante(Vector3(v.x, g.w.boden(v.x, v.y) + .1, v.y), 1.3 + .3 * (i % 3), g.sp.position)
		var b := I.m + Vector2(cos(1.0), sin(1.0)) * minf(I.r * .72, 34); g.sp.position = Vector3(b.x, g.w.boden(b.x, b.y) + .1, b.y); g.sp.v = Vector3.ZERO; g.lager = {Welt.WOLKE: 900}; g.mat = Welt.WOLKE; await warte(40); schau(p + Vector3(0, 9, 0)); g.wild.titel_t = 0; await warte(20); RenderingServer.render_loop_enabled = true; await bild("turm")
	get_tree().quit()
