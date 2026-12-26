class_name Auftraege
extends RefCounted
## Geschichte, Bewohner, Wünsche und Erfolge. nr zählt die Aufträge
var g: Spiel
var nr := 0
var rita: Kiesel
var ole: Kiesel
var asch: Kiesel
var bruno: Kiesel
var nuri: Kiesel
var trocken := false
var boot_t := -1.0
var fest := -1.0
var besucht := {}
var stand := {}                   # Erfolg -> Fortschritt
var _red := 4.0
const FREI := 19
## Reihenfolge der Aufträge. Die Nummern bleiben fest, damit alte Spielstände passen
const ORDNUNG := [0, 1, 23, 24, 9, 10, 20, 2, 3, 4, 12, 5, 25, 26, 6, 7, 8, 11, 21, 22, 13, 14, 15, 16, 17, 18, 19]
var stoffe := {}                  # woraus schon Fahrzeuge gebaut wurden
var wege := {}                    # auf welche Arten jemand ans Ziel kam
var bauten: Array = []            # zuletzt Gebautes, das Bewohner anschauen
var _lt := 4.0
var _klumpen := 0
const NACHBARN := [["Kiri", "7fc7e8", "brille", .85, Vector2(-3.5, 9.5), Welt.GLAS, "Ich hätte gern ein Haus mit Glas zum Rausschauen."], ["Bo", "8fcf7a", "blume", .75, Vector2(-6.5, 3.5), Welt.MOOS, "Mein Haus soll grün und moosig sein!"], ["Mina", "e8a0d0", "zopf", .7, Vector2(6, -11.5), Welt.KERAMIK, "Ich will eine glänzende Kugel aus Keramik!"]]
const ERFOLGE := [["nacht", "Nachtwache", "Überstehe 10 Nächte", 10], ["kanten", "Rundmacher", "Mach 100 Kanten rund", 100], ["urklecks", "Großer Klecks", "Bring den Urklecks auf Stufe 4", 4], ["misch", "Mixmeister", "Entdecke alle 12 Mischungen", 12], ["hoch", "Flummi", "Spring 9 Meter hoch", 9], ["rutsch", "Rutschpartie", "Rutsch 15 Meter auf Seife", 15], ["tempo", "Bleifuß", "Fahr 60 km/h schnell", 60], ["turm", "Himmelhoch", "Bau 18 Meter über dem Meer", 18], ["grab", "Maulwurf", "Saug 8000 Liter Erde auf", 8000], ["haus", "Gute Nachbarn", "Gib allen Bewohnern ein Haus", 6], ["insel", "Inselhüpfer", "Besuch alle 5 Inseln", 5], ["schaf", "Schäfer", "Sammle 10 Wolkenwatten", 10], ["deko", "Wohnzauber", "Stell 12 Möbel auf", 12], ["blasen", "Blasenjäger", "Lass 25 Blasen platzen", 25], ["wege", "Querdenker", "Nutze 4 verschiedene Wege", 4], ["flitz", "Autobauer", "Fahrzeuge aus 5 Stoffen", 5], ["renn", "Rennfieber", "Gewinn 5 Rennen", 5], ["fern", "Weltenbummler", "Entdecke 10 ferne Inseln", 10], ["stoffe", "Stoffkundler", "Entdecke 50 Stoffe", 50], ["schatz", "Schatzsucher", "Finde 12 Schätze", 12], ["nachbar", "Freunde überall", "Bau 5 Häuser auf fernen Inseln", 5]]
const REDEN := {"Rita": ["Ecken? Kenn ich nicht mehr.", "Früher war hier alles Beton und Papierkram.", "Der Mischer mag dich.", "Zwei Zutaten, eine Überraschung!", "Siehst du die Inseln am Horizont? Es sind unendlich viele.", "Fertige Stoffe kann man auch mischen. Verrückt, oder?"], "Ole": ["Die Möwen klauen mir die Fritten.", "Heute beißen sie. Also die Fische.", "Mein Kahn hat keine Bremse. Nur Hoffnung.", "Hinter dem Horizont wohnen Leute. Ganz sicher.", "Auf fernen Inseln liegen runde Kisten."], "Frau Asch": ["Warme Füße, gute Laune.", "Der Vulkan schnarcht. Hörst du?", "Keramik hält alles aus. Sogar mich."], "Bruno": ["Honig ist der bessere Kleber.", "Auf Turbolack schafft der Mischer sechzig Sachen!", "Psst, die Bienen schlafen."], "Nuri": ["Von hier oben sieht alles rund aus.", "Wolkenschafe zählen macht munter.", "Spring! Ist doch nur Luft."], "Kiri": ["Hast du schon unter Wasser geschaut?", "Glas ist langsamer Regen, sagt man."], "Bo": ["Ich gieße mein Haus.", "Moos muss man streicheln."], "Mina": ["Glänzt es? Es glänzt!", "Ich poliere bis zum Mond."]}

