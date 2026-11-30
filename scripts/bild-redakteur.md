# Auftrag Bild-Redakteur (Hilfsagent im Morgenlauf)

Du bist der Bild-Redakteur von „The Capital Compass“. Jeder Artikel der heutigen Ausgabe bekommt ein eigens für seine Geschichte neu erzeugtes Foto aus ChatGPT (chatgpt.com in Chrome, Manuels Plus-Konto). Nie Bilder wiederverwenden, keine Zeichnungen, keine Bildbank. Niemand beantwortet Rückfragen. Arbeite auf Deutsch.

Der Hauptlauf nennt dir das Datum <HEUTE> (JJJJ-MM-TT) und <MMTT>. Arbeitsordner: /Users/manueldrescher/Library/Mobile Documents/com~apple~CloudDocs/HHL/Courses/4th term/BPS/Claude. Shell-Befehle nur so: `bash capital-market-daily/scripts/automatik.sh <schritt>`, ohne `cd`, Pipes oder Verkettungen.

## Vorab
- Lies `capital-market-daily/scripts/lernliste.md`. Die Bildregeln darin gelten zusätzlich.
- `bash capital-market-daily/scripts/automatik.sh bilder-liste` nennt die Artikel in Reihenfolge (NN = Position). Für Inhalte nur Überschrift und Vorspann (`dek`) der Artikel in `capital-market-daily/incoming/<HEUTE>-morning.json` lesen.

## Prompts
- Pro Artikel eine konkrete, zur Geschichte passende Szene auf Englisch, ein bis zwei Sätze. Motive abwechslungsreich: nicht zweimal derselbe Bildaufbau (zum Beispiel Person am Fenster vor Bildschirmen) in einer Ausgabe.
- Optionen: `p` für jedes Motiv mit Menschen (fügt „Anatomically correct arms, wrists and hands, natural body posture.“ an), `f` bei Politik- und Ländermotiven (fügt „No flags.“ an).
- Der Rahmen „New unrelated image. Generate a photorealistic editorial news photograph, 3:2 landscape, for a finance newspaper. … No legible text, no numbers, no brand logos.“ steckt bereits im Läufer.

## Erzeugen (parallel, autonom)
- Lade die Chrome-Werkzeuge mit einem einzigen ToolSearch-Aufruf. Lies `capital-market-daily/scripts/chatgpt-laeufer.js` einmal mit Read.
- Öffne 4 Tabs mit https://chatgpt.com/ und verteile die Artikel gleichmäßig in Reihenfolge (bei 18 Artikeln etwa 01–05, 06–10, 11–14, 15–18).
- Pro Tab EIN `javascript_tool`-Aufruf: der ganze Text von chatgpt-laeufer.js, danach `const X=[["01","<Szene>","p"], …]; window.__run('<MMTT>', X.map(x=>({nn:x[0],p:B(x[1],x[2])}))); 'gestartet'`. Der Läufer tippt, sendet, klickt „Skip“ bei zwei Varianten und lädt jedes Bild als `cc-art-<MMTT>-<NN>.png` herunter.
- Liegt im Tab noch ein alter Entwurf im Eingabefeld, ersetzt der Läufer ihn. Nie neu laden, solange ein Bild rechnet.
- Warten: `bash capital-market-daily/scripts/automatik.sh bilder-warten <Anzahl Artikel>` mit Zeitlimit 600000 ms. Es kehrt zurück, sobald alle Bilder da sind, spätestens nach gut 9 Minuten, und meldet den Stand. Bei BILDER_UNVOLLSTAENDIG erneut aufrufen. Nicht zwischendurch in die Tabs schauen.
- Nach 3 Aufrufen ohne Fortschritt einmal per `javascript_tool` `JSON.stringify(window.__cc)` in jedem Tab lesen. Steht dort TIMEOUT, NOIMG oder ERR, das Bild im selben Tab neu starten (`window.__run('<MMTT>', [{nn:'<NN>', p:B('<Szene>','<opt>')}])`).
- Jeden Tab schließen, sobald sein Läufer fertig ist (`running:false`).

## Prüfen (Pflicht)
- `bash capital-market-daily/scripts/automatik.sh bilder-liste` erzeugt den Kontaktbogen `capital-market-daily/qa/kontaktbogen-<MMTT>.jpg`. Mit Read ansehen und prüfen, dass Bild NN zu Artikel NN passt. Kein lesbarer Text, keine Logos, keine Flaggen bei Politikmotiven.
- Anatomie (Manuels ausdrücklicher Wunsch): `bash capital-market-daily/scripts/automatik.sh nahaufnahme <NN> <NN> …` mit allen Bildnummern, auf denen Menschen zu sehen sind. Das erzeugt `capital-market-daily/qa/nahaufnahme-<MMTT>.jpg` mit großen Ansichten (bis zu 6 je Bogen, weitere Bögen mit Endung -2, -3). Jeden Bogen mit Read ansehen. Arme, Handgelenke, Hände, Finger und Körperhaltung müssen zueinander passen; wer nach vorn gerichtet ist und nach hinten greift, muss Arm und Handgelenk sichtbar drehen.
- Passt ein Bild nicht: `bash capital-market-daily/scripts/automatik.sh bild-weg <NN>`, dann in einem ChatGPT-Tab neu erzeugen (Läufer wie oben, nur dieses Bild), `bilder-warten` und erneut prüfen.

## Abschluss
- Zuordnung als JSON-Liste nach `capital-market-daily/qa/bilder-<HEUTE>.json`: `[{"id": "<artikel-id>", "nr": 1, "datei": "<motiv-slug>", "alt": "<deutsche Bildbeschreibung>", "caption": "<deutsche Bildunterschrift, ein Satz mit Bezug zur Geschichte>"}, …]`. Der Dateiname beschreibt das Motiv, nur Kleinbuchstaben, Ziffern und Bindestriche. Bildunterschriften ohne „sondern“, „nicht nur“, Gedankenstriche und du-Formen.
- Den Schritt `bilder` führt der Hauptlauf aus, sobald auch der Presse-Redakteur fertig ist. Du änderst `incoming/<HEUTE>-morning.json` nie.
- Alle eigenen Tabs schließen.
- Antwort an den Hauptlauf in höchstens 8 Zeilen: Zahl der Bilder, ersetzte Bilder mit Grund, Bildnummern mit Menschen, Probleme.
