# Stand von Dollopelago

Zuletzt: 27.12.2026 (neunter Ausbau: Auswahl stark vereinfacht, am Handy und am PC gleich). Spielbar unter **https://ercan1987.github.io/dollopelago/**. In jedem neuen Chat zuerst diese Datei lesen.

## Was Ercan will (zuerst lesen)
- **Bauen und Crafting nach der Minecraft-Idee in der Ich-Perspektive**, eigenständig, **rund statt viereckig**, darf weder aussehen noch sich anfühlen wie Minecraft
- Nicht in ein anderes Spiel abdriften (Bruchbude und Hochhaus waren ihm „ein komplett anderes Game“)
- Klare Führung und Ziel, lebendig (Bewohner, Fahrzeuge, Schlüssel), am Handy flüssig, darf sich nicht wie Arbeit anfühlen
- Ziel seit 26.12.2026, wörtlich: „komplett neue Qualitätsebene“, „Wir wollen das neue Minecraft sein“
- Seit 26.12.2026 **komplett getrennt von Rohbau**: eigenes Repo, eigener Chat, eigener englischer Name

## Neunter Ausbau: Auswahl (27.12.2026)
**Was Ercan gesagt hat:** „Ich finde die steuerung noch ziemlich hakelig was auswahl der ganzen sachen angeht. Sollte viel einfacher gehen.“

**Grundidee: aussuchen heißt sofort sehen.** Vorher: Kiste auf, Seite suchen, Werkzeug antippen, dann die Stelle antippen. Jetzt: Gruppe antippen, Form antippen, sie steht da und wechselt live.
- **Sieben feste Gruppen** statt zehn Aufsätzen, immer am selben Platz (`Former.WAFFEN`): Kneten, Haus, Formen, Wand, Weg, Ändern, Möbel. **Neue Funktion: nur dort eintragen**, dazu `KOPF` (Kopf der Pistole) und ein Zeichen in `tools/zeichen.gd`. Gürtel und Kiste gibt es nicht mehr. `wahl` und `form` alter Spielstände werden einmal zurückgesetzt (`waffen` = 2)
- **`Spiel.hol(id, neu)`** wechselt das Werkzeug, **`Hand.stell_hin(alt, af)`** stellt es sofort vor den Spieler oder an den Platz des bisherigen Stücks. Gleiche Art behält Enden, Richtung und Breite. Ist der Stoff fast leer, nimmt es den vollsten
- **Handy** (`pult.gd`): Reihe unten, `offen` sagt, was darüber aufgeklappt ist (`_klapp`, `_kachel`). Hochschieben und loslassen wählt in einem Zug. Stoff und Maße klappen genauso auf. Berührt man die Welt, klappt es zu. Solange es offen ist, schaut die Kamera tiefer (`Spieler.tiefer`), damit das Teil darüber zu sehen ist
- **Griffe am Teil** (`Hand.griffe_da`, `_dehne`): Mitte schieben, rechts Breite, oben Höhe, links drehen (antippen dreht 45 Grad), an langen Teilen die Enden. Zwei Finger gehen weiterhin
- Versetzen: Bauwerk antippen, es steht sofort zum Schieben da. Kopieren: Die Kopie steht gleich daneben, der Blick schwenkt hin
- **PC:** 1 bis 7 Gruppe (noch mal: nächste Form), **Mausrad wechselt die Form**, Q zeigt alles auf einen Blick mit freier Maus (`stand = "kiste"`, `Pult.palette`), T wechselt den Stoff (Umschalt T zurück). Im Feinbau tauschen die Zifferntasten das Stück live
- Möbel haben eigene Zeichen. Der Zeichenbogen ist jetzt 1024 x 1280, elf große Plätze sind frei
- „Kuppel mit Tür“ heißt jetzt „Iglu“
- Einführung am Handy erscheint noch einmal (`einst.lern` = 2)

**Tests:** `finger` prüft Auswahl, Live-Wechsel, Griffe und Kopie auf 844x390, 390x844, 667x375 und 1024x768. `fein 1280x720` prüft Tasten, Rad und Q (ohne Größe ist das Testfenster zu klein für Klicks)
**Nicht geprüft:** echtes Handy und iPhone in der Hand