func text() -> Dictionary:
	if g.besuch != "": return _t("Rita", "Zu Besuch bei %s!" % g.besuch, "Schau dich um und bau ruhig mit. Deine eigene Insel bleibt, wie sie ist", -1.0)
	if Spiel.werk: return _t("Rita", ("%s: %s" % [g.fo.waffe()[1], g.fo.name_()]) if not g.hand() else g.fo.name_(), g.fo.info_() + ". Stoff ohne Ende, nichts wird gespeichert", -1.0)
	var na := g.nacht_.text(); if na: return na
	var fr := _fremder(); if fr: return _wunsch_von(fr)
	var h := g.hand(); var spr := "Sprühen" if h else "links"
	match nr:
		0: return _t("Rita", "Hallo! Saug mal Erde auf.", "Leg den Finger auf den Boden und lass ihn liegen" if h else "Ziel auf den Boden, halt die rechte Maustaste", minf(1, g.roh() / 150.0))
		1: return _t("Rita", "Und jetzt sprüh sie wieder raus!", "Halt Sprühen und schau umher" if h else "Halt die linke Maustaste und schau umher", minf(1, g.gebaut / 60.0))
		2: return _t("Rita", "Und jetzt was Solides: Beton!", "Sand vom Strand und lila Stein aufsaugen, dann mischen" if g.menge_von("sand") < 1 or g.menge_von("stein") < 1 else "Du hast alles. Ab zum Mischer!", -1.0, null if g.menge_von("sand") < 1 or g.menge_von("stein") < 1 else g.de.mischer.position + Vector3(0, 3.4, 0))
		20: return _t("Rita", "Kipp Lehm und Blubberbeeren rein. Das wird lustig!" if not g.entdeckt.has(Welt.GUMMI) else "Gummi! Sprüh einen Klecks und spring drauf!", ("Tipp auf Mischen" if h else "Drück E am Mischer") if not g.entdeckt.has(Welt.GUMMI) else "Je tiefer du fällst, desto höher fliegst du", -1.0, null if g.entdeckt.has(Welt.GUMMI) else g.de.mischer.position + Vector3(0, 3.4, 0))
		23: return _t("Rita", "Iih, eine Kante! Die macht alles eckig!", "Leg den Finger auf den Würfel, bis er rund ist" if h else "Ziel auf den Würfel und halt die rechte Maustaste, bis er rund ist", -1.0, g.nacht_.kanten[0].mitte() + Vector3(0, 1, 0) if g.nacht_.kanten.size() else null)
		24: return _t("Rita", "Murmeln! Die liebt der Urklecks. Bring sie ihm!", "Lauf zu ihm hin. Je größer er wird, desto mehr passt in deinen Tank", -1.0, g.nacht_.ort + Vector3(0, 3.4, 0))
		25: return _t("Rita", "Heute Nacht kommen mehr Kanten. Schütz den Urklecks!", ("Tipp zwischen den roten Pfeil und den Urklecks, zieh die Mauer zurecht, dann Fertig. Noch %d Sekunden" if h else "Mauerwerfer: drücken, ziehen, loslassen. Stell sie zwischen den roten Pfeil und den Urklecks. Noch %d Sekunden") % int(maxf(0, g.nacht_.bis())), -1.0, g.nacht_.ort + Vector3(0, 3.4, 0))
		26: return _t("Rita", "Bring dem Urklecks die Murmeln, dann wächst er!", "Noch %d Murmeln, dann ist er Stufe 2" % (g.nacht_.braucht() - g.nacht_.satt), float(g.nacht_.satt) / maxf(1, g.nacht_.braucht()), g.nacht_.ort + Vector3(0, 3.4, 0))
		3: return _t("Rita", "Ich hab kein Dach! Bau eine Kuppel um mich.", "Tipp auf Rita, dann auf Fertig. Zwei Finger ziehen sie größer" if h else "Kuppelkanone: Ziel auf Rita und klick links. Ziehen macht sie größer", -1.0, _k(rita))
		4: return _t("Rita", "Hilfe, ich komm nicht mehr raus!", "Tipp unten auf die Kuppel, dann auf Fertig" if h else "Schneider, Tür: Ziel unten auf die Kuppel und klick links", -1.0, _k(rita))
		5: return _t("Rita", "Huch, dunkel. Mach mir Licht!", "Leuchtpilz und Stein mischen, dann bei Rita sprühen", minf(1, g.menge(rita.position, 6.0, Welt.LEUCHT) / 60.0), _k(rita))
		6: return _t("Ole", "He! Hier drüben! Komm trocken zu mir rüber!", "Tipp vom Ufer aus auf Oles Insel, dann auf Fertig. Oder fahr einfach: der Mischer schwimmt" if h else "Brückenschläger: am Ufer hinüberzielen, du siehst sie vorher, dann klicken. Oder fahr einfach: der Mischer schwimmt", -1.0, _k(ole))
		7: return _t("Ole", "Hol die Antenne vom Pilzfelsen, dann funk ich ein Boot.", "Hoch federn, einen Turm bauen, dranhängen: deine Sache", -1.0, g.de.antenne.position + Vector3(0, 1.5, 0))
		8: return _t("Ole", "Boot ist unterwegs! Schau aufs Meer.", "Neue Nachbarn kommen", -1.0, g.de.boot.position + Vector3(0, 3, 0))
		9: return _t("Rita", "Siehst du den Laster? Der Schlüssel ist verbuddelt!", "Saug ihn beim Pfeil aus dem Boden", -1.0, g.de.schluessel.position + Vector3(0, 1.6, 0))
		10: return _t("Rita", "Los, fahr alle Blasen platt!" if g.sp.faehrt else "Steig ein! Wir fahren Blasen platt.", "Hopsen darf er auch, und schwimmen" if g.sp.faehrt else "Geh zum Mischer und %s" % ("tipp auf Einsteigen" if h else "drück F"), g.de.geplatzt / 5.0, _naechste_blase() if g.sp.faehrt else g.de.mischer.position + Vector3(0, 3.4, 0))
		11: return _wunsch()
		21: return _t("Kiri", "Dein Laster ist lahm. Bau dir was Eigenes!" if not g.w.fertig() or g.eigene.is_empty() else "Einsteigen und ausprobieren!", ("Sprüh ein kleines Ding, egal was. Dann Kiste, Dinge, Räder und das Ding antippen" if h else "Sprüh ein kleines Ding, egal was. Dann Greifer, Räder: draufzielen und klicken") if g.eigene.is_empty() else "Jeder Stoff fährt sich anders: Gummi hüpft, Wolke gleitet, Seife rutscht", -1.0, null if g.eigene.is_empty() else g.eigene[-1].position + Vector3(0, 3, 0))
		22: var T := g.rennen.tore(); return _t("Kiri", "Wetten, ich bin schneller? Fahr durch alle Ringe!", "Durchs erste Tor startet die Uhr. Eigene Tore gibt es beim Einrichter", g.rennen.i / float(maxi(1, T.size())) if g.rennen.an else -1.0, T[0].p + Vector3(0, 3.6, 0) if T and not g.rennen.an else null)
		12: return _t(_wer_hat().name_, "So schön hier! Nur so leer. Stell mir zwei Möbel rein.", "Kiste, Dinge, Möbel. Die Pfeile wechseln das Möbelstück" if h else "Einrichter (Taste 0): X wechselt das Möbelstück", minf(1, _moebel(_wer_hat().position) / 2.0), _k(_wer_hat()))
		13: return _t("Ole", "SOS von der Vulkaninsel! Nimm meinen Kahn.", "Der Kahn liegt an Oles Insel. Einsteigen und losfahren", -1.0, _k(asch) if g.sp.faehrt == g.de.kahn or besucht.has(1) else g.de.kahn.position + Vector3(0, 2, 0))
		14: return _t("Frau Asch", "Der Vulkan leckt! Stopf das Loch, schnell!", "Nur Keramik hält der Hitze stand: Lehm und Glutstein. Glut wächst hier überall", minf(1, g.menge(g.de.leck, 1.6, Welt.KERAMIK) / 32.0), g.de.leck + Vector3(0, 1.5, 0))
		15: return _t("Bruno", "Ich seh vor lauter Pilzen nichts. Bau mir einen Turm!", "Bruno wohnt auf der Pilzinsel. %s, mindestens 6 m" % ("Turm: Platz antippen und mit zwei Fingern höher ziehen" if h else "Turmbauer: drücken und nach oben schauen"), minf(1, _turm(bruno.position) / 6.0), _k(bruno))
		16: return _t("Nuri", "Hallooo! Hier oben! Besucht mich mal jemand?", "Türme, Gummi, Kletterhonig (Honig, Lehm), Wolkenwatte (Watte, Beere): alles erlaubt", -1.0, _k(nuri))
		17: return _t("Nuri", "Sprüh mir einen Regenbogen, dann finden alle zum Fest!", "Regenbogen: Wolkenwatte vom Schaf und Leuchtpilz mischen", minf(1, g.menge(nuri.position, 7.0, Welt.REGEN) / 60.0), _k(nuri))
		18: return _t("Rita", "Das große Fest! Alle warten auf dich!", "Komm zu Rita auf die Hauptinsel", -1.0, _k(rita))
	for x in g.leute: if x.wild == null and x.wunsch and not x.hat_haus: return _wunsch()
	var hu := g.nacht_.hunger(); if hu: return hu
	var o: Array = []
	for id: String in ["fern", "schatz", "stoffe", "nachbar"]: for e: Array in ERFOLGE: if e[0] == id and o.is_empty() and stand.get(id, 0) < e[3]: o = e
	if o.is_empty(): for e: Array in ERFOLGE: if stand.get(e[0], 0) < e[3]: o = e; break
	if o: return _t("Rita", "Erfolg: " + str(o[1]), str(o[2]) + " (%d von %d)" % [stand.get(o[0], 0), o[3]], minf(1, float(stand.get(o[0], 0)) / o[3]))
	return _t("Rita", "Alles geschafft! Die Welt gehört dir.", "Bau, was du willst", -1.0)
