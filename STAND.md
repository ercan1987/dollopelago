# Stand von Dollopelago

Zuletzt: 26.12.2026. Spielbar unter **https://ercan1987.github.io/dollopelago/**. In jedem neuen Chat zuerst diese Datei lesen.

## Was Ercan will (zuerst lesen)
- **Bauen und Crafting nach der Minecraft-Idee in der Ich-Perspektive**, eigenständig, **rund statt viereckig**, darf weder aussehen noch sich anfühlen wie Minecraft
- Nicht in ein anderes Spiel abdriften (Bruchbude und Hochhaus waren ihm „ein komplett anderes Game“)
- Klare Führung und Ziel, lebendig (Bewohner, Fahrzeuge, Schlüssel), am Handy flüssig, darf sich nicht wie Arbeit anfühlen
- Seit 26.12.2026 **komplett getrennt von Rohbau**: eigenes Repo, eigener Chat, eigener englischer Name

## Name
- **Dollopelago** = dollop (Klecks) + archipelago (Inselgruppe). Ercan wollte einen Namen, den es im Netz noch nie gab
- Geprüft am 26.12.2026, exakte Schreibweise: Google („did not match any documents“), DuckDuckGo, Bing, Steam, itch.io, Google Play, GitHub, npm ohne Treffer, dollopelago.com nicht registriert. Nicht geprüft: Markenregister, Apple App Store. Die Domain ist nicht gekauft

## Umzug von Rohbau (26.12.2026)
- Vorher Ordner `insel/` im Repo `ercan1987/rohbau`, Verlauf ist mitgekommen. Unter der alten Adresse liegt nur eine Weiterleitung, die geteilte Inseln (`#i=`) mitnimmt
- Spielstände liegen im Browser je Spielname. `umzug()` in `spiel.gd` übernimmt einmalig den Stand von „Rohbau Insel“ (gleiche Domain ercan1987.github.io). **Zieht das Spiel auf eine eigene Domain, gehen Spielstände nicht mit**
- `config/name` in `project.godot` nicht mehr ändern, sonst sind Spielstände weg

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
- Welt: fünf Inseln, Tag und Nacht, Schafe, Vögel, Fische, acht Bewohner. Fahrzeuge: Betonmischer und Oles Kahn. 21 Aufträge bis zum Fest, 14 Erfolge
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
- Nächste Ideen: Mitfahrer im eigenen Fahrzeug, Anhänger, Unterwasserwelt, Besucher können Grüße hinterlassen (bräuchte Datenbank)
- Zuletzt vorgeschlagen, von Ercan noch nicht beantwortet: **Stoffe mischen** (Gummi und Honig ergeben etwas, das hüpft und klebt, für Häuser und Fahrzeuge)

## Einordnung (Recherche 26.12.2026)
Nächste Verwandte: Astroneer (Boden saugen und auftragen, Fahrzeuge), VoxelMancy, Aglade, Claybook. Eigen ist: der Stoff bestimmt, wie Haus und Fahrzeug sich verhalten, und die ganze Insel samt Rennstrecke steckt in einem Link.

## Veröffentlichen
Tests laufen lassen, `web/bauen.sh`, dann Commit und Push nach `main`. GitHub Pages liest `docs/`. Nach jeder größeren Runde diese Datei aktualisieren.
