class_name Welt
extends Node3D
## Formbarer Boden: ein Abstandsfeld (S) mit Material (M). Oberfläche als weiches Netz, ohne Würfel.
## S: 128 = Oberfläche, kleiner = fest, größer = Luft, 40 Schritte je Zelle
const N := 256
const B := N / 8                  # Teilnetze je Seite
const NY := 64
const NN := N * N
const V := .4
const O0 := Vector3(-51.2, 0, -51.2)
static var O := O0                # Ecke des Fensters, wandert mit dem Spieler
static var ecke := Vector2i.ZERO  # Fensterecke in Brocken (12,8 m). (0, 0) = Heimatinsel
const K := 40.0
const WASSER := 5.0
enum {LUFT, SAND, LEHM, STEIN, GRAS, BETON, GLAS, GUMMI, LEUCHT, KERAMIK, SEIFE, MOOS, HONIG, TURBO, WOLKE, REGEN, ASCHE, BASALT, MOOR, ZUCKER, PILZROT, PILZHELL, SCHNEE = 242, EIS, DUENE, TERRA, KRISTALL, LILA, KORALLE, ECK}
## Stoffe: 1 bis 21 Grundstoffe, 22 bis 76 Mischungen aus zwei, 77 bis 241 aus drei der elf gemischten Stoffe, ab 242 Böden ferner Inseln
const _NAME := ["", "Sand", "Lehm", "Stein", "Gras", "Beton", "Glas", "Gummi", "Leuchtbeton", "Keramik", "Seife", "Moos", "Kletterhonig", "Turbolack", "Wolkenwatte", "Regenbogen", "Asche", "Basalt", "Moor", "Zuckergras", "Pilz", "Pilz"]
const _FARBE := ["000000", "f3d69c", "c9794f", "9d93a8", "7dbb63", "dcd8cf", "a8e6ea", "f0688f", "ffe27a", "2fa9a0", "c9b8f5", "4f9c57", "f7a823", "e8452f", "f6f3ff", "ff9ad0", "8f7f92", "5d4a68", "4fae98", "f7b6cf", "ef6a5a", "f6e6cf"]
const _BODEN := {SCHNEE: ["Schnee", "eef4fb", 0.35, SAND], EIS: ["Eis", "9fdcf2", 2.0, GLAS], DUENE: ["Wüstensand", "f0b56a", 0.0, SAND], TERRA: ["Terrakotta", "d2714c", 0.0, LEHM], KRISTALL: ["Kristall", "b58cf2", 2.0, LEUCHT], LILA: ["Lilagras", "9a86d8", 1.0, LEHM], KORALLE: ["Koralle", "ff8f7d", 3.0, STEIN], ECK: ["Eckstein", "7d829e", 3.0, STEIN]}
## Was beim Aufsaugen im Tank landet
static var ROHVON := {GRAS: LEHM, ASCHE: SAND, BASALT: STEIN, MOOR: LEHM, ZUCKER: SAND, PILZROT: LEHM, PILZHELL: SAND}
## Oberfläche für den Shader: 0 Erde, 1 Gras, 2 glatt, 3 gebaut, 4 Regenbogen, 5 Turbolack
static var ART: Array = [0.0, 0.0, 0.0, 0.0, 1.0, 3.0, 2.0, 3.0, 3.0, 2.0, 2.0, 3.0, 2.0, -1.0, 3.0, 4.0, 0.0, 0.0, 1.0, 1.0, 2.0, 3.0]
static var GLUEHT: Array = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.25, 0.0, 0.45, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
static var NAME: Array = _NAME.duplicate()
static var FARBE: Array = _FARBE.duplicate()
static var TEILE: Array = []      # Stoff -> Grundstoffe, die darin stecken
static var GEB: PackedByteArray   # 1: gemischt und gebaut, 0: Natur
static var KLAR: PackedByteArray  # 1: durchsichtig
static var _aus := {}             # Bits -> Stoff
static var EIG := _stoffe()       # Stoff -> Eigenschaften als Bits (1 << Grundstoff). Muss hinter den Tabellen stehen, die es füllt
const VOR := {BETON: "Stein", GLAS: "Klar", GUMMI: "Hüpf", LEUCHT: "Glüh", KERAMIK: "Glanz", SEIFE: "Flutsch", MOOS: "Moos", HONIG: "Kleb", TURBO: "Flitz", WOLKE: "Schweb", REGEN: "Bunt"}
const ENDE := [[HONIG, "honig"], [WOLKE, "watte"], [GLAS, "glas"], [SEIFE, "seife"], [KERAMIK, "keramik"], [GUMMI, "gummi"], [MOOS, "moos"], [TURBO, "lack"], [LEUCHT, "leuchte"], [REGEN, "bogen"], [BETON, "beton"]]
const TUT := {BETON: "ist fest", GLAS: "ist durchsichtig", GUMMI: "hüpft", LEUCHT: "leuchtet", KERAMIK: "glänzt", SEIFE: "rutscht", MOOS: "ist gemütlich", HONIG: "klebt", TURBO: "macht schnell", WOLKE: "macht leicht", REGEN: "ist kunterbunt"}
static func _stoffe() -> PackedInt32Array:
	var e := PackedInt32Array(); e.resize(256); GEB = PackedByteArray(); GEB.resize(256); KLAR = PackedByteArray(); KLAR.resize(256); _aus = {}; TEILE.resize(256); NAME.resize(256); FARBE.resize(256); ART.resize(256); GLUEHT.resize(256); var L := []
	for i in range(5, 16): L.append([i])
	for i in range(5, 16): for j in range(i + 1, 16): L.append([i, j])
	for i in range(5, 16): for j in range(i + 1, 16): for k in range(j + 1, 16): L.append([i, j, k])
	for i in L.size():
		var m: int = i + 5 if i < 11 else i + 11; var c: Array = L[i]; var b := 0; for g: int in c: b |= 1 << g
		e[m] = b; _aus[b] = m; TEILE[m] = c; GEB[m] = 1; KLAR[m] = 1 if GLAS in c else 0; if i < 11: continue
		var f := Color(0, 0, 0); for g: int in c: f += Color(_FARBE[g]) / c.size()
		f.a = 1; f.s = minf(1, f.s * 1.3 + .04); FARBE[m] = f.to_html(false); GLUEHT[m] = .55 if LEUCHT in c else .2 if REGEN in c else 0.0
		ART[m] = 3.72 if REGEN in c else -0.6 if TURBO in c else 2.0 if KERAMIK in c or SEIFE in c or HONIG in c else 3.0; var n := ""; var o := 0
		for x: Array in ENDE: if x[0] in c: o = x[0]; n = x[1]; break
		var v := ""; for g: int in c: if g != o: v += ("-" if v else "") + str(VOR[g])
		NAME[m] = v + n
	for m in 256: if TEILE[m] == null: TEILE[m] = []
	for m: int in _BODEN: NAME[m] = _BODEN[m][0]; FARBE[m] = _BODEN[m][1]; ART[m] = _BODEN[m][2]; GLUEHT[m] = .5 if m == KRISTALL else 0.0; ROHVON[m] = _BODEN[m][3]
	for m in 256: if NAME[m] == null: NAME[m] = ""; FARBE[m] = "000000"; ART[m] = 0.0; GLUEHT[m] = 0.0
	e[EIS] = 1 << SEIFE; e[KRISTALL] = 1 << LEUCHT; return e
## Kann der Stoff das? kann(m, GUMMI) heißt: hüpft er?
static func kann(m: int, g: int) -> bool: return EIG[m] >> g & 1
## Zwei Stoffe verkneten. -2: zu viel auf einmal, sonst der neue Stoff
static func knete(a: int, b: int) -> int: return _aus.get(EIG[a] | EIG[b], -2)
static func gemischt(m: int) -> bool: return m >= 22 and m < 242
static func was(m: int) -> String:
	var L: Array = TEILE[m].map(func(g: int) -> String: return TUT[g]); if L.size() < 2: return "" if L.is_empty() else L[0]
	return ", ".join(L.slice(0, -1)) + " und " + L[-1]
var S := PackedByteArray()
var M := PackedByteArray()
var _block: Array = []            # Teilnetze 8x8x8, damit Änderungen billig bleiben
var _netz: Array[MeshInstance3D] = []
var fern := {}                     # Brocken -> {Kantenlänge: Indizes}, gröbere Netze für die Ferne (nur unveränderte Brocken)
var _schmutz := {}
var _brocken := {}
var _seit := 0.0
var fest := ShaderMaterial.new()
var glas := ShaderMaterial.new()
var backen := false
var ms := 0.0                     # Messwert: Zeit je Teilnetz
static var PAL := PackedVector3Array()

func _init() -> void:
	if PAL.is_empty():
		for h: String in FARBE: var c := Color(h); PAL.append(Vector3(c.r, c.g, c.b))
	fest.shader = load("res://shaders/boden.gdshader"); fest.set_shader_parameter("rau", rauschbild()); glas.shader = load("res://shaders/glas.gdshader")
	_block.resize(B * B * 8); _kennt.resize(B * B * 8); _voll.resize(B * B); _netz.resize(B * B / 4)      # Brocken sind Säulen aus 2 x 2 x 8 Teilnetzen

## Datei: Länge des ersten Teils, dann S und M, dann die vorberechneten Netze (beides zstd, gepackt von tools/packen.py)
static func _teil(pfad: String, netze: bool) -> PackedByteArray:
	var f := FileAccess.open(pfad, FileAccess.READ); if not f: return PackedByteArray()
	var n := f.get_32(); var gross := f.get_32(); if not netze: return f.get_buffer(n).decompress(NN * NY * 2, FileAccess.COMPRESSION_ZSTD)
	f.seek(8 + n); return f.get_buffer(f.get_length() - 8 - n).decompress(gross, FileAccess.COMPRESSION_ZSTD) if gross else PackedByteArray()
func laden(pfad: String) -> bool:
	O = O0; ecke = Vector2i.ZERO; dicht = Rect2(O0.x, O0.z, N * V, N * V); var b := _teil(pfad, false); if b.size() != NN * NY * 2: return false
	S = b.slice(0, NN * NY); M = b.slice(NN * NY); var r := _teil(pfad, true); if pfad.ends_with("insel.bin"): _ur = [S.duplicate(), M.duplicate()]
	if r.is_empty(): alles(); return true
	var d: Array = bytes_to_var(r); fern = d[1]; _block = d[0]; var tf := Transform3D(Basis.from_scale(Vector3.ONE * V), O)
	for t: Variant in _block: if t != null: t[0] = tf * (t[0] as PackedVector3Array)      # gespeichert in Zellen, das packt sich besser
	_heim = _block.duplicate(); _kennt.fill(1); _voll.fill(1)
	for i in _netz.size(): if not _netz[i]: _setze(i)
	return true
## Die unveränderte Startinsel, zum Vergleichen
static func start() -> Array:
	if _ur.is_empty(): var b := _teil("res://assets/welt/insel.bin", false); _ur = [b.slice(0, NN * NY), b.slice(NN * NY)]
	return _ur