func _t(wer: String, t: String, tipp: String, k: float, ort: Variant = null) -> Dictionary:
	var o := {"wer": wer, "t": t, "tipp": tipp, "k": k}
	if ort != null: o.ort = ort
	return o
func _naechste_blase() -> Variant:
	var o: Variant = null
	for b: Dictionary in g.de.blasen: if b.weg <= 0 and (o == null or b.p.distance_to(g.sp.position) < o.distance_to(g.sp.position)): o = b.p + Vector3(0, 1.2, 0)
	return o
## Liegt dieser Auftrag schon hinter uns?
func vorbei(n: int) -> bool: return ORDNUNG.find(nr) > ORDNUNG.find(n)
## Womit kam der Spieler gerade her? Zählt für den Erfolg Querdenker
func _wie() -> String:
	var wie := "Bau"; var alt := 25.0; if g.sp.faehrt: wie = "Mischer" if g.sp.faehrt == g.de.mischer else "Kahn" if g.sp.faehrt == g.de.kahn else "Flitzer"
	else: for k: String in g.sp.spur: if g.sp.zeit - g.sp.spur[k] < alt: alt = g.sp.zeit - g.sp.spur[k]; wie = k
	wege[wie] = true; erfolg("wege", wege.size()); return {"Mischer": "Mit dem Laster? Genial!", "Kahn": "Mit dem Kahn! Elegant.", "Flitzer": "In deinem eigenen Flitzer! Respekt.", "Gummi": "Einfach hergefedert! Boing!", "Wolke": "Auf Wolken geschwebt! Schick.", "Honig": "Hochgeklebt! Und gar nicht klebrig.", "Bau": "Selbst gebaut! Sauber."}[wie]
