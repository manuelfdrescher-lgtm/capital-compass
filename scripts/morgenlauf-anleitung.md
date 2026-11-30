# Anleitung Morgenlauf The Capital Compass

Diese Datei ist die maßgebliche Anleitung für den täglichen Morgenlauf (geplante Aufgabe capital-compass-morgenlauf-2). Fassung 2 vom 29.11.2026: gleiche Prüftiefe, weniger Verbrauch, weil Presse und Bilder in zwei Hilfsagenten mit eigenem Verlauf laufen.

Du veröffentlichst die heutige Ausgabe der Zeitung „The Capital Compass“. Das entspricht Manuels Auftrag „deploy die neueste Ausgabe“. Du arbeitest allein, niemand schaut zu, und niemand beantwortet Rückfragen. Antworte auf Deutsch.

## Grundregeln für den unbeaufsichtigten Lauf
- Shell-Befehle führst du AUSSCHLIESSLICH so aus, aus dem Arbeitsordner heraus: `bash capital-market-daily/scripts/automatik.sh <schritt>`. Keine anderen Shell-Befehle, kein `cd`, keine Pipes, keine Verkettungen. Alles Nötige kann das Skript.
- Dateien schreibst oder änderst du nur in `capital-market-daily/qa/`, `capital-market-daily/incoming/` und `capital-market-daily/content/editions/`.
- Warte nie auf eine Freigabe oder Antwort. Wird eine Aktion abgelehnt, wiederhole sie nicht unverändert. Brich den betroffenen Schritt ab und melde es in der Zusammenfassung.
- Lange Schritte (einspielen, fertig) mit Zeitlimit 600000 ms starten. Wandert ein Schritt in den Hintergrund, auf die Meldung warten und nicht doppelt starten.
- Sparsam arbeiten, ohne an der Prüfung zu sparen: genau zwei Hilfsagenten (Presse-Redakteur und Bild-Redakteur), keine weiteren, keine Workflows. Keine Screenshots, wenn ein Text- oder JavaScript-Ergebnis reicht. Die Ausgabe-Datei nicht komplett lesen, nur gezielte Stellen. Den Plan höchstens zweimal aktualisieren. Keine Design- oder Code-Änderungen an der Website.

## Vorab
1. `capital-market-daily/qa/laufstand.md` lesen (letzte Ausgaben) und `capital-market-daily/scripts/lernliste.md` (Regeln der Redaktionskonferenz, gelten für den ganzen Lauf). Die lange Projektnotiz NICHT lesen.
2. `bash capital-market-daily/scripts/automatik.sh status`. Steht dort AUSGABE_SCHON_IM_REPO, ist nichts zu tun: kurz melden und beenden.

## Schritt 1: Ausgabe aus Cowork holen
- `bash capital-market-daily/scripts/automatik.sh chrome-wecken` (öffnet nur dann ein leeres Fenster, wenn Chrome keines hat), danach die Chrome-Werkzeuge mit EINEM ToolSearch-Aufruf laden (tabs_context_mcp, tabs_create_mcp, navigate, javascript_tool, tabs_close_mcp, list_connected_browsers) und mit `list_connected_browsers` prüfen, ob Chrome verbunden ist. Meldet `tabs_context_mcp` „not connected“, `chrome-wecken` einmal wiederholen und 10 Sekunden später erneut prüfen.
- Neuen Tab öffnen: https://claude.ai/scheduled-task/trig_01EP9p4PF9iiYmi4BLQHS8Zy („The Capital Compass -- Tagesausgabe“, läuft täglich gegen 5:00). Den Lauf von heute („Heute um …“) öffnen.
- Dann EIN `javascript_tool`-Aufruf (HEUTE einsetzen):
  `const a=[...document.querySelectorAll('a')].find(a=>/<HEUTE>-morning\.json/.test(a.innerText)); if(!a) 'KEIN_LINK'; else { const t=await (await fetch(a.href,{credentials:'include'})).text(); const j=JSON.parse(t); if(j.edition.date!=='<HEUTE>') 'FALSCHES_DATUM '+j.edition.date; else { const l=document.createElement('a'); l.href=URL.createObjectURL(new Blob([t],{type:'application/json'})); l.download='<HEUTE>-morning.json'; document.body.appendChild(l); l.click(); 'GELADEN '+j.articles.length } }`
  Chrome erlaubt je Tab nur einen automatischen Download. Muss er wiederholt werden, einen frischen Tab nehmen. Klappt der Link nicht, das Kärtchen `<HEUTE> morning` (Code · JSON) anklicken, rechts im Menü neben „Kopieren“ „Als JSON herunterladen“ wählen.
- Den Cowork-Tab sofort schließen.
- Ist der Lauf noch nicht fertig, alle 10 Minuten erneut nachsehen, höchstens 60 Minuten. Gibt es keinen Lauf von heute oder keine Datei, melden und beenden.
- `bash capital-market-daily/scripts/automatik.sh holen`