## Abstände im Kasten wieder stimmig machen: benachbarte Zellen unterscheiden sich höchstens um eine Zellenbreite
func glaette(a: Vector3i, b: Vector3i) -> void:
	var x0 := maxi(1, a.x); var x1 := mini(N - 2, b.x); var y0 := maxi(1, a.y); var y1 := mini(NY - 2, b.y); var z0 := maxi(1, a.z); var z1 := mini(N - 2, b.z); var K1 := int(K)
	for r in 2:
		var g := 1 if r == 0 else -1
		for y: int in range(y0, y1 + 1) if r == 0 else range(y1, y0 - 1, -1):
			for z: int in range(z0, z1 + 1) if r == 0 else range(z1, z0 - 1, -1):
				var i := (x0 if r == 0 else x1) + z * N + y * NN
				for x in x1 - x0 + 1:
					var s := S[i]; var p := S[i - g]; var q := S[i - g * N]; var t := S[i - g * NN]
					if s > 127: S[i] = maxi(128, mini(s, mini(p, mini(q, t)) + K1))
					else: S[i] = mini(127, maxi(s, maxi(p, maxi(q, t)) - K1))
					i += g
## Gebautes aus einer Kugel kopieren (nur gemischte Materialien). null, wenn dort nichts steht
func kopiere(mitte: Vector3, radius: float, anker: Variant = null, mind := 30) -> Variant:
	var c := (mitte - O) / V; var r := radius / V; var a := Vector3i(maxi(1, int(c.x - r)), maxi(1, int(c.y - r)), maxi(1, int(c.z - r))); var b := Vector3i(mini(N - 2, ceili(c.x + r)), mini(NY - 2, ceili(c.y + r)), mini(N - 2, ceili(c.z + r)))
	var P := []; var lo := Vector3i(999, 999, 999); var hi := Vector3i.ZERO; var fest := 0; var zahl := {}
	for y in range(a.y, b.y + 1):
		for z in range(a.z, b.z + 1):
			for x in range(a.x, b.x + 1):
				var i := x + z * N + y * NN; var s: int = S[i]; if s > 250 or (s < 128 and not GEB[M[i]]): continue
				var d := Vector3(x, y, z).distance_to(c) - r
				if d > 1.0: continue
				var m: int = M[i]; var ist := s < 128 and GEB[m] and not _natur(x, y, z, m); if s > 127: ist = _gebaut(i - 1) or _gebaut(i + 1) or _gebaut(i - N) or _gebaut(i + N) or _gebaut(i - NN) or _gebaut(i + NN)
				if not ist: continue
				s = maxi(s, clampi(int(128 + d * K), 0, 255)); P.append([x, y, z, s, m]); if s < 128: fest += 1; zahl[m] = zahl.get(m, 0) + 1; lo = Vector3i(mini(lo.x, x), mini(lo.y, y), mini(lo.z, z)); hi = Vector3i(maxi(hi.x, x), maxi(hi.y, y), maxi(hi.z, z))
	if fest < mind: return null
	var mx := (lo.x + hi.x) / 2; var mz := (lo.z + hi.z) / 2; if anker != null: mx = roundi((anker.x - O.x) / V); mz = roundi((anker.z - O.z) / V)      # Bewohner im Haus: um ihn herum
	var ha: int = maxi(maxi(hi.x - mx, mx - lo.x), maxi(hi.z - mz, mz - lo.z)) + 2; var g := ha * 2 + 1; var h := hi.y - lo.y + 3; var s2 := PackedByteArray(); s2.resize(g * g * h); s2.fill(255); var m2 := PackedByteArray(); m2.resize(s2.size())
	for e: Array in P: var x: int = e[0] - mx + ha; var y: int = e[1] - lo.y + 1; var z: int = e[2] - mz + ha; if x >= 0 and z >= 0 and x < g and z < g and y >= 0 and y < h: s2[x + z * g + y * g * g] = e[3]; m2[x + z * g + y * g * g] = e[4]
	var haupt: int = zahl.keys().reduce(func(o: int, k: int) -> int: return k if zahl[k] > zahl[o] else o, zahl.keys()[0]); return {"g": g, "h": h, "s": s2, "m": m2, "n": zahl, "haupt": haupt, "ort": Vector3i(mx, lo.y, mz)}
## Kopiertes aus der Welt herausnehmen (es fährt jetzt), der Boden darunter bleibt
func entferne(v: Dictionary) -> void:
	var g: int = v.g; var h: int = v.h; var ha := g / 2; var c: Vector3i = v.ort; var a := Vector3i(maxi(2, c.x - ha - 1), maxi(2, c.y - 2), maxi(2, c.z - ha - 1)); var b := Vector3i(mini(N - 3, c.x + ha + 1), mini(NY - 4, c.y + h + 1), mini(N - 3, c.z + ha + 1))
	_merke(a.x - 1, a.y - 1, a.z - 1, b.x + 1, b.y + 1, b.z + 1)
	for y in h:
		for z in g:
			for x in g:
				if v.s[x + z * g + y * g * g] > 127: continue
				var q := Vector3i(x - ha + c.x, y - 1 + c.y, z - ha + c.z); if q.x > 1 and q.z > 1 and q.y > 1 and q.x < N - 2 and q.z < N - 2 and q.y < NY - 2: S[q.x + q.z * N + q.y * NN] = 255
	for y in range(a.y, b.y + 1):
		for z in range(a.z, b.z + 1):
			for x in range(a.x, b.x + 1):
				var i := x + z * N + y * NN; if S[i] < 128: continue
				if S[i - 1] > 127 and S[i + 1] > 127 and S[i - N] > 127 and S[i + N] > 127 and S[i - NN] > 127 and S[i + NN] > 127: S[i] = 255
	glaette(a - Vector3i.ONE, b + Vector3i.ONE); _melde(a - Vector3i.ONE, b + Vector3i.ONE)
static var _lose: Array = []
static var _rau: ImageTexture
## Dasselbe Rauschen, das die Inseln formt, färbt auch den Boden. Eine Textur ist am Handy viel billiger als gerechnetes Rauschen
static func rauschbild() -> ImageTexture:
	if not _rau: var i := Image.create_from_data(256, 256, false, Image.FORMAT_L8, FileAccess.get_file_as_bytes("res://assets/welt/rauschen.bin")); i.generate_mipmaps(); _rau = ImageTexture.create_from_image(i)
	return _rau
static var _probe: Welt = null
static var _ur: Array = []
## Farbiges Netz für ein Fahrzeug, Ursprung in der Mitte unten
func netz_lose(v: Dictionary) -> ArrayMesh:
	if _lose.is_empty(): for m: ShaderMaterial in [fest, glas]: var q := m.duplicate() as ShaderMaterial; q.set_shader_parameter("lose", true); _lose.append(q)
	return vorschau(v, _lose)
## Netz einer Vorlage für die Vorschau, Ursprung in der Mitte unten
static func vorschau(v: Dictionary, farbig: Array = []) -> ArrayMesh:
	if not _probe: _probe = _neue_probe()
	var e := _netz_an(v, _probe); while not netz_weiter(e, 1000000): pass
	return netz_fertig(e, farbig)
## Dasselbe über mehrere Bilder verteilt: vorschau_langsam, netz_weiter bis true, netz_fertig. Immer nur eines auf einmal
static var _probe2: Welt = null
static func vorschau_langsam(v: Dictionary) -> Dictionary: _probe2 = _neue_probe() if not _probe2 else _probe2; return _netz_an(v, _probe2)
static func _neue_probe() -> Welt: var u := Welt.new(); u.S.resize(NN * NY); u.S.fill(255); u.M.resize(NN * NY); return u
static func _netz_an(v: Dictionary, u: Welt) -> Dictionary:
	var g: int = v.g; var h: int = mini(v.h, NY - 12)
	for y in h:
		for z in g:
			for x in g:
				var j := x + z * g + y * g * g; var i := x + 8 + (z + 8) * N + (y + 8) * NN; u.S[i] = v.s[j]; u.M[i] = v.m[j]
	return {"u": u, "g": g, "h": h, "k": 0, "ve": PackedVector3Array(), "no": PackedVector3Array(), "co": PackedColorArray(), "uv": PackedVector2Array(), "ix": PackedInt32Array(), "gx": PackedInt32Array()}
static func netz_weiter(e: Dictionary, us: int) -> bool:
	var t0 := Time.get_ticks_usec(); var u: Welt = e.u; var g: int = e.g; var h: int = e.h; var o := Vector3(8 + g / 2, 9, 8 + g / 2) * V + O; var bg := (g + 8) / 8 + 1; var ges := ((h + 8) / 8 + 1) * bg * bg; var ve: PackedVector3Array = e.ve; var no: PackedVector3Array = e.no; var co: PackedColorArray = e.co; var uv: PackedVector2Array = e.uv; var ix: PackedInt32Array = e.ix; var gx: PackedInt32Array = e.gx
	while e.k < ges:
		var b: int = e.k; e.k += 1; var t: Variant = u._teilnetz(b % bg, b / (bg * bg), (b / bg) % bg)
		if t != null:
			var k := ve.size()
			for p: Vector3 in t[0]: ve.append(p - o)
			no.append_array(t[1]); co.append_array(t[2]); uv.append_array(t[3])
			for q: int in t[4]: ix.append(q + k)
			for q: int in t[5]: gx.append(q + k)
		if Time.get_ticks_usec() - t0 > us: break
	e.ve = ve; e.no = no; e.co = co; e.uv = uv; e.ix = ix; e.gx = gx
	if e.k < ges: return false
	netz_ab(e); return true
## Probewelt wieder leeren, auch wenn das Netz nicht fertig wurde
static func netz_ab(e: Dictionary) -> void:
	var u: Welt = e.u; var g: int = e.g
	for y in e.h:
		for z in g:
			for x in g: u.S[x + 8 + (z + 8) * N + (y + 8) * NN] = 255
static func netz_fertig(e: Dictionary, farbig: Array = []) -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = e.ve; a[Mesh.ARRAY_NORMAL] = e.no; var m := ArrayMesh.new(); var ix: PackedInt32Array = e.ix; var gx: PackedInt32Array = e.gx
	if farbig.is_empty(): ix.append_array(gx); gx.clear()
	else: a[Mesh.ARRAY_COLOR] = e.co; a[Mesh.ARRAY_TEX_UV] = e.uv
	for q: Array in [[ix, 0], [gx, 1]]:
		if q[0].size():
			a[Mesh.ARRAY_INDEX] = q[0]; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			if farbig: m.surface_set_material(m.get_surface_count() - 1, farbig[q[1]])
	return m