## Achter Ausbau: Handy (26.12.2026)
**Was Ercan gesagt hat:** „Die steuerung und ui auf mobile muss extrem optimiert werden. Ich habe schwierigkeiten richtig zu spielen“. Er spielt also am Handy.

**Grundidee: antippen statt zielen.** Vorher lagen über 25 kleine Knöpfe auf dem Schirm, gezielt wurde nur mit der Bildmitte, und der Daumen klemmte beim Ziehen in der Ecke.
- **`scripts/hand.gd` (Klasse `Hand`, `g.hd`): alles, was Finger tun.** Links laufen (Stick springt unter den Daumen). Rechts wischen schaut um, langsam genau, schnell weit. **Antippen** benutzt das Werkzeug genau dort (`tipp`, `zeig` ist der Punkt, `strahl` macht daraus die Zielrichtung). **Liegen lassen** saugt dort, ein Ring füllt sich vorher (`LANG`). Beim Kneter knetet es
- **Stück anfassen:** Nach dem Antippen steht das Teil zur Einstellung (Feinbau, am Handy immer an, abschaltbar mit „Erst einstellen“). Ein Finger schiebt (`fass`, `schiebe`), bei Wänden und Brücken lassen sich die Enden ziehen, zwei Finger ziehen größer und drehen (`_kneife`). Haken baut, Kreuz verwirft. Die Kamera steigt dabei hoch (`Spieler._ueberblick`)
- Am Handy gibt es keine ständige Vorschau in der Bildmitte mehr, nur wenn man tippt oder Bauen hält
- Bauen oder Saugen halten und den Daumen wegziehen dreht von selbst weiter. Zielhilfe zieht zu Kanten (`_hilf`), Tippen neben Kante oder Bewohner trifft trotzdem
- **Fahren:** Pedale rechts, links nur lenken. Zu Fuß hüpft man von selbst über Stufen und niedrige Mauern (`Spieler.selbst`, in den Optionen)
- **`scripts/pult.gd` (Klasse `Pult`, `hud.pult`): die ganze Anzeige am Handy.** Die alte Anzeige in `hud.gd` gilt nur noch für den Rechner. Rechts vier Daumenknöpfe, unten die Auswahl (siehe neunter Ausbau)
- Auftragskarte ist schmal und klappt bei Neuem 9 Sekunden auf, Antippen klappt sie auf und zu. Beim ersten Start kommt „So spielst du“ (`stand = "lern"`, `einst.lern`), später über die Optionen
- Beim Spielen ist die Anzeige größer als in den Tafeln (`_fit`, `_tafel`): kurze Seite 372 Punkte, also etwa ein Punkt je Handy-Punkt. Querformat hat 62 statt 72 Grad Blickwinkel, dadurch ist alles größer
- **Fehler behoben (auch am Rechner):** An eine Wand gedrückt konnte man nicht springen

**Tests:** `tests/lauf.sh finger schnell 844x390 --touch` (auch 390x844) spielt nur mit Fingern: laufen, umsehen, halten, antippen, schieben, zwei Finger, Kiste, versetzen, Kanten, fahren, hüpfen, Kuppel und Tür für Rita. `weg --touch` spielt die Geschichte mit `einst.stellen = false`. `knoepfe` braucht Größen als Angabe und höchstens vier auf einmal (`lauf.sh` zeigt nur 120 Zeilen). Dazu Chrome als Handy mit echten Berührungen, `?werte` liefert dafür Knopforte, Griff, Ort und Blick
**Nicht geprüft:** echtes Handy und iPhone in der Hand

## Siebter Ausbau: Optimierung (26.12.2026)
**Was Ercan gesagt hat:** „Bitte weiter optimieren“. Gemeint ist das Vorhandene, keine neuen großen Dinge. „Würfeltürme“ (Runde 2) erst nach seinem Urteil zu den Werkzeugen.