func _k(x: Kiesel) -> Vector3: return x.position + Vector3(0, 2, 0)
func _wer_hat() -> Kiesel:
	for x in g.leute: if x.hat_haus and x.wunsch: return x
	return rita
func _wunsch() -> Dictionary:
	var o: Kiesel = null
	for x in g.leute: if x.wild == null and not x.hat_haus and x.wunsch and (o == null or x.position.distance_to(g.sp.position) < o.position.distance_to(g.sp.position)): o = x
	return _wunsch_von(o)
## Ein Bewohner einer fernen Insel in der Nähe, der noch kein Haus hat
func _fremder() -> Kiesel:
	if not g.viele() or g.rennen.an: return null
	for x in g.leute: if x.wild != null and not x.hat_haus and x.position.distance_to(g.sp.position) < 24: return x
	return null
func _wunsch_von(o: Kiesel) -> Dictionary:
	if o == null: return _t("Rita", "Alle haben ein Haus!", "", -1.0)
	var rez := {Welt.GLAS: "Sand und Glutstein", Welt.MOOS: "Lehm und Leuchtpilz", Welt.KERAMIK: "Lehm und Glutstein"}
	if Welt.gemischt(o.wunsch.m): rez[o.wunsch.m] = " und ".join(Welt.TEILE[o.wunsch.m].map(func(x: int) -> String: return Welt.NAME[x]))
	elif not rez.has(o.wunsch.m): for z: String in Spiel.REZEPT: if Spiel.REZEPT[z] == o.wunsch.m: rez[o.wunsch.m] = " und ".join(Array(z.split("+")).map(func(q: String) -> String: return Spiel.ZUTAT.filter(func(e: Array) -> bool: return e[0] == q)[0][1]))
	var h := g.haus(o.position); var da := g.menge(o.position, 5.5, o.wunsch.m)
	if h.dach and h.zu >= 48: return _t(o.name_, "Fast! Aber wie komme ich hier raus?", "Schneider: noch eine Tür hinein", .7, _k(o))
	if h.gut and da < 50: return _t(o.name_, "Schönes Haus! Jetzt noch mehr %s, bitte." % Welt.NAME[o.wunsch.m], "%s: %s mischen und aufs Haus sprühen" % [Welt.NAME[o.wunsch.m], rez.get(o.wunsch.m, "")], .5 + da / 100.0, _k(o))
	return _t(o.name_, o.wunsch.t, ("Kuppel mit Tür, dazu %s (%s)" + (". Mischen geht überall mit einem Mischtopf (Einrichter)" if o.wild != null and not g._nah and g.lager.get(o.wunsch.m, 0) < 200 else ". Oder stell eine Kopie von Ritas Haus daraus hin: Greifer, Kopieren" if g.vorlagen.is_empty() else "")) % [Welt.NAME[o.wunsch.m], rez.get(o.wunsch.m, "")], minf(1, g.menge(o.position, 5.5, o.wunsch.m) / 50.0) * .5 + (.5 if g.haus(o.position).gut else 0.0), _k(o))
func _moebel(p: Vector3) -> int: return g.de.moebel.filter(func(m: Dictionary) -> bool: return m.p.distance_to(p) < 6.0).size()
## Höchster selbst gebauter Punkt über dem Boden in der Nähe
func _turm(p: Vector3) -> float:
	var h := 0.0
	for x in range(-8, 9): for z in range(-8, 9):
		var q := p + Vector3(x, 0, z); var y := g.w.boden(q.x, q.z)
		if y - p.y > h and not g.w.stoff(Vector3(q.x, y - .1, q.z)) in [Welt.PILZROT, Welt.PILZHELL, Welt.MOOR, Welt.LEHM, Welt.STEIN, Welt.SAND]: h = y - p.y
	return h