func _gebaut(i: int) -> bool: return S[i] < 128 and GEB[M[i]]
## Vorlage aufstellen, um Viertel gedreht. tausch: Material -> Material
func stemple(v: Dictionary, p: Vector3, viertel: int, tausch: Dictionary, probe := false) -> int:
	var g: int = v.g; var h: int = v.h; var ha := g / 2; var c := Vector3i(((p - O) / V).round()); var y0 := c.y - 1; var s2: PackedByteArray = v.s; var m2: PackedByteArray = v.m; var neu := 0; var a := Vector3i(maxi(1, c.x - ha), maxi(1, y0), maxi(1, c.z - ha)); var b := Vector3i(mini(N - 2, c.x + ha), mini(NY - 3, y0 + h - 1), mini(N - 2, c.z + ha))
	if b.x < a.x or b.y < a.y or b.z < a.z: return 0
	if not probe: _merke(maxi(1, a.x - 3), maxi(1, a.y - 12), maxi(1, a.z - 3), mini(N - 2, b.x + 3), mini(NY - 3, b.y + 3), mini(N - 2, b.z + 3))
	for y in range(a.y, b.y + 1):
		for z in range(a.z, b.z + 1):
			for x in range(a.x, b.x + 1):
				var u := x - c.x; var w := z - c.z
				match viertel & 3:
					1: var t := u; u = -w; w = t
					2: u = -u; w = -w
					3: var t := u; u = w; w = -t
				var j := u + ha + (w + ha) * g + (y - y0) * g * g; var s := s2[j]; if s > 254: continue
				var i := x + z * N + y * NN; if s >= S[i]: continue
				if s < 128:
					if S[i] > 127: neu += 1
					if not probe: M[i] = tausch.get(m2[j], m2[j])
				if not probe: S[i] = s
	# Fundament: Wände am Hang nach unten verlängern, bis Boden kommt
	if not probe:
		for z in range(a.z, b.z + 1):
			for x in range(a.x, b.x + 1):
				var u := x - c.x; var w := z - c.z
				match viertel & 3:
					1: var t := u; u = -w; w = t
					2: u = -u; w = -w
					3: var t := u; u = w; w = -t
				var j := u + ha + (w + ha) * g; var tief_y := 1; while tief_y < 6 and tief_y < h and s2[j + tief_y * g * g] > 254: tief_y += 1
				if tief_y >= mini(6, h): continue
				var s := 255; var mm := 0
				for q in range(tief_y, mini(tief_y + 3, h)): if s2[j + q * g * g] < s: s = s2[j + q * g * g]; mm = m2[j + q * g * g]
				for y in range(y0 + tief_y, maxi(2, a.y - 9), -1):
					var i := x + z * N + y * NN; if S[i] < 128 and not GEB[M[i]] or S[i] < 60: break
					if s < S[i]:
						if s < 128 and S[i] > 127: neu += 1; M[i] = tausch.get(mm, mm)
						S[i] = s
	if not probe: a.y = maxi(1, a.y - 9); glaette(a - Vector3i.ONE * 3, b + Vector3i.ONE * 3); _melde(Vector3i(maxi(1, a.x - 3), maxi(1, a.y - 3), maxi(1, a.z - 3)), Vector3i(mini(N - 2, b.x + 3), mini(NY - 3, b.y + 3), mini(N - 2, b.z + 3)))
	return neu
## Für tools/packen.py: roh, Ecken auf 1/256 Zelle, Farben und Richtungen gerundet
func sichern(pfad: String) -> void:
	var L := []; L.resize(_block.size()); var q := Vector3.ONE / 256; var um := Transform3D(Basis.from_scale(Vector3.ONE * V), O).affine_inverse()
	for i in L.size():
		if _block[i] == null: continue
		var t: Array = _block[i].duplicate(); var v: PackedVector3Array = um * (t[0] as PackedVector3Array); var n: PackedVector3Array = t[1].duplicate(); var c: PackedColorArray = t[2].duplicate(); var u: PackedVector2Array = t[3].duplicate()
		for k in v.size(): v[k] = v[k].snapped(q); n[k] = n[k].snapped(Vector3.ONE / 32); c[k] = Color(snappedf(c[k].r, 1 / 128.0), snappedf(c[k].g, 1 / 128.0), snappedf(c[k].b, 1 / 128.0), snappedf(c[k].a, 1 / 64.0)); u[k] = u[k].snapped(Vector2.ONE / 32)
		L[i] = [v, n, c, u, t[4], t[5]]
	var f := FileAccess.open(pfad, FileAccess.WRITE); f.store_buffer(S); f.store_buffer(M); f.store_buffer(var_to_bytes([L, fern]))
## Nur die veränderten Teile speichern, und davon nur neu lesen, was sich seit dem letzten Mal geändert hat
var _geaendert := {}               # Teilnetz -> Bytes (S und M)
var _offen := {}
func _lies(b: int) -> PackedByteArray:
	var x := b % B * 8; var z := (b / B) % B * 8; var y := b / (B * B) * 8; var o := PackedByteArray()
	for j in 8: for k in 8: var i := x + (z + k) * N + (y + j) * NN; o.append_array(S.slice(i, i + 8))
	for j in 8: for k in 8: var i := x + (z + k) * N + (y + j) * NN; o.append_array(M.slice(i, i + 8))
	return o
## Teilnetz-Nummer im Fenster <-> feste Nummer in der Welt. Auf der Heimatinsel sind beide gleich, damit alte Spielstände passen
func _key(b: int) -> int:
	if ecke == Vector2i.ZERO: return b
	var x := b % B + ecke.x * 4; var z := (b / B) % B + ecke.y * 4; var y := b / (B * B)
	return x + z * B + y * B * B if x >= 0 and z >= 0 and x < B and z < B else 1 << 40 | y << 32 | (x + 32768) << 16 | (z + 32768)
func _lokal(k: int) -> int:
	var x := k % B; var z := (k / B) % B; var y := k / (B * B)
	if k >> 40: x = (k >> 16 & 65535) - 32768; z = (k & 65535) - 32768; y = k >> 32 & 15
	elif ecke == Vector2i.ZERO: return k
	x -= ecke.x * 4; z -= ecke.y * 4; return x + z * B + y * B * B if x >= 0 and z >= 0 and x < B and z < B else -1
func _schreib(b: int, o: PackedByteArray) -> void:
	wandel += 1
	var x := b % B * 8; var z := (b / B) % B * 8; var y := b / (B * B) * 8; var q := 0
	for j in 8:
		for k in 8:
			var i := x + (z + k) * N + (y + j) * NN
			for l in 8: S[i + l] = o[q]; M[i + l] = o[q + 512]; q += 1
	_melde(Vector3i(x, y, z), Vector3i(x + 7, y + 7, z + 7))
var _fern_neu := false            # ferne Inseln verändert?
func sammle() -> void:
	for k: int in _offen: var b := _lokal(k); if b >= 0: _geaendert[k] = _lies(b); _fern_neu = _fern_neu or k >> 40 > 0
	_offen.clear()
## Heimatinsel in die eine Datei, alles andere in die zweite, die nur bei Änderungen geschrieben wird
func stand_sichern(pfad: String, weite := "") -> void:
	sammle(); var f := FileAccess.open_compressed(pfad, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD); if not f: return
	var L := _geaendert.keys().filter(func(k: int) -> bool: return k < 65536); f.store_32(L.size())
	for b: int in L: f.store_16(b); f.store_buffer(_geaendert[b])
	if weite == "" or not _fern_neu: return
	f = FileAccess.open_compressed(weite, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD); if not f: return
	L = _geaendert.keys().filter(func(k: int) -> bool: return k > 65535); f.store_32(L.size()); _fern_neu = false
	for b: int in L: f.store_64(b); f.store_buffer(_geaendert[b])
func weite_laden(pfad: String) -> void:
	var f := FileAccess.open_compressed(pfad, FileAccess.READ, FileAccess.COMPRESSION_ZSTD); if not f: return
	for i in f.get_32(): var k := f.get_64(); var o := f.get_buffer(1024); if o.size() == 1024 and k >> 40: _geaendert[k] = o
func stand_laden(pfad: String) -> bool:
	var f := FileAccess.open_compressed(pfad, FileAccess.READ, FileAccess.COMPRESSION_ZSTD); if not f: return false
	for i in f.get_32(): var b := f.get_16(); var o := f.get_buffer(1024); if o.size() == 1024: _geaendert[b] = o; _schreib(b, o)
	return true

## Rückgängig: vor jeder Aktion ein neues Blatt, darauf die alten Teile
var rueck: Array = []
func rueck_neu(lager: Dictionary) -> void:
	if rueck.size() and rueck[-1].t.is_empty(): rueck.pop_back()
	rueck.append({"t": {}, "lager": lager.duplicate()}); if rueck.size() > 12: rueck.pop_front()
func rueck_nimm() -> Dictionary:
	while rueck.size() and rueck[-1].t.is_empty(): rueck.pop_back()
	if rueck.is_empty(): return {}
	var r: Dictionary = rueck.pop_back()
	for k: int in r.t:
		var b := _lokal(k); if b < 0: _geaendert[k] = r.t[k]; _fern_neu = true; continue
		_schreib(b, r.t[k]); _offen[k] = true
	return r
func _merke(x0: int, y0: int, z0: int, x1: int, y1: int, z1: int) -> void:
	for y in range(y0 >> 3, (y1 >> 3) + 1):
		for z in range(z0 >> 3, (z1 >> 3) + 1):
			for x in range(x0 >> 3, (x1 >> 3) + 1):
				var b := x + z * B + y * B * B; var k := _key(b); _offen[k] = true
				if rueck.size() and not rueck[-1].t.has(k): rueck[-1].t[k] = _lies(b)
var wandel := 0                   # zählt jede Änderung am Boden, damit sich andere etwas merken können
func alles() -> void: for i in _block.size(): _schmutz[i] = true

# ---------- Abfragen (Meter) ----------
func abstand(p: Vector3) -> float:
	var q := (p - O) / V; if q.y >= NY - 1.01 or q.x < 0 or q.z < 0 or q.x > N - 1 or q.z > N - 1: return 1.2
	q = q.clamp(Vector3.ZERO, Vector3(N - 1.01, NY - 1.01, N - 1.01)); var x := int(q.x); var y := int(q.y); var z := int(q.z); var u := q.x - x; var v := q.y - y; var w := q.z - z; var i := x + z * N + y * NN
	var a := lerpf(lerpf(S[i], S[i + 1], u), lerpf(S[i + N], S[i + N + 1], u), w); i += NN
	var b := lerpf(lerpf(S[i], S[i + 1], u), lerpf(S[i + N], S[i + N + 1], u), w)
	return (lerpf(a, b, v) - 128) / K * V
func normale(p: Vector3) -> Vector3:
	var e := .3; var g := Vector3(abstand(p + Vector3(e, 0, 0)) - abstand(p - Vector3(e, 0, 0)), abstand(p + Vector3(0, e, 0)) - abstand(p - Vector3(0, e, 0)), abstand(p + Vector3(0, 0, e)) - abstand(p - Vector3(0, 0, e)))
	return g.normalized() if g.length_squared() > 1e-8 else Vector3.UP
## Liegt der Ort im Fenster, das gerade im Speicher ist?
static func drin(p: Vector3, rand := 2.0) -> bool: return p.x > O.x + rand and p.z > O.z + rand and p.x < O.x + N * V - rand and p.z < O.z + N * V - rand
func stoff(p: Vector3) -> int:
	var q := ((p - O) / V).round().clamp(Vector3.ZERO, Vector3(N - 1, NY - 1, N - 1)); var i := int(q.x) + int(q.z) * N + int(q.y) * NN
	if S[i] < 128: return M[i]
	var b := 0; var bs := 999
	for o: int in [-1, 1, -N, N, -NN, NN]:
		var j := i + o
		if j >= 0 and j < S.size() and S[j] < 128 and S[j] < bs: bs = S[j]; b = M[j]
	return b