- **Fehler behoben:** In der Fassung davor waren alle Meldungen (`Hud.sage`) unsichtbar, außer auf kleinen Handys quer. Ursache war die Einzeilen-Falle. `fein` prüft jetzt mit `hud.sag_ort`, ob eine Meldung wirklich gemalt wird
- **Vorschau:** nah an der Kamera durchsichtig statt Nebel, beim Laufen blasser (`_da`). Formen entstehen nie im eigenen Körper (`_platz`, `_gefangen`): volle rücken nach vorn, hohle gehen um den Spieler herum
- **Preis:** Der angezeigte Preis ist genau der bezahlte (`bezahlt` im Auftrag)
- **Flächen** (`Welt._teilnetz`): Punkte liegen genau auf der Form, Vierecke werden entlang der Kante geteilt (vorher hatten Mauerkronen Zacken), Schattierung zwischen acht Nachbarn gemittelt (vorher Streifen), Gebautes setzt sich am Rand gegen den Boden durch. Danach immer neu backen: `godot --headless --path . -s tools/backen.gd && python3 tools/packen.py`. Die Insel selbst bleibt gleich, alte Links gelten weiter
- **Anzeige:** Zwei Ebenen. `ruhig` (Auftrag, Waffen, Vorrat, Knöpfe) wird nur neu gemalt, wenn sich `_schluessel()` ändert. **Neues, das dort steht, muss in den Schlüssel.** Alle Zeichen kommen aus einem Bild, `assets/ui/zeichen.res`, gemalt von `tools/zeichen.gd`
- **Tempo (gemessen am Rechner):** Zeichenaufrufe am Start 196 auf 108, am Berg 180 auf 92. Bauwerk anschauen: längstes Bild 20 auf 5 ms, weil Suche und Leuchthülle über mehrere Bilder verteilt sind. Kopieren, Einfügen und Räder brauchen weiter einmal etwa 17 ms
- **Tipp:** Beim dritten Bauwerk weist das Spiel einmal auf den Feinbau hin (`einst.tipp_fein`)
- **`tools/fallen.py`** merkt sich geprüfte Stellen (`--gut`, `tools/fallen_gut.txt`). `web/bauen.sh` baut nicht, solange ungeprüfte Stellen offen sind

**Nicht geprüft:** echtes Handy und iPhone, Klänge mit dem Ohr

## Sechster Ausbau: Werkzeugwaffe, Feinbau, Werkstatt (26.12.2026)
**Was Ercan gesagt hat:** „damit wir etwas mehr kontrolle über das bauen und platzieren haben. Es soll unterschiedliche Waffenfunktionen geben, die z.b. ganze kuppeln bauen, wände oder ganz viele andere arten von möglichkeiten etwas zu modellieren. Für den test am anfang würde ich erstmal alle freischalten“.

**Zehn Aufsätze, 41 Funktionen** (`Former.WAFFEN`, `Former.FUNK`, Maße in `Former.MASS`)
1. Sprüher: Strang, Weg, Zaun. 2. Kuppelkanone: Kuppel, Kuppel mit Tür, Rundhaus, Zelt, Schale, Kugel. 3. Mauerwerfer: Wand, Bogenwand, Ringmauer, Zinnenmauer, Torbogen. 4. Brückenschläger: Brücke, Rampe, Treppe, Platte. 5. Turmbauer: Turm, Wendeltreppe, Säule, Pilz, Kegel. 6. Röhrenbohrer: Röhre, Rutsche, Tunnel, Graben. 7. Schneider: Tür, Fenster, Loch, Kappen. 8. Kneter (Pinsel): Glätten, Ebnen, Heben, Senken, Umfärben. 9. Greifer: Versetzen, Kopieren, Einfügen, Räder. 0. Einrichter: Möbel
- Ablauf im Code: Zielen ergibt eine **Haltung** (`_ziele`: Ort, Größe, Richtung), daraus rechnet `_planen` Vorschau, Kosten und Aufträge. Neue Funktion = Zeile in `WAFFEN`, `FUNK`, `MASS`, ein Zweig in `_planen` (und `kosten`), Form in `Welt.form` und `Welt.rahmen`, Zeichen in `tools/zeichen.gd` (danach `sh tools/zeichen.sh`)
- `g.werkzeug("kuppel_tuer")` nimmt eine Funktion in die Hand (Geschichte und Tests). `g.form` ist der Aufsatz, `fo.wahl` die Funktion darin, `fo.mass` die eingestellten Maße
- Schneiden und Bohren sind Aufträge mit `weg: true` (`Welt.abtrag`), Kneten ist `Welt.knete_pinsel`, ganze Bauwerke findet `Welt.ding` (zusammenhängend, höchstens etwa 19 m). Unter Bewohnern und dem Urklecks wird nichts weggenommen (`_trifft`)
- Die Pistole sieht je Aufsatz anders aus (`Spieler.aufsatz`), beim Bauen fliegt ein Klecks zur Stelle, dort wächst die Form (`_schuss`, `warte` im Auftrag)
- **Feinbau** (Taste C, am Handy immer an, siehe achter Ausbau): Nach dem Loslassen bleibt die Vorschau stehen. Breite, Höhe, Länge, Ebene, Drehen, Seite, Tiefe einstellen, dann links klicken oder „Bauen“. Rechts oder „Weg“ verwirft. Rad, Umschalt und Rad, Pfeile, Umschalt und Pfeile, R
- Ohne Feinbau: Rad beim Drücken ändert die Höhe, Umschalt und Rad die Größe. R dreht (nicht mehr Zurück, das ist Z)
- **Alles frei:** `Spiel.ALLES_FREI := true`. Auf `false` gibt es die Aufsätze wieder der Reihe nach (`Auftraege.frei`), die Reihenfolge muss dann noch einmal durchdacht werden
- **Werkstatt** (Knopf auf dem Titel): frische Insel, Stoff ohne Ende, keine Nächte, nichts wird gespeichert, „Drei Kanten rufen“ in den Optionen (`Spiel.werk`). Der eigene Spielstand bleibt unberührt
- Nebenbei gefunden: Die Kanten rollten seit Runde 1 nicht sichtbar, sie sprangen von Feld zu Feld (ein `else` hing am falschen `if`). Jetzt rollen sie

