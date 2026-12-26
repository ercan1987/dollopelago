# Dollopelago

*Eine Welt ohne Ecken. Form sie dir.*

**Spielen: https://ercan1987.github.io/dollopelago/**

Aufbau- und Craftingspiel aus der Ich-Perspektive, ganz ohne Würfel. Du saugst die Landschaft auf, mischst daraus im Betonmischer neue Materialien und formst Stränge, Kuppeln, Wände, Brücken, Türme, Röhren und Möbel. Zu Hause warten fünf Inseln, acht Bewohner, ein fahrender Betonmischer und ein Kahn. Dahinter beginnt ein endloses Archipel mit acht Landschaften, Schätzen und neuen Bewohnern. 231 Stoffe lassen sich mischen, und jeder kann alles, was in ihm steckt.

Das Ziel: Nachts kommen die Kanten übers Meer und wollen alles eckig machen. Bau Mauern, mach sie rund und fütter den Urklecks mit Murmeln, damit er wächst.


**Computer:** WASD laufen, Leertaste springen, linke Maustaste bauen und sprühen (drücken, ziehen, loslassen), rechte saugen, 1 bis 0 Aufsatz der Pistole, Q nächste Funktion, C Feinbau, R drehen, Mausrad Material (beim Drücken Höhe, mit Umschalt Größe), X Möbelstück oder Kopie wechseln, E mischen, F ein- und aussteigen, Z zurück, Tab Buch, M Ton. **Handy:** linker Daumen läuft, rechts wischen schaut um. Antippen stellt das gewählte Teil dorthin: mit einem Finger schieben, mit zwei Fingern größer ziehen und drehen, Haken baut. Finger liegen lassen saugt. Unten der Gürtel mit Werkzeugen, daneben die Kiste mit allen Funktionen und Stoffen.

**Werkstatt** (auf dem Titel): alle Werkzeuge mit Stoff ohne Ende ausprobieren, ohne den Spielstand anzufassen.

- `scripts/welt.gd`: formbarer Boden (Abstandsfeld 256x64x256, weiches Netz), Formen, Materialien
- `scripts/spiel.gd`: Ablauf, Saugen, Rezepte (`REZEPT`), Speichern, Eingabe
- `scripts/former.gd`: Werkzeugwaffe mit zehn Aufsätzen, Vorschau und Feinbau. `scripts/nacht.gd`: Urklecks, Murmeln, Nacht. `scripts/kante.gd`: die Würfel
- `scripts/auftraege.gd`: Geschichte, Bewohner, Erfolge. `scripts/fahrzeug.gd`: Mischer und Kahn. `scripts/moebel.gd`: Möbel
- `scripts/spieler.gd`: Laufen, Schwimmen, Gummi, Seife. `scripts/kiesel.gd`: Bewohner. `scripts/deko.gd`: Pflanzen, Zutaten, Mischer, Boote. `scripts/hud.gd`: Anzeige
- `scripts/archipel.gd`: Generator der endlosen Inseln. `scripts/wildnis.gd`: Fernsicht, Bewohner, Schätze. `scripts/gras.gd`: Gras und Blumen
- `scripts/rennen.gd`, `scripts/wetter.gd`: Rennen mit Geist, Regenschauer
- `scripts/teilen.gd`: packt die Insel in einen Link und wieder aus
- `tools/backen.gd` und danach `python3 tools/packen.py`: Netze und Fernmodelle neu rechnen, ohne die Insel zu ändern. `tools/welt_machen.gd`: formt die Inseln neu, samt vorberechneten Netzen. `tools/klang.py`: Klänge und Musik
- Tests: `tests/lauf.sh weg schnell [--touch 390x844]` spielt alle Aufträge durch, `tests/lauf.sh sichern schnell --sichern`, `tests/lauf.sh tempo schnell`, Knöpfe auf allen Bildschirmgrößen: `tests/lauf.sh knoepfe --touch 390x700 844x390`, Bilder: `tests/lauf.sh look titel sicht 1280x720`
- Endlose Welt: `tests/lauf.sh fern schnell` (hinausfahren, Schatz, kneten, Haus, reisen, speichern), `kosten schnell` (Rechenzeit), Bilder der Nachbarinseln: `FEST="--fixed-fps 60" tests/lauf.sh reise 1280x720 [--nur=1,0] [nacht]`
- Handy: `tests/lauf.sh finger schnell 844x390 --touch` (alles nur mit Fingern), Code in `scripts/hand.gd` (Eingabe) und `scripts/pult.gd` (Anzeige)
- Werkzeuge: `tests/lauf.sh fein schnell` (Auswahl, Feinbau, Versetzen, Werkstatt), `formen schnell` (jede Funktion, Kosten)
- Bauen und Nacht: `tests/lauf.sh nacht schnell` (Kanten, Stoffe, Treffer, Niederlage), `haus schnell` (Kuppeln mit Tür an vielen Stellen), Bilder jeder Form `FEST="--fixed-fps 60" tests/lauf.sh formen 1280x720 [--nur=wand/ring]`, gestellte Nachtszene `szene 1280x720`
- Weitere Tests: `tests/lauf.sh flitzer schnell` (alle Fahrzeuge, Rennen, Regen), `ruckler schnell` (längste Bilder), `tests/lauf.sh leben schnell` (Bewohner), `teilen schnell` (Link und Vorlagen), `teile --touch 390x700` (Zeichenaufrufe je Gruppe)
- Webversion: `web/bauen.sh`, danach nach `main` pushen

Schriften: Titan One und Figtree (SIL Open Font License).