## Strahl: gibt Treffer oder null
func strahl(a: Vector3, r: Vector3, weit := 12.0) -> Variant:
	var t := 0.0
	while t < weit:
		var p := a + r * t; var d := abstand(p)
		if d < .02: return p
		t += maxf(.07, d * .75)
	return null
func boden(x: float, z: float, von := 25.0) -> float:
	var h: Variant = strahl(Vector3(x, von, z), Vector3.DOWN, von); return h.y if h != null else 0.0

# ---------- Formen ----------
## Abstand einer Form in Zellen. f: Art, a, b (Zellen), r, h
static func form(f: String, p: Vector3, a: Vector3, b: Vector3, r: float, h: float) -> float:
	match f:
		"strang": var e := b - a; var t := clampf((p - a).dot(e) / maxf(.001, e.length_squared()), 0, 1); return p.distance_to(a + e * t) - r
		"kuppel":
			var q := p - a; var st := b.y - a.y; if st < .1 or absf(st - 1) < .02: return maxf(absf(q.length() - h) - r, -q.y - 2.6)
			var k := Vector3(q.x, q.y / st, q.z); var l := k.length(); return maxf(absf((l - h) * l / maxf(.001, Vector3(k.x, k.y / st, k.z).length())) - r, -q.y - 2.6)      # gestreckt oder flach
		"wand":
			var e := Vector2(b.x - a.x, b.z - a.z); var q := Vector2(p.x - a.x, p.z - a.z); var t := clampf(q.dot(e) / maxf(.001, e.length_squared()), 0, 1); var y := p.y - lerpf(a.y, b.y, t)
			var u := q.distance_to(e * t) - r * .2; var w := maxf(-y - 2.0, y - h + r * .8); return Vector2(maxf(u, 0), maxf(w, 0)).length() + minf(maxf(u, w), 0) - r * .8
		"bruecke":
			var e := Vector2(b.x - a.x, b.z - a.z); var q := Vector2(p.x - a.x, p.z - a.z); var l := maxf(.01, e.length()); var t := clampf(q.dot(e) / (l * l), 0, 1); var y := p.y - (lerpf(a.y, b.y, t) + l * .13 * 4 * t * (1 - t) - r * .6)
			var u := q.distance_to(e * t) - h; var w := absf(y) - r * .4; return Vector2(maxf(u, 0), maxf(w, 0)).length() + minf(maxf(u, w), 0) - r * .6
		"ring":      # Ringmauer: b.x - a.x ist der Radius, a.y der Fuß
			var q := p - a; var u := absf(Vector2(q.x, q.z).length() - (b.x - a.x)) - r * .2; var w := maxf(-q.y, q.y - h + r * .8); return Vector2(maxf(u, 0), maxf(w, 0)).length() + minf(maxf(u, w), 0) - r * .8
		"rampe":      # wie die Brücke, nur gerade
			var e := Vector2(b.x - a.x, b.z - a.z); var q := Vector2(p.x - a.x, p.z - a.z); var t := clampf(q.dot(e) / maxf(.01, e.length_squared()), 0, 1); var y := p.y - (lerpf(a.y, b.y, t) - r * .6)
			var u := q.distance_to(e * t) - h; var w := absf(y) - r * .4; return Vector2(maxf(u, 0), maxf(w, 0)).length() + minf(maxf(u, w), 0) - r * .6
		"platte":      # runde Scheibe, a liegt auf der Oberseite, h ist der Radius
			var q := p - a; var u := Vector2(q.x, q.z).length() - h + r * .6; var w := absf(q.y + r) - r * .4; return Vector2(maxf(u, 0), maxf(w, 0)).length() + minf(maxf(u, w), 0) - r * .6
		"bogenwand":      # Mauer auf einem Kreisbogen. b roh: Radius, halber Winkel, Richtung
			var q := p - a; var wi := clampf(wrapf(atan2(q.z, q.x) - b.z, -PI, PI), -b.y, b.y); var u := Vector2(q.x - cos(b.z + wi) * b.x, q.z - sin(b.z + wi) * b.x).length() - r * .2; var w := maxf(-q.y - 2.0, q.y - h + r * .8); return Vector2(maxf(u, 0), maxf(w, 0)).length() + minf(maxf(u, w), 0) - r * .8
		"zinnen":      # Wand mit runden Zinnen obenauf
			var e := Vector2(b.x - a.x, b.z - a.z); var l := maxf(.01, e.length()); e /= l; var q := Vector2(p.x - a.x, p.z - a.z); var s := q.dot(e); var v := q.cross(e); var y := p.y - lerpf(a.y, b.y, clampf(s / l, 0, 1))
			var n := maxi(1, roundi(l / 4.4)); return minf(form("wand", p, a, b, r, h), Vector3(s - clampf(roundf(s / l * n), 0, n) * l / n, y - h - .5, v).length() - r * 1.35)
		"tor":      # Torbogen: zwei runde Pfeiler und ein Halbkreis darüber
			var e := Vector2(b.x - a.x, b.z - a.z); var l := maxf(.01, e.length()); e /= l; var q := Vector2(p.x - a.x, p.z - a.z); var x := q.dot(e) - l * .5; var y := p.y - (a.y + b.y) * .5; var hs := maxf(1.0, h - l * .5)
			var u := absf(absf(x) - l * .5) if y < hs else absf(Vector2(x, y - hs).length() - l * .5); return maxf(Vector2(u, q.cross(e)).length() - r, -y - 3.0)
		"treppe":      # b.y gegen a.y bestimmt die Stufen, etwa eine Zelle hoch
			var e := Vector2(b.x - a.x, b.z - a.z); var l := maxf(.01, e.length()); e /= l; var q := Vector2(p.x - a.x, p.z - a.z); var s := q.dot(e); var n := maxi(1, roundi(absf(b.y - a.y))); var t := clampf(s / l, 0, 1); var st := floorf(minf(t, .999) * n)
			return maxf(maxf(absf(q.cross(e)) - h, maxf(-s, s - l)), maxf(p.y - lerpf(a.y, b.y, (st + (1.0 if b.y > a.y else 0.0)) / n), lerpf(a.y, b.y, t) - 2.6 - p.y))
		"haus":      # Rundhaus: Wand und Dach mit Überstand. b.x - a.x ist der Radius, h die Wandhöhe
			var q := p - a; var l := Vector2(q.x, q.z).length(); var R := b.x - a.x; var u := absf(l - R) - r * .2; var w := maxf(-q.y - 2.0, q.y - h); var S := R * 1.2 + 1.4
			return minf(Vector2(maxf(u, 0), maxf(w, 0)).length() + minf(maxf(u, w), 0) - r * .8, maxf(absf(Vector2(l, q.y - h + sqrt(S * S - (R + 1.2) * (R + 1.2))).length() - S) - r, h - .7 - q.y))
		"zelt":      # hohler Kegel, h ist die Spitze
			var q := p - a; var R := b.x - a.x; return maxf(absf((Vector2(q.x, q.z).length() * h + q.y * R - R * h) / sqrt(h * h + R * R)) - r, -q.y - 2.4)
		"kegel":
			var q := p - a; var R := b.x - a.x; return maxf((Vector2(q.x, q.z).length() * h + q.y * R - R * h) / sqrt(h * h + R * R), -q.y - 2.0) - .6
		"schale":      # halbe hohle Kugel, a ist die Mitte des Randes
			var q := p - a; return maxf(absf(q.length() - h) - r, q.y - r * .3)
		"hut":      # Pilzhut, a ist die Mitte der Unterseite
			var q := p - a; var R := b.x - a.x; return maxf((Vector3(q.x / R, q.y / h, q.z / R).length() - 1) * minf(R, h), -q.y)
		"zylinder": var q := p - a; return maxf(Vector2(q.x, q.z).length() - r, maxf(-q.y, q.y - h))
		"wendel":      # freie Wendeltreppe um eine Säule
			var q := Vector2(p.x - a.x, p.z - a.z); var y := p.y - a.y; var l := q.length(); var d := maxf(l - .95, maxf(-y - 2.6, y - h - 1.0)); if l > 7.5: return maxf(d, l - 5.8)
			var g := fposmod(atan2(q.y, q.x) - atan2(b.z - a.z, b.x - a.x), TAU) / TAU * STEIG; var e := fposmod(y - g + STEIG * .5, STEIG) - STEIG * .5
			if y - e < h + .2 and y - e > -1.0: d = minf(d, maxf(absf(e) - .9, l - 5.8))
			return d
		"rutsche":      # offene halbe Röhre, h ist der Radius
			var e := b - a; var l := maxf(.01, e.length()); var t := (p - a).dot(e) / l; var q := p - a - e / l * t; return maxf(maxf(absf(q.length() - h) - r, q.y - r * .3), maxf(-t, t - l))
		"tunnel":      # zum Ausbohren: Röhre mit flachem Boden, h ist der Radius
			var e := b - a; var l := maxf(.01, e.length()); var t := clampf((p - a).dot(e) / l, 0, l); var q := p - a - e / l * t; return maxf(q.length() - h, -q.y - h * .72)
		"turm":
			# Hohler Turm mit Wendelrampe, Türöffnung und Aussichtsplatte. b zeigt zur Tür
			var q := Vector2(p.x - a.x, p.z - a.z); var y := p.y - a.y; var l := q.length(); var wand := maxf(absf(l - 5.8) - r, maxf(-y - 2.6, y - h - 2.4)); var tuer := Vector2(b.x - a.x, b.z - a.z).normalized() * 5.8
			wand = maxf(wand, 2.9 - Vector3(q.x - tuer.x, y - 2.3, q.y - tuer.y).length()); var d := maxf(l - .75, maxf(-y - 2.6, y - h))
			if l < 6.2:
				var g := fposmod(atan2(q.y, q.x) - atan2(tuer.y, tuer.x) - .75, TAU) / TAU * STEIG; var e := fposmod(y - g + STEIG * .5, STEIG) - STEIG * .5
				if y - e < h + .2 and y - e > -1.0: d = minf(d, maxf(absf(e) - .85, l - 5.8))
				if fposmod(g - fposmod(h, STEIG), STEIG) < STEIG * .42: d = minf(d, maxf(absf(y - h) - .85, l - 5.8))
				d = minf(d, maxf(absf(y + .6) - 1.0, l - 5.8))
			return minf(wand, d)
		"roehre":
			var e := b - a; var l := maxf(.01, e.length()); var t := (p - a).dot(e) / l; return maxf(absf(p.distance_to(a + e / l * t) - (h if h > 0 else 3.95)) - r, maxf(-t, t - l))
	return 99.0