**Tests:** `tests/lauf.sh fein schnell` (Auswahl, alle Regler bei allen Formen, Versetzen, Treppe, Haus und Wendeltreppe begehen), mit `390x844 --touch` alles nur über die Knöpfe. `formen schnell` baut jede Funktion einmal und vergleicht die angezeigten Kosten mit den echten
**Nicht geprüft:** echtes Handy und iPhone, die neuen Klänge mit dem Ohr.
**Zweite Falle in GDScript:** Ein `else` in der nächsten Zeile gehört zum inneren `if` der Zeile darüber (`if a: x; if b: y` und darunter `else:`). `tools/fallen.py` findet jetzt auch das. Außerdem: gepackte Felder (`w.S`) sind Verweise, für einen Schnappschuss `.duplicate()`

## Fünfter Ausbau: Bauwerkzeug und „Rund gegen Eckig“, Runde 1 (26.12.2026)
**Was Ercan gesagt hat:** Spielziel unklar, Aufsaugen und unförmige Masse ausscheiden, herumfliegen wie ein Silver Surfer, „immer dasselbe“, kein Überlebensdrang, kein Aufbaugefühl, keine belohnenden Errungenschaften. Zum Vorschlag „Rund gegen Eckig“: „ja sehr gute ideen“. Dazu: Pistole und Formen sind „sehr unkontrolliert“, man baut „irgendwelche merkwürdigen formen“, es soll schöner und kontrollierter werden, „dass man auch sieht wo und was man da gerade baut bzw beschiesst“.

**Bauwerkzeug** (`scripts/former.gd`, `shaders/geist.gdshader`)
- Vor dem Drücken steht schon die echte Form in echter Größe und Farbe da, am Boden ein Ring, unter dem Fadenkreuz Name, Maß und Kosten. Rot, wenn der Stoff nicht reicht. **Gebaut wird genau die Vorschau, halbe Formen gibt es nicht mehr**
- Größe kommt vom Zielen, nicht vom Halten: drücken, ziehen, loslassen. Antippen baut das Standardstück. Wände rasten in 15 Grad und an anderen Wandenden ein (`enden`)
- Varianten je Form: seit dem sechsten Ausbau die Funktionen der Aufsätze, siehe oben
- Freihand: Der Stift läuft dem Blick leicht nach (ruhige Linie), beginnt immer auf etwas Festem und schaut durch den eigenen frischen Strang hindurch (`_durch`). Vorher kroch er auf sich selbst zum Spieler, daher die Klumpen. Stehen bleiben lässt den Klecks wachsen
- Saugen zeigt mit einem Ring, was gleich weg ist, und nennt Pflanzen, Tiere und Möbel beim Namen. Gebautes gibt zurück, was es gekostet hat (vorher das Dreifache)
- Ring im Boden: Uniforms `ziel` und `zielf` in `boden`, `glas` und `gras`, gesetzt von `Spiel.ring()`. Die Vorschau dehnt feste Netze im Shader (`dehn`, `ring`, `bogen`), kein neues Netz je Bild
- Flächen sind glatter: Richtung und Nischenschatten in `_teilnetz` werden genauer gerechnet. Dafür wurden die Netze in `insel.bin` neu gebacken, die Insel selbst ist unverändert, alte Links gehen