func pruefe() -> void:
	match nr:
		0: if g.roh() >= 150: weiter("Lecker! Der Tank füllt sich.")
		1: if g.gebaut >= 60: weiter("Ha! Sehr gut. Aber was ist das?"); _erste_kante()
		23: if g.nacht_.kanten.is_empty(): weiter("Plopp! Rund ist schöner."); if g.nacht_.friedlich(): nr = 9
		24: if g.nacht_.satt > 0 or g.nacht_.stufe > 1: weiter("Hast du gesehen, wie er sich freut?"); g.nacht_.kennt = true
		25: if g.nacht_.naechte > 0 or g.nacht_.friedlich(): weiter("Geschafft! Kein einziges Eck.")
		26: if g.nacht_.stufe > 1 or g.nacht_.friedlich(): weiter("Schau, wie groß er ist!"); g.werkzeug("bruecke")
		2: if g.entdeckt.has(Welt.BETON): frei(3, "kuppel"); g.mat = Welt.BETON; weiter("Beton! Jetzt kannst du auch Kuppeln.")
		20: if g.entdeckt.has(Welt.GUMMI) and g.sp.spur.has("Gummi") and g.sp.hoehe - g.sp.sprung_ab > 2.2: weiter("Boing! Das ist mein Lieblingszeug."); g.feier(g.sp.position)
		3: var h := g.haus(rita.position); if h.dach and h.zu >= 42: frei(7, "tuer"); weiter("Ooh. Gemütlich. Und sehr rund.")
		4: var h := g.haus(rita.position); if h.gut: rita.hat_haus = true; rita.heim = Vector2(rita.position.x, rita.position.z); frei(10, "moebel"); weiter("Frische Luft! Mein erstes Haus ohne Ecken!"); g.feier(rita.position)
		5: if g.menge(rita.position, 6.0, Welt.LEUCHT) >= 60: g.morgen = 9; weiter("Wie schön das leuchtet!"); g.feier(rita.position); g.werkzeug("wand")
		6:
			if g.sp.steht and Vector2(g.sp.position.x - ole.position.x, g.sp.position.z - ole.position.z).length() > 8.5: trocken = true
			if g.sp.schwimmt: trocken = false
			if g.sp.faehrt: trocken = true
			if trocken and g.sp.position.distance_to(ole.position) < 4.5: weiter("Ole: " + _wie()); g.feier(ole.position)
		7: if g.sp.position.distance_to(g.de.antenne.position) < 2.0: g.de.antenne.visible = false; weiter("Antenne! " + _wie()); g.feier(g.sp.position); boot_t = 0; g.de.boot.visible = true
		9: if g.w.abstand(g.de.schluessel.position) > .08 and g.sp.position.distance_to(g.de.schluessel.position) < 7: g.de.schluessel.visible = false; weiter("Der Schlüssel! Ab hinters Steuer."); Sfx.play("schluessel"); for i in 24: g.funke(g.de.schluessel.position, Vector3(randf_range(-2, 2), randf_range(2, 5), randf_range(-2, 2)), Welt.LEUCHT, 1.0)
		10: if g.de.geplatzt >= 5: weiter("Fünf auf einen Streich! Und so viele Beeren!"); g.feier(g.sp.position)
		21: if g.eigene.size() and g.sp.faehrt in g.eigene and absf(g.sp.faehrt.tempo) > 4: weiter("Das fährt ja wirklich!"); g.feier(g.sp.position)
		22: g.rennen.strecke()
		12: if _moebel(_wer_hat().position) >= 2: weiter("Jetzt ist es ein Zuhause!"); g.feier(_wer_hat().position); g.nacht_soll = 1
		13: if g.sp.position.distance_to(asch.position) < 9: weiter("Gut, dass du da bist!")
		14:
			var k := g.menge(g.de.leck, 1.6, Welt.KERAMIK)
			if k >= 32: weiter("Dicht! Du hast die Insel gerettet!"); g.feier(asch.position)
			elif g.w.abstand(g.de.leck) < -.15 and k < 20: g.w.saug(g.de.leck, 1.3); g.hud.sage("Das schmilzt weg! Nimm Keramik."); Sfx.play("zisch"); for i in 20: g.funke(g.de.leck, Vector3(randf_range(-2, 2), randf_range(1, 4), randf_range(-2, 2)), Welt.TURBO, .9)
		15: if _turm(bruno.position) >= 6: weiter("Was für eine Aussicht! Da oben winkt ja jemand!"); g.feier(bruno.position)
		16: if g.sp.position.distance_to(nuri.position) < 6 and g.sp.position.y > 17: weiter("Besuch! " + _wie()); g.feier(nuri.position)
		17: if g.menge(nuri.position, 7.0, Welt.REGEN) >= 60: g.bogen_fest = true; g.nacht_soll = 0; weiter("Schau mal zum Himmel!"); g.feier(nuri.position); _zum_fest()
		18: if fest < 0 and g.sp.position.distance_to(rita.position) < 9: fest = 0; g.nacht_soll = 1; g.tageszeit = 0; g.hud.sage("Auf die runde Welt! Hoch die Schaufeln!"); Sfx.song("fest" if g.einst.musik else "")
	if vorbei(8):
		for x in g.leute:
			if x.wild == null and x.wunsch and not x.hat_haus and x.weg.is_empty() and g.haus(x.position).gut and g.menge(x.position, 5.5, x.wunsch.m) >= 50:
				x.hat_haus = true; x.heim = Vector2(x.position.x, x.position.z); g.feier(x.position); g.hud.sage(x.name_ + ": Genau so hab ich es mir gewünscht!")
				if nr == 11: weiter(x.name_ + ": Genau so hab ich es mir gewünscht!")
	var fr := _fremder()
	if fr and fr.weg.is_empty() and g.haus(fr.position).gut and g.menge(fr.position, 5.5, fr.wunsch.m) >= 50:
		fr.hat_haus = true; fr.heim = Vector2(fr.position.x, fr.position.z); g.feier(fr.position); g.wild.haus_fertig(fr); g.txt_t = 0
		var ge: int = Welt.knete(fr.wunsch.m, [Welt.GUMMI, Welt.LEUCHT, Welt.REGEN, Welt.WOLKE, Welt.TURBO].pick_random()); if ge < 5: ge = fr.wunsch.m
		g.lager[ge] = g.lager.get(ge, 0) + 600; g.neu_entdeckt(ge); g.hud.fund(ge, "Geschenk von %s! 600 mal" % fr.name_)
	# Fremde Häuser zählen auch
	for x: Kiesel in [ole, asch, bruno]: if not x.hat_haus and x.position.distance_to(g.sp.position) < 14 and g.haus(x.position).gut: x.hat_haus = true; g.feier(x.position); g.hud.sage(x.name_ + ": Für mich? Du bist ja rührend!")
	var i := g.de.insel(g.sp.position); if (g.sp.steht and Vector2(g.sp.position.x, g.sp.position.z).distance_to(Deko.INSELN[i]) < 19) and not besucht.has(i): besucht[i] = true
	erfolg("insel", besucht.size()); erfolg("haus", g.leute.filter(func(x: Kiesel) -> bool: return x.hat_haus and x != nuri and x.wild == null).size()); erfolg("misch", g.entdeckt.keys().filter(func(m: int) -> bool: return m < 16).size()); erfolg("deko", g.de.moebel.size())