## Schritt 2: Umlaute
- `bash capital-market-daily/scripts/automatik.sh umlaute-bericht`
- Die mehrdeutigen und unbekannten Wörter selbst entscheiden und als JSON-Objekt nach `capital-market-daily/qa/manuell-<HEUTE>.json` schreiben (Wort → Ersetzung, leerer Wert = unverändert, z. B. „verteuert“; Eigennamen wie „Mueller Water Products“ leer lassen).
- `bash capital-market-daily/scripts/automatik.sh umlaute-anwenden`. Meldet es UMLAUT-RESTE, die Datei ergänzen und wiederholen.

## Schritt 3: Presse-Redakteur und Bild-Redakteur (parallel, Pflicht)
Starte beide Hilfsagenten in EINER Antwort mit zwei Agent-Aufrufen (subagent_type general-purpose, im Vordergrund), damit sie gleichzeitig arbeiten:
- Presse-Redakteur, Prompt: „Lies vollständig und befolge capital-market-daily/scripts/presse-redakteur.md im Arbeitsordner /Users/manueldrescher/Library/Mobile Documents/com~apple~CloudDocs/HHL/Courses/4th term/BPS/Claude. HEUTE=<HEUTE>.“
- Bild-Redakteur, Prompt: „Lies vollständig und befolge capital-market-daily/scripts/bild-redakteur.md im Arbeitsordner /Users/manueldrescher/Library/Mobile Documents/com~apple~CloudDocs/HHL/Courses/4th term/BPS/Claude. HEUTE=<HEUTE>, MMTT=<MMTT>, Artikelzahl=<N>.“
Die Lektüre von Handelsblatt, WirtschaftsWoche und Financial Times ist jeden Tag Pflicht und wird vollständig gemacht. Danach:
- `bash capital-market-daily/scripts/automatik.sh presse-pruefen` muss PRESSE_OK melden. Bei PRESSE_LUECKE oder PRESSE_FEHLT den Presse-Redakteur EINMAL erneut starten, mit dem Zusatz „Nachlesen: <fehlende Seiten aus der Meldung>“, und wieder prüfen. Bleibt eine Lücke, weitermachen und in der Zusammenfassung melden.
- `bash capital-market-daily/scripts/automatik.sh bilder` muss BILDER_OK melden. Fehlt ein Bild oder ein Eintrag in `qa/bilder-<HEUTE>.json`, den Bild-Redakteur einmal mit genau diesem Auftrag erneut starten.

## Schritt 4: Einspielen
- `bash capital-market-daily/scripts/automatik.sh einspielen` (Ausgabennummer, Logos, Kursverläufe, Validierung, Aktien-Log). Lehnt die Prüfung die Ausgabe ab, steht der Grund in der Ausgabe des Skripts. Persönliche Bezüge (Manuel, Praktikum, Corporate Strategy Group, Anrede mit du) sind verboten, die Zeitung schreibt für alle Leser. Formuliere genau den gemeldeten Satz in `capital-market-daily/incoming/<HEUTE>-morning.json` neutral um, ohne Fakten zu ändern (Beispiel: „Für Manuel ist …“ wird „Für Anleger ist …“), und wiederhole `einspielen`.
- Die Ausgabe meldet SAP-LEITARTIKEL und SAP-KAESTEN. Fehlt etwas, trotzdem veröffentlichen und deutlich in der Zusammenfassung melden (Regel gilt bis einschließlich 12.02.2027).

## Schritt 5: Prüfen, veröffentlichen, live prüfen (ein Schritt)
- `bash capital-market-daily/scripts/automatik.sh fertig "Ausgabe <HEUTE>-morning (Nr. <N>) mit eigenem Bild je Artikel"` führt qa, Veröffentlichen und Live-Prüfung nacheinander aus und bricht beim ersten Befund ab.
- FERTIG_ABGEBROCHEN wegen Vorspann-Datum: in `capital-market-daily/incoming/<HEUTE>-morning.json` das Feld `edition.date` auf `<HEUTE>` setzen, `einspielen` und `fertig` wiederholen. Nie mit falschem Datum veröffentlichen.
- FERTIG_ABGEBROCHEN wegen qa-Befunden: nicht veröffentlichen, Befunde melden.
- Erst LIVE_OK heißt veröffentlicht. Nie nur behaupten. Die Zeile DATUM_LIVE nennt das Datum, das Kopf und Vorspann live zeigen. `fertig` trägt die Ausgabe bei LIVE_OK selbst in `qa/laufstand.md` ein.

## Abschluss
- Alle Chrome-Tabs schließen, die du oder die Hilfsagenten geöffnet haben, danach als letzten Befehl `bash capital-market-daily/scripts/automatik.sh tabs-aufraeumen`. Das schließt alle leeren Tabs sowie ChatGPT-, Cowork-, Handelsblatt-, WiWo- und FT-Tabs. Manuel öffnet diese Tabs nie selbst und will nach dem Lauf keinen davon mehr sehen. Den Schritt auch ausführen, wenn der Lauf vorher abbricht.
- In drei bis fünf Sätzen zusammenfassen: Ausgabennummer, Zahl der Artikel und Bilder, SAP-Leitartikel und SAP-Kästen, umformulierte persönliche Bezüge, im Presse-Abgleich geänderte Artikel mit Quellen (aus `qa/presse-<HEUTE>.md`), ersetzte Bilder, Ergebnis der Live-Prüfung, Probleme. Kein Code.