**Rund gegen Eckig, Runde 1** (`scripts/nacht.gd`, `scripts/kante.gd`)
- **Ziel:** Der Urklecks in der Inselmitte soll wachsen und rund bleiben. Kanten (Würfel) kommen nachts in drei Wellen übers Meer und beißen sich zu ihm durch
- Tag 240 s, Nacht höchstens 105 s, 50 s vorher roter Pfeil und Horn. Sind alle Kanten rund, geht sofort die Sonne auf. Nur auf der Heimatinsel und nur, wenn der Spieler dort ist
- Kanten rund machen: einsaugen, besprühen (Zielen auf eine Kante schießt, egal welche Form gewählt ist) oder überfahren. Drei Größen, große zerfallen in drei kleine
- Stoffe als Wand oder Schuss: Gummi schleudert zurück, Honig klebt fest, Seife lässt wegrutschen, Wolke hebt an, Keramik und Beton halten Bisse länger aus. Alles über `Welt.kann`, Mischungen können beides (`pralle`, `spruehe`)
- **Murmeln** gibt es für Kanten, überstandene Nächte, Schätze (6) und Erfolge (5). Neben dem Urklecks fliegen sie von selbst zu ihm. Stufen bei 8, 25 und 60 Murmeln: Tank 900, 1500, 2500, 4000 je Stoff, ab Stufe 2 spuckt er selbst, das kleine Dorf ringsum wächst mit
- Drei Treffer: umgekippt, ein Viertel vom Tank weg. Ist der Urklecks ohne Leben, wird er bis zum Morgen eckig und verliert die Hälfte der gesammelten Murmeln dieser Stufe. Sonst geht nichts verloren
- Geschichte: neue Aufträge 23 bis 26 (erste Kante nach etwa einer Minute, füttern, erste Nacht, Stufe 2). Danach ist der Hunger des Urklecks das Dauerziel, bis Stufe 4
- Optionen „Kanten: Aus, nur bauen“ (`einst.friedlich`), dann stecken Murmeln in den Beerenblasen. Alte Spielstände behalten ihren Vorrat, der Urklecks stellt sich vor und die erste Nacht kommt bald danach
- Werte zum Nachstellen stehen oben in `nacht.gd` und `kante.gd`. Rechenzeit in Nacht 5 im Mittel 1 ms je Bild

**Als Nächstes, erst nach Ercans Urteil:** Runde 2 mit Würfeltürmen auf den acht Landschaften, jeder bringt eine Fähigkeit (Schweben, Tempo, hohe Sprünge dann nicht mehr von Anfang an). Runde 3 mit Berufen für Bewohner, Großem Würfel als Ende und immer schwereren Nächten. Bilder der Idee in `konzept/`.
**Nicht geprüft:** echtes Handy und iPhone, ob die Nächte für Menschen richtig schwer sind (Testspieler zielen perfekt), Nachtmusik mit dem Ohr.
**Falle:** In GDScript hängt bei `if a: x; if b: y; z` in einer Zeile auch `z` am inneren `if`. `python3 tools/fallen.py` findet solche Stellen in neuem Code. Hat diesmal zwei echte Fehler gefunden, vor jedem Veröffentlichen laufen lassen

## Name
- **Dollopelago** = dollop (Klecks) + archipelago (Inselgruppe). Ercan wollte einen Namen, den es im Netz noch nie gab
- Geprüft am 26.12.2026, exakte Schreibweise: Google („did not match any documents“), DuckDuckGo, Bing, Steam, itch.io, Google Play, GitHub, npm ohne Treffer, dollopelago.com nicht registriert. Nicht geprüft: Markenregister, Apple App Store. Die Domain ist nicht gekauft