const STEIG := 8.6                 # Zellen je Umdrehung der Wendelrampe
static func rahmen(f: String, a: Vector3, b: Vector3, r: float, h: float) -> AABB:
	var g := r + 3.2
	match f:
		"kuppel": var st := b.y - a.y; return AABB(a - Vector3(h + g, 6, h + g), Vector3((h + g) * 2, h * (st if st > .1 else 1.0) + g + 6, (h + g) * 2))
		"bogenwand": var q := b.x + g; return AABB(a - Vector3(q, 5, q), Vector3(q * 2, h + g + 5, q * 2))
		"zinnen", "tor": var k := AABB(a, Vector3.ZERO).expand(b); return AABB(k.position - Vector3(g, 5, g), k.size + Vector3(g * 2, h + g + 7, g * 2))
		"haus", "zelt", "kegel": var q := b.x - a.x + g + 2; return AABB(a - Vector3(q, 5, q), Vector3(q * 2, h + g + 5 + (q * .6 if f == "haus" else 1.0), q * 2))
		"schale": return AABB(a - Vector3.ONE * (h + g), Vector3((h + g) * 2, h + g + 2, (h + g) * 2))
		"hut": var q := b.x - a.x + 3; return AABB(a - Vector3(q, 2, q), Vector3(q * 2, h + 5, q * 2))
		"zylinder": return AABB(a - Vector3(g, 2, g), Vector3(g * 2, h + 4, g * 2))
		"wendel": return AABB(a - Vector3(6 + g, 5, 6 + g), Vector3((6 + g) * 2, h + 9, (6 + g) * 2))
		"rutsche", "tunnel": return AABB(a, Vector3.ZERO).expand(b).grow(h + g)
		"wand": var k := AABB(a, Vector3.ZERO).expand(b); return AABB(k.position - Vector3(g, 5, g), k.size + Vector3(g * 2, h + g + 5, g * 2))
		"bruecke": var k := AABB(a, Vector3.ZERO).expand(b); var l := Vector2(b.x - a.x, b.z - a.z).length() * .13; return AABB(k.position - Vector3(h + g, g + 1, h + g), k.size + Vector3((h + g) * 2, l + g * 2 + 1, (h + g) * 2))
		"ring": var q := b.x - a.x + g; return AABB(a - Vector3(q, 1, q), Vector3(q * 2, h + g + 1, q * 2))
		"rampe", "treppe": var k := AABB(a, Vector3.ZERO).expand(b); return AABB(k.position - Vector3(h + g, g + 1, h + g), k.size + Vector3((h + g) * 2, g * 2 + 1, (h + g) * 2))
		"platte": return AABB(a - Vector3(h + g, r * 2 + 3, h + g), Vector3((h + g) * 2, r * 2 + 6, (h + g) * 2))
		"turm": return AABB(a - Vector3(6 + g, 6, 6 + g), Vector3((6 + g) * 2, h + 12, (6 + g) * 2))
		"roehre": return AABB(a, Vector3.ZERO).expand(b).grow(maxf(4, h) + g)
	return AABB(a, Vector3.ZERO).expand(b).grow(g)

## Wie weich eine Form in ihre Umgebung übergeht. Freihand verschmilzt, Wände und Kuppeln behalten eine klare Kante
const WEICH := {"strang": 44, "roehre": 30}
## Trägt eine Schicht der Form auf (y in Zellen). Rückgabe: neu gefüllte Zellen
func auftrag(f: String, a: Vector3, b: Vector3, r: float, h: float, m: int, y0: int, y1: int) -> int:
	var k := rahmen(f, a, b, r, h); var x0 := maxi(1, floori(k.position.x)); var x1 := mini(N - 2, ceili(k.end.x)); var z0 := maxi(1, floori(k.position.z)); var z1 := mini(N - 2, ceili(k.end.z)); y0 = maxi(1, y0); y1 = mini(NY - 3, y1); var neu := 0; var klar := KLAR[m] == 1; var hohl := f in ["roehre", "rutsche"]; var hr := h if h > 0 else 3.95; var ww: int = WEICH.get(f, 18); var e := b - a; var el := maxf(.01, e.length()); e /= el
	if y1 < y0 or x1 < x0 or z1 < z0: return 0
	_merke(x0, y0, z0, x1, y1, z1); var lx := 999; var ly := 999; var lz := 999; var hx := -1; var hy := -1; var hz := -1
	for y in range(y0, y1 + 1):
		for z in range(z0, z1 + 1):
			var i := x0 + z * N + y * NN
			for x in range(x0, x1 + 1):
				if f == "turm" and S[i] < 170 and not GEB[M[i]]:      # Türme am Hang: drinnen ist der Berg weg
					var c := minf(5.7 - r - Vector2(x - a.x, z - a.z).length(), minf(y - a.y + .1, a.y + h + 2.0 - y)); if c > -1.0: S[i] = maxi(S[i], clampi(int(128 + c * K), 0, 255))
				var d := form(f, Vector3(x, y, z), a, b, r, h)
				if d < 3.0:
					var n := maxi(1, int(128 + d * K)); var v := S[i]; var w := mini(n, v)
					if M[i] != m or v > 127: var q := maxi(0, ww - absi(n - v)); if M[i] != m: w = maxi(1, w - q * q / (ww * 4))
					if w < v:
						if v > 127 and w < 128: neu += 1; M[i] = m
						elif n < v and n < 150 and (not klar or GEB[M[i]]): M[i] = m
						S[i] = w
						if w < 170: lx = mini(lx, x); hx = maxi(hx, x); ly = mini(ly, y); hy = maxi(hy, y); lz = mini(lz, z); hz = maxi(hz, z)
				if hohl:      # Röhren bohren sich durch Berge
					var t := (Vector3(x, y, z) - a).dot(e); var c := hr - r - Vector3(x, y, z).distance_to(a + e * t); c = minf(c, minf(t + 1.0, el + 1.0 - t))
					if c > -3.0: S[i] = maxi(S[i], clampi(int(128 + c * K), 0, 255))
				i += 1
	if hohl: _melde(Vector3i(x0, y0, z0), Vector3i(x1, y1, z1))
	elif hx >= 0: _melde(Vector3i(lx, ly, lz), Vector3i(hx, hy, hz))
	return neu

## Saugt eine Kugel heraus. Rückgabe: Menge je Material
func saug(p: Vector3, r: float) -> Dictionary:
	var c := (p - O) / V; r /= V; var o := {}; var g := int(r) + 3; var x0 := maxi(1, int(c.x) - g); var x1 := mini(N - 2, int(c.x) + g); var y0 := maxi(5, int(c.y) - g); var y1 := mini(NY - 3, int(c.y) + g); var z0 := maxi(1, int(c.z) - g); var z1 := mini(N - 2, int(c.z) + g)
	if y1 < y0 or x1 < x0 or z1 < z0: return o
	_merke(x0, y0, z0, x1, y1, z1); var lx := 999; var ly := 999; var lz := 999; var hx := -1; var hy := -1; var hz := -1
	for y in range(y0, y1 + 1):
		for z in range(z0, z1 + 1):
			var i := x0 + z * N + y * NN; var e := (z - c.z) * (z - c.z) + (y - c.y) * (y - c.y)
			for x in range(x0, x1 + 1):
				var d := sqrt(e + (x - c.x) * (x - c.x)) - r
				if d < 3.0:
					var n := clampi(int(128 - d * K), 0, 255); var v := S[i]
					if n > v:
						if v < 128 and n > 127: o[M[i]] = o.get(M[i], 0) + 1
						S[i] = n
						if v < 170: lx = mini(lx, x); hx = maxi(hx, x); ly = mini(ly, y); hy = maxi(hy, y); lz = mini(lz, z); hz = maxi(hz, z)
				i += 1
	if hx >= 0: _melde(Vector3i(lx, ly, lz), Vector3i(hx, hy, hz))
	return o

## Gegenteil von auftrag: nimmt eine Schicht der Form weg. Rückgabe: Menge je Material
func abtrag(f: String, a: Vector3, b: Vector3, r: float, h: float, y0: int, y1: int) -> Dictionary:
	var k := rahmen(f, a, b, r, h); var x0 := maxi(1, floori(k.position.x)); var x1 := mini(N - 2, ceili(k.end.x)); var z0 := maxi(1, floori(k.position.z)); var z1 := mini(N - 2, ceili(k.end.z)); y0 = maxi(5, y0); y1 = mini(NY - 3, y1); var o := {}
	if y1 < y0 or x1 < x0 or z1 < z0: return o
	_merke(x0, y0, z0, x1, y1, z1); var an := false
	for y in range(y0, y1 + 1):
		for z in range(z0, z1 + 1):
			var i := x0 + z * N + y * NN
			for x in range(x0, x1 + 1):
				var v := S[i]
				if v < 255:
					var d := form(f, Vector3(x, y, z), a, b, r, h)
					if d < 3.0:
						var n := clampi(int(128 - d * K), 0, 255)
						if n > v:
							if v < 128 and n > 127: o[M[i]] = o.get(M[i], 0) + 1
							S[i] = n; an = true
				i += 1
	if an: _melde(Vector3i(x0, y0, z0), Vector3i(x1, y1, z1))
	return o
## Kneten mit einem weichen Pinsel: glaetten, heben, senken, ebnen (auf Höhe hy), faerben (mit m). Rückgabe: {neu, weg} je Material
func knete_pinsel(art: String, p: Vector3, rad: float, stark: float, hy := 0.0, m := 0) -> Dictionary:
	var c := (p - O) / V; rad /= V; hy = (hy - O.y) / V; var g := ceili(rad) + 1; var x0 := maxi(2, int(c.x) - g); var x1 := mini(N - 3, int(c.x) + g + 1); var y0 := maxi(6, int(c.y) - g); var y1 := mini(NY - 4, int(c.y) + g + 1); var z0 := maxi(2, int(c.z) - g); var z1 := mini(N - 3, int(c.z) + g + 1); var neu := {}; var weg := {}
	if y1 < y0 or x1 < x0 or z1 < z0: return {"neu": neu, "weg": weg}
	_merke(x0, y0, z0, x1, y1, z1); var alt := PackedByteArray()
	if art == "glaetten": alt = S.slice((y0 - 1) * NN, (y1 + 2) * NN)
	var o0 := (y0 - 1) * NN; var r2 := rad * rad; var halt := 0.0
	if art == "glaetten":      # Mittelwerte allein fressen dünne Wände auf: den Schwund ausrechnen und wieder dazugeben
		var n := 0; var su := 0.0
		for y in range(y0, y1 + 1):
			for z in range(z0, z1 + 1):
				for x in range(x0, x1 + 1):
					var j := x + z * N + y * NN - o0; var v: int = alt[j]; if v < 50 or v > 190 or (y - c.y) * (y - c.y) + (z - c.z) * (z - c.z) + (x - c.x) * (x - c.x) > r2: continue
					n += 1; su += v - (alt[j - 1] + alt[j + 1] + alt[j - N] + alt[j + N] + alt[j - NN] + alt[j + NN]) / 6.0
		if n: halt = clampf(su / n, -24, 24)
	for y in range(y0, y1 + 1):
		for z in range(z0, z1 + 1):
			var e := (y - c.y) * (y - c.y) + (z - c.z) * (z - c.z)
			for x in range(x0, x1 + 1):
				var d2 := (e + (x - c.x) * (x - c.x)) / r2; if d2 >= 1: continue
				var i := x + z * N + y * NN; var v: int = S[i]; var w: float = v; var f := (1 - d2) * (1 - d2) * stark
				match art:
					"glaetten": var j := i - o0; w = lerpf(v, (alt[j - 1] + alt[j + 1] + alt[j - N] + alt[j + N] + alt[j - NN] + alt[j + NN]) / 6.0 + halt, minf(1, f * 1.6)); if w > v and v < 200 and _duenn(i): w = v
					"heben": if v < 250: w = v - f * K
					"senken": w = v + f * K
					"ebnen": w = lerpf(v, clampf(128 + (y - hy) * K, 0, 255), minf(1, f * 1.4))
					"faerben":
						if v < 128 and M[i] != m and d2 < .8: neu[m] = neu.get(m, 0) + 1; M[i] = m
						continue
				var n := clampi(roundi(w), 0, 255); if n == v: continue
				if v > 127 and n < 128:      # neue Zelle: Stoff vom Nachbarn
					var q := 0; for j: int in [i - NN, i + NN, i - 1, i + 1, i - N, i + N]: if S[j] < 128: q = M[j]; break
					if q == 0: continue
					M[i] = q; neu[q] = neu.get(q, 0) + 1
				elif v < 128 and n > 127: weg[M[i]] = weg.get(M[i], 0) + 1
				S[i] = n
	_melde(Vector3i(x0, y0, z0), Vector3i(x1, y1, z1)); return {"neu": neu, "weg": weg}