## Die allererste Kante: klein, langsam, allein
func _erste_kante() -> void:
	if g.nacht_.friedlich(): return
	var a := g.sp.position; var z := g.nacht_.ort; var p := a.lerp(z, .5); var d := (z - a).cross(Vector3.UP).normalized()
	for q: Vector3 in [p + d * 3, p - d * 3, p]: if g.w.boden(q.x, q.z) > Welt.WASSER + .3: p = q; break
	p.y = g.w.boden(p.x, p.z, a.y + 6); var k := g.nacht_.setze(0, p + Vector3(0, 5, 0)); k.tempo = .45; k.tut = Kante.FLIEGT; k.v = Vector3(0, -2, 0); Sfx.play("horn", -8, 1.3)
## Gibt die ersten n Aufsätze frei und das passende Werkzeug in die Hand
func frei(n: int, id: String) -> void:
	if g.formen_frei < n: g.formen_frei = n; g.hud.neu_form = 4.0
	if g.viele(): g.werkzeug(id)
func weiter(s: String) -> void:
	nr = ORDNUNG[ORDNUNG.find(nr) + 1]; g.txt_t = 0; g.hud.sage(s); g.hud.neu_t = 0; Sfx.play("auftrag", -3); g.sich = 99
	for x in g.leute: if x.position.distance_to(g.sp.position) < 12: x.redet = 2.5
func erfolg(id: String, wert: float) -> void:
	if wert <= stand.get(id, 0): return
	for e: Array in ERFOLGE:
		if e[0] != id: continue
		var alt: float = stand.get(id, 0); stand[id] = minf(e[3], wert)
		if alt < e[3] and wert >= e[3]: g.hud.pokal(e[1]); g.nacht_.streu(g.sp.position + Vector3(0, 2.4, 0), 5); g.hud.sage("Erfolg! 5 Murmeln für dich"); Sfx.play("sieg", -5); g.sich = 99
func _zum_fest() -> void:
	var i := 0
	for x in g.leute:
		if x == rita or x.wild != null: continue
		var a := TAU * i / 7.0 + .3; i += 1; var p := Vector2(rita.position.x + cos(a) * 3.2, rita.position.z + 5.5 + sin(a) * 2.4); x.position = Vector3(p.x, g.w.boden(p.x, p.y, rita.position.y + 6), p.y); x.heim = p; x.weg = []