## Umzug von Rohbau (26.12.2026)
- Vorher Ordner `insel/` im Repo `ercan1987/rohbau`, Verlauf ist mitgekommen. Unter der alten Adresse liegt nur eine Weiterleitung, die geteilte Inseln (`#i=`) mitnimmt
- Spielstände liegen im Browser je Spielname. `umzug()` in `spiel.gd` übernimmt einmalig den Stand von „Rohbau Insel“ (gleiche Domain ercan1987.github.io). **Zieht das Spiel auf eine eigene Domain, gehen Spielstände nicht mit**
- `config/name` in `project.godot` nicht mehr ändern, sonst sind Spielstände weg

## Vierter Ausbau: das endlose Archipel (26.12.2026)
Die drei Säulen: endlose Welt, Stoffe mischen ohne Ende, schönere Welt mit Gründen zum Entdecken.
- **Endlose Welt** (`archipel.gd`): Feld von 128 x 128 m mit je einer Insel, acht Landschaften (Wiese, Wüste, Pilzwald, Vulkan, Zuckerland, Schneeland, Kristallreich, Korallenriff), acht Bodenformen, dazu Bausteine (Bögen, Riesenpilze, Höhlen, Kristalle, Iglus, fliegende Inseln, Ruinen). Alles entsteht aus der Feldnummer: **jeder Spieler findet dieselben Inseln**. Wer den Generator ändert, verschiebt Bauten in alten Spielständen (gespeichert werden Teilnetze von 8 x 8 x 8 Zellen)
- **Wanderndes Fenster** (`welt.gd`, Abschnitt „Das wandernde Fenster“): Im Speicher liegen immer 256 x 64 x 256 Zellen rund um den Spieler. `Welt.O` und `Welt.ecke` wandern in Schritten von 12,8 m mit, kopiert wird mit `Image.blit_rect` in einem Rutsch. Zellnummern gelten nur bis zum nächsten Wandern, dauerhaft ist nur `_key()`. Orte außerhalb: `Welt.drin(p)` fragen, sonst Luft. `sofort(p)` lädt einen Ort auf einen Schlag (Laden, Reisen, Tests!). Auf der Heimatinsel ist `ecke` (0, 0), dort ist alles wie früher
- **Fernsicht, Bewohner, Schätze** (`wildnis.gd`): grobe Netze aller Inseln bis 330 m, im Fenster schneidet der Shader sie weg. Echte Pflanzen ab 78 m vom Ufer. Je Insel bis zu drei Schätze (einer vergraben, Funken zeigen die Stelle) und oft ein Bewohner, der sich ein Haus aus einem bestimmten Stoff wünscht
- **Stoffe** (Tabellen oben in `welt.gd`): 11 gemischte Grundstoffe, daraus 55 Zweier und 165 Dreier, zusammen **231**. Jeder kann alles, was in ihm steckt: immer `Welt.kann(m, Welt.GUMMI)` fragen, nie `m == Welt.GUMMI`. Im Mischer lassen sich fertige Stoffe miteinander und mit jeder Zutat verkneten, mehr als drei halten nicht. Nummern 22 bis 241 sind fest vergeben, ab 242 Böden der fernen Inseln, 249 bis 255 frei
- **Mischtopf** (Möbel): mischen überall. **Karte** im Stern-Buch: nach Hause reisen oder zu Inseln mit aufgestellter Fahne
- **Aussehen**: Boden mit Fingerspuren aus einer Rauschtextur (`rauschen.bin`, gebacken von `tools/rauschen.py`, formt auch die Inseln, **nicht ändern**), warmes und kühles Licht, dichtes Gras mit Blumen, das ausweicht (`gras.gd`, nur im Umkreis von 30 m), gefärbtes Glas, neue Bäume
- **Speichern**: Heimatinsel weiter in `insel2.dat`, ferne Inseln in `welt.dat`. **Links** Fassung 3 (Stoffe mit acht Bit), Fassung 1 und 2 werden gelesen und getestet. Im Link steckt nur die Heimatinsel
- **Rechenzeit** (`tests/lauf.sh kosten schnell`): Fensterschritt 6 ms, Brocken 15 ms (auf viele Bilder verteilt), Teilnetz 0,3 ms. Im Browser etwa anderthalbmal so lang. Geprüft im Chrome auch vierfach gebremst
- Fallen: `for x in L: a; if b: return` in einer Zeile gehört **ganz** in die Schleife. `if a: x; if b: y` und darunter `else` hängt am inneren `if`. Beides hat hier echte Fehler gemacht
- Noch nicht geprüft: echtes Handy und iPhone, ob das Tempo dort bei langen Fahrten reicht, ob es Menschen Spaß macht
- Nächste Ideen: zusammen spielen (bräuchte Server oder Datenbank, also Ercans Freigabe), Tiere je Landschaft, Unterwasserwelt, eigene Musik je Landschaft, Boot aus eigenem Stoff mit Segel, Insel samt Fahne per Link empfehlen