## Gehört die Zelle zu einer dünnen Schale oder liegt sie direkt daran? Die wird beim Glätten nur gefüllt, nie abgetragen
func _duenn(i: int) -> bool:
	if S[i] > 127:
		var q := 0
		for j: int in [i - NN, i + NN, i - 1, i + 1, i - N, i + N]: if S[j] < 128: q = j; break
		if q == 0: return false
		i = q
	for d: int in [1, N, NN]:
		var l := 1; var j := i + d
		while l < 5 and S[j] < 128: l += 1; j += d
		j = i - d
		while l < 5 and S[j] < 128: l += 1; j -= d
		if l < 4: return true
	return false
func _von_hand(i: int) -> bool: return S[i] < 128 and (GEB[M[i]] == 1 or M[i] > 0 and M[i] < 4 and not _natur(i % N, i / NN, (i / N) % N, M[i]))
## Das ganze gebaute Ding, zu dem die Stelle p gehört, als Vorlage. null: nichts Gebautes. Zu groß: {"gross": true}
func ding(p: Vector3, mind := 8, weit := 24) -> Variant:
	var e: Variant = ding_suche(p, mind, weit); if e == null: return null
	while not ding_weiter(e, 1000000): pass
	return ding_fertig(e)
## Dasselbe über mehrere Bilder verteilt, damit es am Handy nicht hakt: suchen, weiter bis true, fertig
func ding_suche(p: Vector3, mind := 8, weit := 24) -> Variant:
	var c := Vector3i(((p - O) / V).round()); var start := -1; var bd := 99.0
	for y in range(-2, 3): for z in range(-2, 3): for x in range(-2, 3):
		var q := c + Vector3i(x, y, z); if q.x < 3 or q.z < 3 or q.y < 3 or q.x > N - 4 or q.z > N - 4 or q.y > NY - 5: continue
		var i := q.x + q.z * N + q.y * NN; var d := Vector3(x, y, z).length_squared(); if d < bd and _von_hand(i): bd = d; start = i
	if start < 0: return null
	return {"da": {start: true}, "L": PackedInt32Array([start]), "k": 0, "lo": Vector3i(999, 999, 999), "hi": Vector3i.ZERO, "rand": {}, "zahl": {}, "mind": mind, "weit": weit, "gross": false}
func ding_weiter(e: Dictionary, us: int) -> bool:
	var t := Time.get_ticks_usec(); var da: Dictionary = e.da; var L: PackedInt32Array = e.L; var k: int = e.k; var lo: Vector3i = e.lo; var hi: Vector3i = e.hi; var rand: Dictionary = e.rand; var zahl: Dictionary = e.zahl; var weit: int = e.weit
	while k < L.size():
		if k % 64 == 0 and Time.get_ticks_usec() - t > us: e.L = L; e.k = k; e.lo = lo; e.hi = hi; return false
		var i := L[k]; k += 1; var x := i % N; var z := (i / N) % N; var y := i / NN; lo = Vector3i(mini(lo.x, x), mini(lo.y, y), mini(lo.z, z)); hi = Vector3i(maxi(hi.x, x), maxi(hi.y, y), maxi(hi.z, z)); zahl[M[i]] = zahl.get(M[i], 0) + 1
		if hi.x - lo.x > weit * 2 or hi.z - lo.z > weit * 2 or L.size() > 13000: e.gross = true; return true
		if x < 3 or z < 3 or y < 3 or x > N - 4 or z > N - 4 or y > NY - 5: continue
		for j: int in [i - 1, i + 1, i - N, i + N, i - NN, i + NN]:
			if da.has(j): continue
			if S[j] > 127: rand[j] = true; continue
			if _von_hand(j): da[j] = true; L.append(j)
	e.L = L; e.lo = lo; e.hi = hi; return true
func ding_fertig(q_: Dictionary) -> Variant:
	if q_.gross: return {"gross": true}
	var L: PackedInt32Array = q_.L; var lo: Vector3i = q_.lo; var hi: Vector3i = q_.hi; var rand: Dictionary = q_.rand; var zahl: Dictionary = q_.zahl; var da: Dictionary = q_.da; if L.size() < q_.mind: return null
	var mx := (lo.x + hi.x) / 2; var mz := (lo.z + hi.z) / 2; var ha := maxi(maxi(hi.x - mx, mx - lo.x), maxi(hi.z - mz, mz - lo.z)) + 2; var g := ha * 2 + 1; var h := hi.y - lo.y + 3; var s2 := PackedByteArray(); s2.resize(g * g * h); s2.fill(255); var m2 := PackedByteArray(); m2.resize(s2.size())
	for e: Array in [L, rand.keys()]: for i: int in e: var x := i % N - mx + ha; var z := (i / N) % N - mz + ha; var y := i / NN - lo.y + 1; var j := x + z * g + y * g * g; s2[j] = S[i]; m2[j] = M[i]
	return {"g": g, "h": h, "s": s2, "m": m2, "n": zahl, "haupt": zahl.keys().reduce(func(o: int, q: int) -> int: return q if zahl[q] > zahl[o] else o, zahl.keys()[0]), "ort": Vector3i(mx, lo.y, mz), "zellen": da.merged(rand)}
## Schneidet eine saubere Öffnung. p: Mitte unten (Tür) oder Mitte (Fenster), d: waagerecht in die Wand hinein, Maße in Metern
func schneide(p: Vector3, d: Vector3, halb: float, hoch: float, tief_: float, rund := false) -> Dictionary:
	var c := (p - O) / V; halb /= V; hoch /= V; tief_ /= V; var o := {}; var g := int(maxf(maxf(halb, tief_), hoch if rund else 1.0)) + 4; var x0 := maxi(1, int(c.x) - g); var x1 := mini(N - 2, int(c.x) + g); var z0 := maxi(1, int(c.z) - g); var z1 := mini(N - 2, int(c.z) + g); var y0 := maxi(5, int(c.y - (halb if rund else 0.0)) - 3); var y1 := mini(NY - 3, int(c.y + (halb if rund else hoch)) + 4)
	if y1 < y0 or x1 < x0 or z1 < z0: return o
	_merke(x0, y0, z0, x1, y1, z1)
	for y in range(y0, y1 + 1):
		for z in range(z0, z1 + 1):
			for x in range(x0, x1 + 1):
				var q := Vector3(x, y, z) - c; var u := absf(q.x * d.z - q.z * d.x); var t := absf(q.x * d.x + q.z * d.z) - tief_; var e := 0.0
				if rund: e = sqrt(u * u + q.y * q.y) - halb
				elif q.y > hoch - halb: e = sqrt(u * u + (q.y - hoch + halb) * (q.y - hoch + halb)) - halb
				else: e = maxf(u - halb, -q.y)
				e = maxf(e, t); if e > 3.0: continue
				var i := x + z * N + y * NN; var n := clampi(int(128 - e * K), 0, 255); var v := S[i]
				if n > v:
					if v < 128 and n > 127: o[M[i]] = o.get(M[i], 0) + 1
					S[i] = n
	_melde(Vector3i(x0, y0, z0), Vector3i(x1, y1, z1)); return o
## Eine Kante beißt ein eckiges Stück heraus, der Rand wird grau. Rückgabe: Zahl der gefressenen Zellen
func beiss(p: Vector3, halb: float) -> int:
	var c := (p - O) / V; halb /= V; var g := int(halb) + 3; var x0 := maxi(2, int(c.x) - g); var x1 := mini(N - 3, int(c.x) + g); var z0 := maxi(2, int(c.z) - g); var z1 := mini(N - 3, int(c.z) + g); var y0 := maxi(8, int(c.y) - g); var y1 := mini(NY - 4, int(c.y) + g); var weg := 0
	if y1 < y0 or x1 < x0 or z1 < z0: return 0
	_merke(x0, y0, z0, x1, y1, z1)
	for y in range(y0, y1 + 1):
		for z in range(z0, z1 + 1):
			for x in range(x0, x1 + 1):
				var e := maxf(absf(x - c.x), maxf(absf(y - c.y), absf(z - c.z))) - halb; if e > 2.0: continue
				var i := x + z * N + y * NN; var v := S[i]
				if v < 128 and e > 0: M[i] = ECK
				var n := clampi(int(128 - e * K), 0, 255)
				if n > v:
					if v < 128 and n > 127: weg += 1
					S[i] = n
	_melde(Vector3i(x0, y0, z0), Vector3i(x1, y1, z1)); return weg

var tief := {}                     # Zeilen, deren Wassertiefe neu gelesen werden muss
func _melde(a: Vector3i, b: Vector3i) -> void:
	wandel += 1
	for y in range(maxi(0, a.y - 1) >> 3, mini(NY - 1, b.y + 1) / 8 + 1): for z in range(maxi(0, a.z - 1) >> 3, mini(N - 1, b.z + 1) / 8 + 1): for x in range(maxi(0, a.x - 1) >> 3, mini(N - 1, b.x + 1) / 8 + 1): if ecke == Vector2i.ZERO or (x > 0 and z > 0 and x < B - 1 and z < B - 1): _schmutz[x + z * B + y * B * B] = true
	for z in range(maxi(0, a.z), mini(N - 1, b.z) + 1): tief[z] = true

## Rechnet geänderte Teilnetze nach, höchstens so lange wie erlaubt
func rechne(us: int) -> void:
	if _schmutz.is_empty() and _brocken.is_empty() and _strom.is_empty(): return
	var t := Time.get_ticks_usec(); var n := 0
	for i: int in _schmutz.keys():
		_block[i] = _teilnetz(i % B, i / (B * B), (i / B) % B); _kennt[i] = 1; _schmutz.erase(i); _brocken[(i % B) / 2 + ((i / B) % B) / 2 * (B / 2)] = true; n += 1
		if Time.get_ticks_usec() - t > us: break
	if n: ms = lerpf(ms, (Time.get_ticks_usec() - t) / 1000.0 / n, .1)
	if _schmutz.is_empty():
		for k: int in _brocken.keys():
			fern.erase(_heimsaeule(k)); _setze(k); _brocken.erase(k)
			if Time.get_ticks_usec() - t > us: break
	# Danach neue Ufer: Säule für Säule, die nächste zuerst
	while _strom.size() and Time.get_ticks_usec() - t < us:
		var e: Array = _strom[-1]; var L: Array = e[1]
		if L.is_empty(): _setze(e[0]); _strom.pop_back(); continue
		var i: int = L.pop_back()
		if _kennt[i] == 0: _block[i] = _teilnetz(i % B, i / (B * B), (i / B) % B); _kennt[i] = 1
	if _strom.is_empty() and ecke != Vector2i.ZERO: dicht = Rect2(O.x + 3.2, O.z + 3.2, N * V - 6.4, N * V - 6.4)
