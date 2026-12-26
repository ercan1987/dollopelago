# Stand von Dollopelago

Zuletzt: 26.12.2026 (vierter Ausbau: endloses Archipel). Spielbar unter **https://ercan1987.github.io/dollopelago/**. In jedem neuen Chat zuerst diese Datei lesen.

## Was Ercan will (zuerst lesen)
- **Bauen und Crafting nach der Minecraft-Idee in der Ich-Perspektive**, eigenständig, **rund statt viereckig**, darf weder aussehen noch sich anfühlen wie Minecraft
- Nicht in ein anderes Spiel abdriften (Bruchbude und Hochhaus waren ihm „ein komplett anderes Game“)
- Klare Führung und Ziel, lebendig (Bewohner, Fahrzeuge, Schlüssel), am Handy flüssig, darf sich nicht wie Arbeit anfühlen
- Ziel seit 26.12.2026, wörtlich: „komplett neue Qualitätsebene“, „Wir wollen das neue Minecraft sein“
- Seit 26.12.2026 **komplett getrennt von Rohbau**: eigenes Repo, eigener Chat, eigener englischer Name

## Offen: Fehlendes Spielziel, Vorschlag „Rund gegen Eckig“ (26.12.2026, NOCH NICHT FREIGEGEBEN)
**Ercans Rückmeldung nach dem vierten Ausbau:** viel Potenzial, aber das Spielziel ist ihm immer noch nicht klar. Aufsaugen, unförmige Masse ausscheiden, wie ein Silver Surfer herumfliegen, „immer dasselbe“. Kein Überlebensdrang, kein Aufbaugefühl, keine belohnenden Errungenschaften.

**Ursache im Code:** Es gibt kein Leben und keine Gefahr. Der Tank hat keine Grenze. Schätze und Geschenke geben nur noch mehr Stoff. Die 18 Erfolge zeigen nur eine Meldung und schalten nichts frei. Federn, Schweben und Tempo gibt es fast sofort. Nach dem Fest steht oben nur noch „Entdecke 10 ferne Inseln“.

**Vorschlag:** Würfel, die „Kanten“, machen die runde Welt eckig. Bilder in `konzept/` (nachgestellt mit `konzept/bilder.gd`, noch nicht spielbar).
- **Ziel in einem Satz:** Halte deine Insel rund, lass den Urklecks wachsen, stürze die acht Würfeltürme und am Ende den Großen Würfel
- **Überleben:** Nachts kommen Kanten übers Meer, fressen Bauten und Boden eckig und wollen zum Urklecks in der Inselmitte. Treffen sie den Spieler, bekommt er Ecken. Nach drei Treffern wacht er am Urklecks auf und verliert einen Teil des Tanks. Kein Hungerbalken (darf sich nicht wie Arbeit anfühlen)
- **Stoffe bekommen einen Zweck:** Gummi schleudert Kanten zurück, Honig hält sie fest, Seife lässt sie ins Meer rutschen, Keramik hält Bisse aus, Leuchtstoff hält sie fern. Mischungen können beides (`Welt.kann`)
- **Aufbau:** Der Urklecks wird gefüttert und wächst in Stufen. Jede Stufe ist sichtbar: Dorf, Bewohner mit Berufen, größerer Tank, neue Form
- **Belohnung:** Tank anfangs klein. Schweben, Tempo, hohe Sprünge und Fahrzeuge muss man sich verdienen, je Würfelturm eine Fähigkeit. Acht Landschaften, acht Türme
- **Bleibt:** Ich-Perspektive, alles rund, Mischen, Bewohner, Inseln, Teilen. Dazu ein Friedlich-Modus. Alte Spielstände behalten, was sie haben

**Reihenfolge:** Runde 1 Nacht, Kanten, Urklecks mit drei Stufen, Tankgrenze, nur Heimatinsel. Danach soll Ercan spielen und urteilen. Runde 2 Türme und Fähigkeiten. Runde 3 Berufe, Großer Würfel, Endlosmodus.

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