## Das Spiel (Stand 25.12.2026, dritter Ausbau)
Ercan hat am 25.12. zugestimmt: erste 5 Minuten, kleinere Engine, Teilen per Link, Handy-Feinschliff, alles nacheinander. Ist umgesetzt.
- Kern: Saugen, Mischen (8 Zutaten, 12 Entdeckungen), Formen (Strang, Kuppel, Wand, Brücke, Möbel, Turm, Röhre, Vorlage). Alles verschmilzt. Rückgängig für die letzten 12 Bauten
- **Anfang**: saugen, sprühen, Schlüssel aus dem Boden saugen, mit dem Mischer fünf Beerenblasen platt fahren, Gummi mischen und hüpfen. Erst danach Beton und das erste Haus. Reihenfolge steht in `ORDNUNG` in `auftraege.gd`, die Nummern der Aufträge bleiben fest (alte Spielstände)
- **Mehrere Wege** zu Ole, Antenne und Nuri (Brücke, Mischer, Kahn, Gummi, Honig, Wolke), die Bewohner kommentieren den Weg
- **Bewohner reagieren** (`_leben` in `auftraege.gd`): schauen sich Bauten an, hüpfen auf Gummi, rutschen auf Seife, sitzen und schlafen auf Möbeln, gehen wieder heim
- **Vorlagen**: Gebautes in einer Kugel kopieren und aus beliebigem Material neu hinstellen, mit Fundament am Hang (`kopiere`, `stemple` in `welt.gd`). Bis zu 8 werden gespeichert
- **Insel teilen** (Stern-Buch, Optionen): die ganze Insel steckt im Link hinter `#i=`, kein Server, keine Datenbank. Normale Insel etwa 3.500 Zeichen, komplett durchgespielt etwa 6.300 (`teilen.gd`, lernender Bereichskodierer). Besuch speichert nie über den eigenen Stand. Fassung 2 seit dem dritten Ausbau (mit Fahrzeugen und Rennen), Links der Fassung 1 werden weiter gelesen. **Achtung: Wird `insel.bin` neu geformt, passen alte Links nicht mehr** (Kennung im Link, Meldung im Spiel). Kurze Links gingen nur mit Datenbank, dafür bräuchte es Ercans Freigabe
- **Eigene Fahrzeuge** (Form Fahrzeug, `fahrzeug.gd` `flitzer`, `_raeder_dran` in `spiel.gd`): Gebautes markieren, es wird aus der Welt genommen und bekommt Räder, Augen und Lenker. Der Hauptstoff bestimmt das Fahrgefühl (Tabelle `EIGEN`, elf Arten). Höchstens drei, Aufsaugen zerlegt und gibt Material zurück. Bleibt in der Ich-Perspektive, das hat Ercan so gewünscht
- **Rennen** (`rennen.gd`): Renntore sind Möbel, Tor 1 startet die Uhr, das letzte ist das Ziel. Die Bestfahrt fährt als Geist mit und steckt auch im Link, Besucher fahren also gegen den Besitzer. Kiris Strecke mit sieben Toren kommt automatisch im Auftrag 22
- **Wetter** (`wetter.gd`): Regenschauer, Pflanzen wachsen viermal so schnell, Räder rutschen leicht, unterm Dach bleibt es trocken, danach Regenbogen. Ein einziges Netz, keine Rechenzeit
- Heimat: fünf Inseln, Tag und Nacht, Schafe, Vögel, Fische, acht Bewohner. Fahrzeuge: Betonmischer und Oles Kahn. 21 Aufträge bis zum Fest, 14 Erfolge
- Handy: Vibration, große Knöpfe, Linkshänder (alles in den Optionen)
- **Schlanke Engine**: eigene Godot-Vorlage ohne ungenutzte Teile, 5,2 statt 9,6 MB Download und etwa 10 % schneller beim Formen. Gebaut über GitHub Actions im Zweig `engine`, Ergebnis in `engine-fertig-tempo`. `web/bauen.sh` holt sie und bricht ab, wenn das Spiel eine fehlende Klasse benutzt (`web/engine/pruefe.py`). Dann im Zweig `engine` `profil.py` neu laufen lassen und pushen, dauert grob eine Stunde. Veraltete Funktionen fehlen darin (zum Beispiel `Image.create`, stattdessen `create_empty`)
- Tempo: Zeichenaufrufe am Handy halbiert (Start 261 auf 131, Pilzinsel 401 auf 222): Anzeige zeichnet Kreise und Kästen aus einer Textur und sortiert Texte, Boden in Säulen. Rechenzeit je Bild etwa 0,22 ms nativ. Ab dem zweiten Start lädt alles vom Gerät, auch offline (`web/fest/sw.js`)
- Download: Engine 5,3 MB und Spieldaten 2,3 MB. `insel.bin` ist von `tools/packen.py` gepackt (Netze in Zellen gerundet, zstd 22)
- Ruckler: Sprühen, Saugen und Bauen zusammen höchstens etwa 4,5 ms je Bild (nativ gemessen), nur noch der sichtbar veränderte Bereich wird neu vernetzt. Messen mit `tests/lauf.sh ruckler schnell`. Einmaliger Hänger beim Kopieren großer Vorlagen (40 bis 90 ms nativ) ist noch offen
- Falle: Gepackte Felder in einer Liste (`[S, M]`) teilen sich den Speicher mit dem Original, also `duplicate()`
- Technik: Abstandsfeld 256x64x256 mit weichem Netz direkt in GDScript. Keine Physik-Engine. Wände brauchen mindestens 0,37 m halbe Dicke, sonst entstehen Löcher. `tools/backen.gd` rechnet nur die Fernmodelle neu
- Achtung in GDScript: `if a: x; if b: y` in einer Zeile, danach `else:` hängt am inneren `if`
- Tests: siehe `README.md`. Ganze Geschichte in drei Bedienarten, Spielstand samt Besuch und kaputtem Link, Bewohner, Vorlagen, Knöpfe auf sechs Bildschirmgrößen, Chrome mit Handy-Simulation
- Nicht geprüft: echtes Handy, iPhone, Musik mit dem Ohr, ob es Menschen Spaß macht. Service Worker läuft im Browserfenster der Claude-App nicht (liegt an dem Fenster)
- Ältere Ideen: Mitfahrer im eigenen Fahrzeug, Anhänger, Besucher können Grüße hinterlassen (bräuchte Datenbank)

## Einordnung (Recherche 26.12.2026)
Nächste Verwandte: Astroneer (Boden saugen und auftragen, Fahrzeuge), VoxelMancy, Aglade, Claybook. Eigen ist: der Stoff bestimmt, wie Haus und Fahrzeug sich verhalten, und die ganze Insel samt Rennstrecke steckt in einem Link.

## Veröffentlichen
Tests laufen lassen, `web/bauen.sh`, dann Commit und Push nach `main`. GitHub Pages liest `docs/`. Nach jeder größeren Runde diese Datei aktualisieren.

## Arbeitsbereich einrichten
Godot 4.8 als `Godot_v4.8-stable_linux.x86_64.zip` von der offiziellen Veröffentlichung laden (github.com/godotengine/godot, Prüfsumme in SHA512-SUMS.txt), als `godot` in den Pfad legen. Exportvorlagen braucht es nicht, `web/bauen.sh` nimmt die eigene schlanke Engine aus dem Zweig `engine-fertig-tempo`. Bilder: `FEST="--fixed-fps 60" tests/lauf.sh fern --bilder 1280x720`, liegen danach in /tmp/f_*.png