func fertig() -> bool: return _schmutz.is_empty() and _brocken.is_empty()

# ---------- Das wandernde Fenster ----------
## Im Speicher liegen immer 102 x 102 m rund um den Spieler. Läuft er weiter, rutscht alles um ganze Brocken nach
var arch := Archipel.new()
var tiefe := Image.create_empty(N, N, false, Image.FORMAT_R8)      # Höhe des Grunds für das Wasser
var dicht := Rect2()              # hier ist die nahe Landschaft fertig, die Fernsicht macht Platz
var _kennt := PackedByteArray()   # 1: Teilnetz ist gerechnet
var _voll := PackedByteArray()    # 1: in dieser Reihe von Teilnetzen fehlt nichts mehr
var _heim: Array = []             # vorberechnete Netze der Heimatinsel
var _strom: Array = []            # [Säule, offene Teilnetze], die nächste hinten
var _lager: Array[MeshInstance3D] = []
var _daheim := {}                 # Säulen der Heimatinsel, während das Fenster woanders ist
var _ziel: Variant = null
var _tief_heim: Image
static var _bild: Array = []      # Heimatinsel als zwei Bilder: Image kann Kästen in einem Rutsch kopieren
func _heimsaeule(k: int) -> int:
	var h := B / 2; var x := k % h + ecke.x * 2; var z := k / h + ecke.y * 2; return x + z * h if x >= 0 and z >= 0 and x < h and z < h else -1
## Wohin gehört die Ecke des Fensters, wenn der Spieler bei p steht?
func _soll(p: Vector3) -> Vector2i:
	if absf(p.x) < 34 and absf(p.z) < 34 or ecke == Vector2i.ZERO and absf(p.x) < 38.4 and absf(p.z) < 38.4: return Vector2i.ZERO
	var e := ecke; var q := Vector2i(floori((p.x - O0.x) / 12.8), floori((p.z - O0.z) / 12.8)) - ecke
	for a in 2: if q[a] < 3: e[a] += q[a] - 3
	else: if q[a] > 4: e[a] += q[a] - 4
	return e
func _fehlt(e: Vector2i) -> Array:
	var L := []
	for i in 64:
		var c := e + Vector2i(i & 7, i >> 3); arch.hole(c)      # hole merkt sich, dass er gebraucht wird
		if not arch.hat(c): L.append(c)
	return L
## Jedes Bild: Brocken voraus rechnen und das Fenster nachziehen. v: Bewegung des Spielers. Rückgabe: ist gerade gewandert
func stroeme(p: Vector3, v: Vector3, us: int) -> bool:
	var bis := Time.get_ticks_usec() + us; var e := _soll(p); var voraus := _soll(p + v.limit_length(20) * 1.6)
	for z: Vector2i in [e, voraus]:
		if z == ecke: continue
		for c: Vector2i in _fehlt(z): if not arch.arbeite(arch.hole(c), bis): break
		if z != e or _fehlt(z).size(): continue
		if not fertig(): if drin(p, 14): continue
		else: rechne(100000000)
		wandere(e); return true
	if e != ecke and not drin(p, 7): sofort(p); return true      # schneller als die Rechnung: kurz warten statt ins Leere fallen
	return false
## Alles für diesen Ort auf einen Schlag, zum Laden und Reisen
func sofort(p: Vector3, netze := false) -> void:
	for i in 3:
		var e := _soll(p); if e == ecke: break
		for c: Vector2i in _fehlt(e): arch.arbeite(arch.hole(c), Time.get_ticks_usec() + 100000000)
		if not fertig(): rechne(100000000)
		wandere(e)
	if netze: rechne(100000000)
func _natur(x: int, y: int, z: int, m: int) -> bool:
	var u := x + ecke.x * 32; var w := z + ecke.y * 32
	if u >= 0 and w >= 0 and u < N and w < N: var i := u + w * N + y * NN; return start()[0][i] < 128 and _ur[1][i] == m
	var b: Archipel.Brocken = arch.brocken.get(ecke + Vector2i(x >> 5, z >> 5)); if b == null or b.leer or b.phase < 9: return false
	var i := (x & 31) + (z & 31) * 32 + y * 1024; return b.s[i] < 128 and b.m[i] == m
func wandere(neu: Vector2i) -> void:
	sammle(); var d := neu - ecke; if d == Vector2i.ZERO: return
	if _bild.is_empty(): for a: PackedByteArray in start(): _bild.append(Image.create_from_data(N, N * NY, false, Image.FORMAT_L8, a))
	if not _tief_heim: _tief_heim = tiefe.duplicate()
	var alt := [Image.create_from_data(N, N * NY, false, Image.FORMAT_L8, S), Image.create_from_data(N, N * NY, false, Image.FORMAT_L8, M)]; var n: Array = []
	for i in 2: var b := Image.create_empty(N, N * NY, false, Image.FORMAT_L8); b.fill(Color.WHITE if i == 0 else Color.BLACK); n.append(b)
	var tn := Image.create_empty(N, N, false, Image.FORMAT_R8); tn.fill(Color.BLACK); var dx := d.x * 32; var dz := d.y * 32; var br := N - absi(dx); var ho := N - absi(dz); var von := Vector2i(maxi(0, dx), maxi(0, dz)); var nach := Vector2i(maxi(0, -dx), maxi(0, -dz)); var da := br > 0 and ho > 0
	if da:
		tn.blit_rect(tiefe, Rect2i(von.x, von.y, br, ho), nach)
		for i in 2:
			if dz == 0: n[i].blit_rect(alt[i], Rect2i(von.x, 0, br, N * NY), Vector2i(nach.x, 0))
			else: for y in NY: n[i].blit_rect(alt[i], Rect2i(von.x, y * N + von.y, br, ho), Vector2i(nach.x, y * N + nach.y))
	# Teilnetze und Säulen mitnehmen
	var nb: Array = []; var nk := PackedByteArray(); nb.resize(B * B * 8); nk.resize(B * B * 8); var nv := PackedByteArray(); nv.resize(B * B); var nn: Array[MeshInstance3D] = []; nn.resize(B * B / 4)
	for z in B:
		var q := z + d.y * 4; if q < 0 or q >= B: continue
		for x in range(maxi(0, -d.x * 4), mini(B, B - d.x * 4)):
			var i := x + z * B; var j := x + d.x * 4 + q * B; nv[i] = _voll[j]
			for y in 8: nb[i] = _block[j]; nk[i] = _kennt[j]; i += B * B; j += B * B
	var h := B / 2
	for k in _netz.size():
		var x := k % h - d.x * 2; var z := k / h - d.y * 2
		if x >= 0 and z >= 0 and x < h and z < h: nn[x + z * h] = _netz[k]
		elif _netz[k]:
			var hs := _heimsaeule(k)
			if hs >= 0: _daheim[hs] = _netz[k]; _netz[k].visibility_range_end = 320      # die Heimatinsel bleibt sichtbar stehen, samt allem Gebauten
			else: _netz[k].mesh = null; _netz[k].visible = false; _lager.append(_netz[k])
	_block = nb; _kennt = nk; _voll = nv; _netz = nn; _schmutz.clear(); _brocken.clear(); _strom.clear(); var tt := {}; for z: int in tief: if z - dz >= 0 and z - dz < N: tt[z - dz] = true
	tief = tt; ecke = neu; O = O0 + Vector3(neu.x, 0, neu.y) * 12.8; var neue := {}; var heim_s := {}
	for cz in 8:
		for cx in 8:
			if da and cx * 32 >= nach.x and cx * 32 < nach.x + br and cz * 32 >= nach.y and cz * 32 < nach.y + ho: continue
			var c := neu + Vector2i(cx, cz); neue[cx + cz * 8] = true; var b := arch.hole(c); if b.leer: continue
			var q: Array = _bild; var ur := c * 32; var schritt := N
			if not b.heim: q = [Image.create_from_data(32, 2048, false, Image.FORMAT_L8, b.s), Image.create_from_data(32, 2048, false, Image.FORMAT_L8, b.m)]; ur = Vector2i.ZERO; schritt = 32; tn.blit_rect(Image.create_from_data(32, 32, false, Image.FORMAT_R8, b.tief), Rect2i(0, 0, 32, 32), Vector2i(cx, cz) * 32)
			else:
				tn.blit_rect(_tief_heim, Rect2i(ur, Vector2i(32, 32)), Vector2i(cx, cz) * 32)
				for y in 8: for z in 4: for x in 4: var i := cx * 4 + x + (cz * 4 + z) * B + y * B * B; _block[i] = _heim[c.x * 4 + x + (c.y * 4 + z) * B + y * B * B]; _kennt[i] = 1
				for z in 2: for x in 2: heim_s[cx * 2 + x + (cz * 2 + z) * h] = true
			for y in NY: var rq := Rect2i(ur.x, y * schritt + ur.y, 32, 32); var zu := Vector2i(cx * 32, y * N + cz * 32); n[0].blit_rect(q[0], rq, zu); n[1].blit_rect(q[1], rq, zu)
	S = n[0].get_data(); M = n[1].get_data(); tiefe = tn; tief_neu = true
	for k: int in heim_s:
		var hs := _heimsaeule(k)
		if _daheim.has(hs): _netz[k] = _daheim[hs]; _daheim.erase(hs)
		else: _setze(k)
	# Was der Spieler hier früher verändert hat
	for k: int in _geaendert: var i := _lokal(k); if i >= 0 and neue.has((i % B) / 4 + ((i / B) % B) / 4 * 8): _schreib(i, _geaendert[k])
	dicht = dicht.intersection(Rect2(O.x + 3.2, O.z + 3.2, N * V - 6.4, N * V - 6.4)) if ecke != Vector2i.ZERO else Rect2(O.x, O.z, N * V, N * V)
	_sammle_strom()
var tief_neu := false
func _bereich(x: int, z: int) -> Vector2i:
	var o := Vector2i(99, -1)
	for b in range(maxi(0, z - 1), mini(B, z + 2)):
		for a in range(maxi(0, x - 1), mini(B, x + 2)):
			var q: Archipel.Brocken = arch.brocken.get(ecke + Vector2i(a >> 2, b >> 2)); if q == null or q.leer or q.heim or q.phase < 9: continue
			var i := (a & 3) + (b & 3) * 4; o = Vector2i(mini(o.x, q.lo[i]), maxi(o.y, q.hi[i]))
	return o