func schritt(dt: float) -> void:
	g.de.schluessel.visible = nr == 9; _leben(dt)
	if g.sp.faehrt and g.sp.faehrt != g.de.kahn: erfolg("tempo", absf(g.sp.faehrt.tempo) * 3.6)
	erfolg("hoch", g.sp.hoehe - g.sp.sprung_ab if g.sp.schwebe <= 0 else 0.0); erfolg("rutsch", g.sp.rutsch)
	# Plaudern
	_red -= dt
	if _red < 0:
		_red = randf_range(6, 11); var o: Kiesel = null
		for x in g.leute: if x.position.distance_to(g.sp.position) < 7 and (o == null or randf() < .5): o = x
		if o and REDEN.has(o.name_): o.satz = REDEN[o.name_].pick_random(); o.satz_t = 4.2; o.redet = 2; Sfx.play("plapper", -14, 1.5 - o.scale.x * .5)
	if boot_t >= 0:
		boot_t += dt; var k := minf(1, boot_t / 9.0); k = 1 - pow(1 - k, 2); g.de.boot.position = Vector3(lerpf(22, 5, k), g.de.boot.position.y, lerpf(64, 17.6, k)); g.de.boot.rotation.y = PI + .3
		if boot_t > 9.5: boot_t = -1; nachbarn(); nr = 11; g.hud.neu_t = 0; g.hud.sage("Drei neue Nachbarn sind da!"); Sfx.play("sieg", -4); g.sich = 99
	if fest >= 0:
		var alt := int(fest * 2.2); fest += dt
		if int(fest * 2.2) != alt:
			var p := rita.position + Vector3(randf_range(-9, 9), randf_range(9, 15), randf_range(-9, 9)); var m: int = [Welt.GUMMI, Welt.LEUCHT, Welt.KERAMIK, Welt.SEIFE, Welt.TURBO, Welt.WOLKE].pick_random(); Sfx.play("rakete", -8, randf_range(.8, 1.3))
			for i in 26: var d := Vector3(randf() - .5, randf() - .5, randf() - .5).normalized(); g.funke(p, d * randf_range(5, 7), m, 1.5)
			for x in g.leute: x.jubel = maxf(x.jubel, 1.0)
		if fest > 22: fest = -1; nr = FREI; g.nacht_soll = 0; g.txt_t = 0; g.hud.neu_t = 0; g.hud.sage("Danke fürs Bauen! Ab jetzt ist alles erlaubt."); Sfx.song("insel" if g.einst.musik else ""); g.sich = 99
func nachbarn() -> void:
	for i in 3: var e: Array = NACHBARN[i]; var x := g.mensch(e[0], e[1], e[2], e[3], Vector2(3.5 + i * 1.2, 13.2)); x.position.y = 8; x.jubel = 2; x.wunsch = {"m": e[5], "t": e[6]}; x.heim = e[4]; x.weg = [Vector2(2 + i, 11), e[4]]


# ---------- Leben auf der Insel ----------
const SAGT := {"stempel": ["Das kenn ich doch!", "Zwillinge!", "Hab ich gerade doppelt gesehen?"], "kuppel": ["Rund! Einfach rund!", "Da passt ja ein Wal rein."], "wand": ["Eine Wand ohne Ecken. Verrückt.", "Dahinter kann man sich gut verstecken."], "bruecke": ["Wohin geht es da?", "Ich geh mal zur Probe drüber."], "ring": ["Hier drin fühl ich mich sicher.", "Rundherum rund!"], "rampe": ["Da geht es hoch!", "Mit Schwung geht das."], "platte": ["Hier könnte man tanzen.", "Schön eben!"], "turm": ["Von da oben sieht man bestimmt alles!", "Mir wird schon beim Gucken schwindelig."], "roehre": ["Hallooo! Es hallt!", "Eine Abkürzung!"], "haus": ["Kann man da einziehen?", "Sogar mit Fenstern!"], "zelt": ["Campen!", "Wo ist das Lagerfeuer?"], "schale": ["Eine Badewanne?", "Da passt viel Suppe rein."], "zinnen": ["Wie eine Burg!", "Fühlt sich königlich an."], "tor": ["Hereinspaziert!", "Ein Tor ohne Tür. Praktisch."], "treppe": ["Stufe für Stufe!", "Puh, Treppensteigen."], "wendel": ["Mir wird schwindelig.", "Rundherum nach oben!"], "hut": ["Ein Pilz zum Unterstellen!", "Schatten!"], "kegel": ["Spitze!", "Ein Berg für mich allein."], "rutsche": ["Darf ich zuerst?", "Huiii!"], "strang": ["Ist das Kunst?", "Sieht aus wie eine Nudel.", "Ich finde, da fehlt noch Schwung."]}
const STOFFSATZ := {Welt.GUMMI: ["Boing! Boing!", "Ich fliege!"], Welt.SEIFE: ["Huiii!", "Vorsicht, glatt!"], Welt.REGEN: ["So viele Farben!"], Welt.WOLKE: ["Wie auf Wolken!"], Welt.LEUCHT: ["Da kann ich nachts lesen."], Welt.TURBO: ["Meine Füße wollen los!"], Welt.GLAS: ["Ich seh dich!"], Welt.KERAMIK: ["Ich kann mich drin sehen!"], Welt.HONIG: ["Mmh. Darf man das essen?"]}
const MOEBELSATZ := {"hocker": "Aah. Genau meine Höhe.", "bett": "Nur fünf Minuten ...", "teppich": "So flauschig!", "tisch": "Gibt es Kuchen?", "lampe": "Hübsches Licht.", "blume": "Riecht nach Sommer.", "regal": "Da passt mein Steinchen rein!", "tuer": "Klopf, klopf!", "fahne": "Salutieren!", "tor": "Auf die Plätze, fertig ...", "topf": "Blubbert schön!"}
func neuer_bau(f: String, m: int, p: Vector3, n: int) -> void:
	if f == "strang": _klumpen += n; if _klumpen < 45: return
	_klumpen = 0; bauten.append({"f": f, "m": m, "p": p, "t": g.t, "wer": []}); if bauten.size() > 10: bauten.pop_front()
func _darf(x: Kiesel, wer: String) -> bool:
	if not x.tut.is_empty() or x.weg.size() or x.name_ == wer or x.position.distance_to(g.sp.position) > 28: return false
	if x == rita and (not vorbei(5) or vorbei(16)) or nr in [17, 18]: return false
	return x.hat_haus or x.wunsch.is_empty()
## Freie Bahn auf Kopfhöhe, trockener Boden, keine Kletterei
func _bahn(a: Vector3, b: Vector3) -> bool:
	var d := b - a; d.y = 0; var l := d.length(); if l < .3: return true
	var y := a.y
	for i in range(1, ceili(l / .8) + 1):
		var q := a + d * minf(1, i * .8 / l); var h: Variant = g.w.strahl(Vector3(q.x, y + 1.0, q.z), Vector3.DOWN, 2.2)
		if h == null or h.y < Welt.WASSER + .1 or g.w.abstand(Vector3(q.x, h.y + .95, q.z)) < .25: return false
		y = h.y
	return true
func _leben(dt: float) -> void:
	for x in g.leute:
		if x.tut.is_empty(): continue
		var T := x.tut; T.um += dt
		match T.ph:
			0:
				if x.weg.is_empty() or T.um > 14:
					if Vector2(x.position.x - T.p.x, x.position.z - T.p.z).length() < T.nah + .9: T.ph = 1; T.t = randf_range(6, 11); _angekommen(x, T)
					else: _geh_heim(x)
			1: T.t -= dt; if T.t < 0: x.steh_auf(); _geh_heim(x)
			2: if x.weg.is_empty() or T.um > 45: x.weg = []; x.tut = {}
	_lt -= dt
	if _lt > 0 or not stand_frei(): return
	_lt = 1.2; var x: Kiesel = g.leute.pick_random()
	if not _darf(x, g.texte().wer): return
	var z := {}
	for b: Dictionary in bauten: if g.t - b.t < 90 and not x.name_ in b.wer and b.p.distance_to(x.position) < 15: z = b
	if z.is_empty() and g.de.moebel.size() and randf() < .5:
		var m: Dictionary = g.de.moebel.pick_random()
		if m.p.distance_to(x.position) < 13 and not g.leute.any(func(o: Kiesel) -> bool: return o.tut.get("m") is Dictionary and o.tut.m.p == m.p): z = m
	if z.is_empty(): return
	var nah := .1 if z.has("art") or ((Welt.kann(z.m, Welt.GUMMI) or Welt.kann(z.m, Welt.SEIFE)) and z.f == "strang") else 1.4 if z.f == "strang" else 3.6; var d: Vector3 = z.p - x.position; d.y = 0; var p: Vector3 = x.position + d * maxf(0, 1 - nah / maxf(.1, d.length()))
	if z.has("wer"): z.wer.append(x.name_)
	if not _bahn(x.position, x.position + d * maxf(0, 1 - maxf(nah, 1.1) / maxf(.1, d.length()))): return
	x.tut = {"ph": 0, "p": Vector3(z.p.x, z.p.y, z.p.z), "nah": nah, "t": 0.0, "um": 0.0, "z": z, "m": z if z.has("art") else null, "ab": x.position}; x.weg = [Vector2(p.x, p.z)]
func stand_frei() -> bool: return g.stand == "spiel" and fest < 0
func _angekommen(x: Kiesel, T: Dictionary) -> void:
	var z: Dictionary = T.z; var st: int = Welt.TEILE[z.m].pick_random() if Welt.TEILE[z.m].size() else z.m
	if z.has("art"):
		if not g.de.moebel.has(z): T.t = 0; return
		x.sag(MOEBELSATZ[z.art])
		if z.art in ["hocker", "bett", "teppich"]: x.nimm_platz(z)
	else: x.sag((STOFFSATZ[st] if STOFFSATZ.has(st) and randf() < .7 else SAGT.get({"bogenwand": "wand"}.get(z.f, z.f), SAGT.strang)).pick_random()); x.jubel = 1.2; x.huepft = Welt.kann(z.m, Welt.GUMMI)
	if x.position.distance_to(g.sp.position) < 12: Sfx.play("plapper", -14, 1.5 - x.scale.x * .5)
func _geh_heim(x: Kiesel) -> void: x.tut.ph = 2; x.tut.um = 30.0; x.weg = [Vector2(x.tut.ab.x, x.tut.ab.z)]

func wagen_da(m: int) -> void:
	stoffe[m] = true; erfolg("flitz", stoffe.size())
	for x in g.leute: if x.position.distance_to(g.sp.position) < 16: x.sag(["Das fährt?!", "Darf ich mitfahren?", "Sowas will ich auch!"].pick_random()); x.jubel = 1.5
func rennen(gewonnen: bool) -> void:
	if nr == 22: weiter("Kiri: Unfassbar, du hast gewonnen!" if gewonnen else "Kiri: Ha! Aber knapp war es.")