## Alle Säulen, deren Netz noch fehlt. Die Randreihe wartet, bis ihre Nachbarn im Speicher sind
func _sammle_strom() -> void:
	var h := B / 2; var L := []
	for k in h * h:
		var o := []
		for j in 4:
			var x := k % h * 2 + (j & 1); var z := k / h * 2 + (j >> 1); if x < 1 or z < 1 or x > B - 2 or z > B - 2 or _voll[x + z * B]: continue
			var b := _bereich(x, z); var da := o.size()
			for y in range(maxi(0, b.x - 1) >> 3, mini(NY - 1, b.y + 1) / 8 + 1) if b.y >= 0 else []: var i: int = x + z * B + y * B * B; if _kennt[i] == 0 and not _schmutz.has(i): o.append(i)
			if o.size() == da: _voll[x + z * B] = 1
		if o.size(): L.append([k, o, Vector2(k % h - h / 2 + .5, k / h - h / 2 + .5).length()])
	L.sort_custom(func(a: Array, b: Array) -> bool: return a[2] > b[2]); _strom = L
func _setze(k: int) -> void:
	var fk := _heimsaeule(k); var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var u := PackedVector2Array(); var ix := PackedInt32Array(); var gx := PackedInt32Array(); var bx := k % (B / 2) * 2; var bz := k / (B / 2) * 2
	for j in 32:
		var b: Variant = _block[bx + (j & 1) + (bz + (j >> 1 & 1)) * B + (j >> 2) * B * B]
		if b == null: continue
		var o := v.size(); v.append_array(b[0]); n.append_array(b[1]); c.append_array(b[2]); u.append_array(b[3])
		if o == 0: ix.append_array(b[4]); gx.append_array(b[5])
		else:
			if b.size() < 7: b.resize(9); b[6] = -1
			if b[6] != o:
				var p: PackedInt32Array = b[4].duplicate(); var q: PackedInt32Array = b[5].duplicate()
				for i in p.size(): p[i] += o
				for i in q.size(): q[i] += o
				b[6] = o; b[7] = p; b[8] = q
			ix.append_array(b[7]); gx.append_array(b[8])
		if not backen and not fern.has(fk):
			var e := v.size(); var voll := (e + 95) / 64 * 64; v.resize(voll); n.resize(voll); c.resize(voll); u.resize(voll); var p := v[o]
			for i in range(e, voll): v[i] = p      # Füllpunkte dürfen den Umriss nicht vergrößern, sonst wird er immer gezeichnet
	if backen and ix.size() > 300:
		var im := ImporterMesh.new(); var q := []; q.resize(Mesh.ARRAY_MAX); q[Mesh.ARRAY_VERTEX] = v; q[Mesh.ARRAY_NORMAL] = n; q[Mesh.ARRAY_INDEX] = ix; im.add_surface(Mesh.PRIMITIVE_TRIANGLES, q); im.generate_lods(180, 180, []); var d := {}
		for l in im.get_surface_lod_count(0): d[im.get_surface_lod_size(0, l)] = im.get_surface_lod_indices(0, l)
		if d.size(): fern[k] = d
	var m := _netz[k]
	if ix.is_empty() and gx.is_empty():
		if m: m.mesh = null
		return
	if not m:
		if _lager.size(): m = _lager.pop_back(); m.visible = true
		else: m = MeshInstance3D.new(); add_child(m)
		_netz[k] = m
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_TEX_UV] = u; var r := ArrayMesh.new()
	if ix.size(): a[Mesh.ARRAY_INDEX] = ix; r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], fern.get(fk, {})); r.surface_set_material(0, fest)
	if gx.size(): a[Mesh.ARRAY_INDEX] = gx; r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); r.surface_set_material(r.get_surface_count() - 1, glas)
	m.mesh = r

const EA := [0, 2, 4, 6, 0, 1, 4, 5, 0, 1, 2, 3]
const EB := [1, 3, 5, 7, 2, 3, 6, 7, 4, 5, 6, 7]
const CX := [0.0, 1.0, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0]
const CZ := [0.0, 0.0, 1.0, 1.0, 0.0, 0.0, 1.0, 1.0]
const CY := [0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0]
const CO := [0, 1, N, N + 1, NN, NN + 1, NN + N, NN + N + 1]
## Weiches Netz (Surface Nets) für 8x8x8 Zellen plus eine Reihe Überlappung, damit keine Nähte entstehen
func _teilnetz(bx: int, by: int, bz: int) -> Variant:
	var x0 := bx * 8 - 1; var y0 := by * 8 - 1; var z0 := bz * 8 - 1; var xa := maxi(0, x0); var xe := mini(N - 1, x0 + 9); var id := PackedInt32Array(); id.resize(729); id.fill(-1)
	var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray(); var u := PackedVector2Array(); var zelle := PackedInt32Array(); var maske := PackedInt32Array(); var s := S; var o0 := O
	for y in range(maxi(0, y0), mini(NY - 1, y0 + 9)):
		for z in range(maxi(0, z0), mini(N - 1, z0 + 9)):
			var i := xa + z * N + y * NN; var m := (2 if s[i] < 128 else 0) | (8 if s[i + N] < 128 else 0) | (32 if s[i + NN] < 128 else 0) | (128 if s[i + NN + N] < 128 else 0)
			for x in range(xa, xe):
				m = (m >> 1) & 85; i += 1
				if s[i] < 128: m |= 2
				if s[i + N] < 128: m |= 8
				if s[i + NN] < 128: m |= 32
				if s[i + NN + N] < 128: m |= 128
				if m == 0 or m == 255: continue
				var j := i - 1; var q := Vector3.ZERO; var k := 0
				for e in 12:
					var a: int = EA[e]; var b: int = EB[e]
					if ((m >> a) ^ (m >> b)) & 1:
						var sa: int = s[j + CO[a]]; var sb: int = s[j + CO[b]]; var t := (128.0 - sa) / (sb - sa); q += Vector3(lerpf(CX[a], CX[b], t), lerpf(CY[a], CY[b], t), lerpf(CZ[a], CZ[b], t)); k += 1
				q /= k
				var s0: int = s[j]; var s1: int = s[j + 1]; var s2: int = s[j + N]; var s3: int = s[j + N + 1]; var s4: int = s[j + NN]; var s5: int = s[j + NN + 1]; var s6: int = s[j + NN + N]; var s7: int = s[j + NN + N + 1]
				var qx := q.x; var qy := q.y; var qz := q.z; var px := 1 - qx; var py := 1 - qy; var pz := 1 - qz
				var gr := Vector3(((s1 - s0) * pz + (s3 - s2) * qz) * py + ((s5 - s4) * pz + (s7 - s6) * qz) * qy, ((s4 - s0) * pz + (s6 - s2) * qz) * px + ((s5 - s1) * pz + (s7 - s3) * qz) * qx, ((s2 - s0) * py + (s6 - s4) * qy) * px + ((s3 - s1) * py + (s7 - s5) * qy) * qx)
				# Der Mittelwert der Kanten liegt neben der wahren Fläche, das gab Knicke in geraden Wänden. Ein Schritt am Gefälle entlang setzt den Punkt genau darauf
				var gg := gr.length_squared(); if gg > 60: q = (q - gr * (((((s0 * px + s1 * qx) * pz + (s2 * px + s3 * qx) * qz) * py + ((s4 * px + s5 * qx) * pz + (s6 * px + s7 * qx) * qz) * qy) - 128.0) / gg)).clamp(Vector3.ZERO, Vector3.ONE)
				var no := gr.normalized()
				var f := Vector3.ZERO; var g := 0.0; var gl := 0.0; var ar := 0.0
				for e in 8:
					if (m >> e) & 1:
						var w: int = M[j + CO[e]]; var ge := 5.0 if GEB[w] else 1.0; g += ge; gl += GLUEHT[w] * ge; ar += ART[w] * ge      # Gebautes setzt sich durch, so bleibt sein Rand sauber
						if w > 21 and w < 242:      # verknetete Stoffe: die Farben ziehen sich wie Marmor hindurch
							var C: Array = TEILE[w]; var ax := x + ecke.x * 32; var az := z + ecke.y * 32; var mt := (.5 + .5 * sin(ax * .55 + sin(az * .5 + y * .45) * 1.7 + y * .5)) * (C.size() - 1); var mi := mini(int(mt), C.size() - 2)
							f += PAL[C[mi]].lerp(PAL[C[mi + 1]], smoothstep(.2, .8, mt - mi)) * ge
						else: f += PAL[w] * ge
				f /= g
				# Nischen dunkler: Abstand zweieinhalb Zellen vor der Fläche
				var h := q + Vector3(x, y, z); var r := h + no * 2.6 + Vector3(0, .8, 0); var ao := 1.0
				if r.x > 1 and r.z > 1 and r.y > 1 and r.x < N - 2 and r.z < N - 2 and r.y < NY - 2:      # zwischen den acht Nachbarn gemittelt, sonst gibt es Streifen
					var rx := int(r.x); var ry := int(r.y); var rz := int(r.z); var ri := rx + rz * N + ry * NN; var tx := r.x - rx; var ty := r.y - ry; var tz := r.z - rz
					var u0 := lerpf(lerpf(s[ri], s[ri + 1], tx), lerpf(s[ri + N], s[ri + N + 1], tx), tz); ri += NN; var u1 := lerpf(lerpf(s[ri], s[ri + 1], tx), lerpf(s[ri + N], s[ri + N + 1], tx), tz)
					ao = clampf((lerpf(u0, u1, ty) - 128) / clampf((2.6 + .8 * no.y) * K, 40, 118), 0, 1)
				id[x - x0 + (z - z0) * 9 + (y - y0) * 81] = v.size(); v.append(o0 + h * V); n.append(no); c.append(Color(f.x, f.y, f.z, ao)); u.append(Vector2(gl / g, ar / g))
				if x > x0 and y > y0 and z > z0: zelle.append(x - x0 + (z - z0) * 9 + (y - y0) * 81); maske.append(m); zelle.append(j)
	if v.is_empty(): return null
	var ix := PackedInt32Array(); var gx := PackedInt32Array()
	for w in maske.size():
		var m := maske[w]; var l := zelle[w * 2]; var j := zelle[w * 2 + 1]; var f0 := m & 1
		for a in 3:
			var bit := (m >> 1 & 1) if a == 0 else (m >> 4 & 1) if a == 1 else (m >> 2 & 1)
			if bit == f0: continue
			var d1 := 81 if a == 0 else 9 if a == 1 else 1; var d2 := 9 if a == 0 else 1 if a == 1 else 81
			var p := id[l]; var q := id[l - d1]; var r := id[l - d1 - d2]; var t := id[l - d2]
			if p < 0 or q < 0 or r < 0 or t < 0: continue
			var st: int = M[j] if f0 else M[j + (1 if a == 0 else NN if a == 1 else N)]
			# Das Viereck wird dort geteilt, wo sich die Fläche am wenigsten knickt: entlang einer Mauerkrone, nicht quer durch sie
			if n[q].dot(n[t]) > n[p].dot(n[r]) + .002: var p0 := p; p = q; q = r; r = t; t = p0
			if KLAR[st]: gx.append_array([p, r, q, p, t, r] if f0 else [p, q, r, p, r, t])
			elif f0: ix.append_array([p, r, q, p, t, r])
			else: ix.append_array([p, q, r, p, r, t])
	return [v, n, c, u, ix, gx]
