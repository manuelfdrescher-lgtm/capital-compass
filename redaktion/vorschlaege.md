# Vorschläge der Redaktionskonferenz

Hier sammelt die wöchentliche Redaktionskonferenz Änderungen an Skripten und am Seitenaufbau. Kein Vorschlag wird umgesetzt, bevor Manuel ihn freigegeben hat.

## KW48-2026: Presse-Status in Laufstand und Abschluss sichtbar machen

Begründung: Für den 23. bis 29.11. gibt es keine einzige Datei `qa/presse-<DATUM>.md`, trotzdem steht in `qa/laufstand.md` an allen sieben Tagen nur LIVE_OK. Ob Handelsblatt, WirtschaftsWoche und FT gelesen wurden, ist damit für keinen Tag belegt. Der Schritt `fertig` soll vor dem Eintrag in `qa/laufstand.md` das Ergebnis von `presse-pruefen` ermitteln und als Feld anhängen, etwa „Presse 6/6, Volltexte 3“ oder „PRESSE_FEHLT“. Fehlt der Bericht ganz oder meldet er weniger als sechs gelesene Seiten, erscheint zusätzlich eine deutliche Zeile PRESSE_BEFUND in der Ausgabe von `fertig`. Manuel entscheidet, ob ein fehlender Bericht die Veröffentlichung anhalten soll oder nur gemeldet wird.

Betroffene Datei: `scripts/automatik.sh` (Schritt `fertig`, Eintrag in `qa/laufstand.md`)

Status: wartet auf Manuels OK

## KW48-2026: Sperrwörter, Prüfsprache und Stilhinweise maschinell prüfen

Begründung: Maschinell geprüft werden heute nur persönliche Bezüge und du-Formen (`PERSOENLICH` in `editorialChecks`). Am 27. und 28.11. gingen interne Prüfvermerke wie „Tier-2-Quelle“, „Tier-2-Bestätigung fehlt“, „zweite Quelle fehlt“, „nicht doppelt geprüft“ und „Schwelle von 3 Prozent Tagesbewegung“ live, in Leitartikel, Kachelnotizen und Black-Friday-Artikel. Vorschlag: ein zweiter blockierender Ausdruck über articles samt `image.caption` und `alt`, Kachelnotizen, glossar und lernecke für die festen Sperrwörter („sondern“, „nicht nur“, Gedankenstriche) und die Prüfsprache. Dazu eine nicht blockierende Hinweisliste in `scripts/validate.mjs`: Überschrift über 90 Zeichen, mehr als ein „Interpretation:“ je Artikel, Bildunterschrift mit „Symbolbild:“ oder mehr als einem Satz, gemischte Schreibweisen (Dax und DAX, Opec+ und OPEC+, „Mrd.“ im Fließtext). Belege KW48: 59 von 129 Überschriften über 100 Zeichen, 101-mal „Interpretation:“ vom 25. bis 29.11., 33 Unterschriften mit „Symbolbild:“ am 28. und 29.11.

Betroffene Dateien: `src/lib/edition-schema.mjs` (`editorialChecks`), `scripts/validate.mjs`

Status: wartet auf Manuels OK

## KW48-2026: Marktkacheln mit der Vortagsausgabe abgleichen

Begründung: Am 28.11. zeigte die Bund-Kachel „3,26 %“ mit „gestiegen“, obwohl sie am Vortag ebenfalls 3,26 % zeigte, und der Bund-Future stand nach „123,01, -0,11 %“ am Vortag nun bei „-0,11 % auf 123,06“. Vorschlag: Der Schritt `qa` vergleicht jede Kachel mit derselben Kachel der Vortagsausgabe in `content/editions/` und meldet einen Befund bei gleichem Wert mit Richtung up oder down und bei einem delta, dessen Vorzeichen der Wertänderung widerspricht. Die Meldung ist ein Hinweis und blockiert nicht.

Betroffene Datei: `scripts/automatik.sh` (Schritt `qa`)

Status: wartet auf Manuels OK

## KW48-2026: Bilddateien je Datum eindeutig machen und Motivwiederholungen melden

Begründung: Der Schritt `bilder` schreibt nach `public/images/<datei>.jpg` ohne Datum, und die Prüfung auf eindeutige Bilder schaut nur in die laufende Ausgabe. Am 25. und 26.11. hieß die Datei beide Male „bundestag-plenarsaal-haushaltsdebatte“, das Bild vom 26.11. hat das vom 25.11. überschrieben, und die Ausgabe vom 25.11. zeigt seitdem ein fremdes Foto. Das verletzt die feste Regel „eigenes KI-Foto je Artikel“. Vorschlag: Der Schritt bricht mit BILD_DATEI_BELEGT ab, wenn `public/images/<datei>.jpg` schon aus einer früheren Ausgabe stammt, oder setzt das Datum selbst vor den Namen. Zusätzlich gleicht er die Wörter der Dateinamen mit den `qa/bilder-<DATUM>.json` der drei Vortage ab und meldet MOTIV_WIEDERHOLT <nr> bei zwei gleichen Motivwörtern (etwa tanker, meerenge, kapitol, plenarsaal, gipfelsaal, containerhafen, oelplattform, wafer). Für die Reparatur der Ausgabe vom 25.11. liegt das Original noch als `~/Downloads/cc-art-1125-11.png`.

Betroffene Datei: `scripts/automatik.sh` (Schritt `bilder`)

Status: wartet auf Manuels OK

## KW48-2026: Kontaktbogen nach der endgültigen Zuordnung neu bauen

Begründung: Der Bogen vom 23.11. zeigt 15 von 18 Bildern, der vom 27.11. 16 von 17, weil `bilder-liste` den Bogen vor dem letzten Bild baut und `bilder` ihn danach nicht erneuert. Vier Bilder wurden so nie gesichtet. Vorschlag: Am Ende von `bilder` entsteht `qa/kontaktbogen-<MMTT>.jpg` aus den Einträgen der `qa/bilder-<DATUM>.json` neu, jede Kachel mit Nummer und Artikel-id. Weicht die Zahl der Kacheln von der Zahl der Einträge ab, meldet der Schritt KONTAKTBOGEN_UNVOLLSTAENDIG. Darunter folgt eine Reihe mit den Bildern der zwei Vortage, damit Wiederholungen sofort auffallen.

Betroffene Datei: `scripts/automatik.sh` (Schritte `bilder-liste` und `bilder`)

Status: wartet auf Manuels OK

## KW48-2026: Tokenbericht meldet Ausfälle, Verspätungen und belegt die Presse-Lektüre

Begründung: Im Bericht sehen der Ausfall vom 23.11. (20 Züge, 0 Bilder) und der Start um 13:55 am 29.11. wie normale Zeilen aus, die Handsitzung vom 23.11. fehlt ganz. Ab Fassung 2 liegt die Chrome-Arbeit in den Hilfsagenten, deren Werkzeuge der Bericht heute nicht einzeln zeigt. Vorschlag in drei Teilen. Erstens bekommt jeder Lauf das Kennzeichen VERSPAETET bei Start ab 07:00 und AUSGEFALLEN, wenn `qa/laufstand.md` für das Datum keine LIVE_OK-Zeile hat oder der Lauf weniger als 40 Züge zählt. Zweitens erscheinen die Werkzeuge der Hilfsagenten getrennt, mit eigenem Start- und Maximalkontext. Drittens zählt eine Zeile PRESSE_GEOEFFNET x von 6 und VOLLTEXTE y die tatsächlich aufgerufenen Presseadressen und `get_page_text`-Aufrufe auf handelsblatt.com, wiwo.de und ft.com aus den Protokollen, auch innerhalb von `browser_batch`. So lässt sich die tägliche Lektüre aus den echten Protokollen belegen, unabhängig vom selbst geschriebenen Bericht. Das Skript bleibt rein lesend.

Betroffene Datei: `scripts/tokenbericht.py`

Status: wartet auf Manuels OK

## KW48-2026: Schritt status protokolliert Spätstart und Weckursache

Begründung: Der Lauf am 29.11. startete um 13:55, obwohl das Wachfenster aus `scripts/morgens-wach-einrichten.sh` den Mac morgens wach halten soll. Die Ursache steht in keiner Datei. Vorschlag: `status` gibt die Uhrzeit aus und meldet ab 07:00 „VERSPAETET hh:mm“ samt `pmset -g sched`, `pmset -g batt` und den Wake-, DarkWake- und Sleep-Zeilen des Morgens aus `pmset -g log`. Der Lauf übernimmt diese Zeilen in seine Zusammenfassung. Der Schritt bleibt rein lesend und braucht kein sudo.

Betroffene Datei: `scripts/automatik.sh` (Schritt `status`)

Status: wartet auf Manuels OK

## KW49-2026: Kachel-Abgleich um Rechenprüfung und Instrument erweitern

Begründung: Der Vorschlag aus KW48 prüft nur gleiche Werte und das Vorzeichen. In dieser Woche lagen die Fehler in der Rechnung und im Instrument. Der VIX-Schluss vom 30.11. steht am 01.12. mit 21,72 und am 02.12. als Vortag mit 21,96, der Russell 2000 mit 2.756,45 und 2.751,26. Am 03.12. zeigt die Zehnjährige „+0,02 Pp.“ bei 5,05 auf 5,08 Prozent und der VIX „−4,72 %“ statt rechnerisch −5,4 Prozent. Am 04.12. steht EUR/USD unverändert bei 1,0820 mit „−0,3 %“. Gold zeigt an vier Tagen Spot, Dezember-Future, Februar-Future und Kitco-Spot. Vorschlag: Die Prüfung rechnet für jede Kachel mit gleichem label die Veränderung aus dem Wert der Vortagsausgabe und warnt bei mehr als 0,1 Prozentpunkten Abweichung vom delta, bei einem unveränderten Wert mit Richtung und bei einem anderen Instrument in der Notiz als am Vortag. Die Meldung ist ein Hinweis und blockiert nicht.

Betroffene Datei: `scripts/automatik.sh` (Schritt `qa`) oder `src/lib/edition-schema.mjs` (`editorialChecks`)

Status: wartet auf Manuels OK

## KW49-2026: Quellen- und Dopplungsprüfung für den Leitartikel

Begründung: Im Leitartikel vom 05.12. stehen drei Quellen mit tier 3 (sharedeals.de, Börse Global, Trading-Treff), am 01.12. ebenfalls drei, am 04.12. eine. Die Asam-Zahl von 24 Prozent trägt am 05.12. im factcheck das Urteil „unsicher“ und steht trotzdem im Schlussabsatz und in der watchlist. Im Leitartikel vom 03.12. steht die Salesforce-Jahresprognose „46,25 bis 46,40 Milliarden Dollar“ nach dem Presse-Abgleich in zwei aufeinanderfolgenden Absätzen. In den Kachelnotizen stehen Dimsum Daily, Bloomingbit, FX168, Sankyung Today und TradingKey. Vorschlag: Die Prüfung warnt bei einer tier-3-Quelle im Artikel mit ressort „titelseite“, bei einem Namen aus einer pflegbaren Sperrliste in einer Kachelnotiz, bei zwei fast gleichen Sätzen in einem Artikel und bei einem factcheck „unsicher“, dessen Kernzahl im letzten Absatz oder in der watchlist wieder auftaucht.

Betroffene Datei: `src/lib/edition-schema.mjs` (`editorialChecks`)

Status: wartet auf Manuels OK

## KW49-2026: Stil-Zähler je Ausgabe

Begründung: Die Regel vom 29.11. hat „Interpretation:“ beseitigt (30.11. noch 48 Treffer, danach keiner), die Ersatzformel wurde aber zur Schablone. „Das spricht dafür, dass“ steht am 02.12. in 24 von 25 Artikeln, zusammen mit „Für Anleger heißt das“ in 18. Am 06.12. haben 19 von 21 Artikeln mehr als zwei Quellenklammern mit Datum, der Leitartikel hat zehn. Am 30.11. sind 18 von 20 Vorspännen länger als 220 Zeichen. Vorschlag als Ergänzung zum Sperrwort-Vorschlag aus KW48: ein nicht blockierender Zähler je Ausgabe für beide Formeln (Hinweis ab vier Artikeln und bei beiden im selben Artikel), für dek über 220 Zeichen, für Sätze über 45 Wörter und für mehr als zwei Quellenklammern mit Datum je Artikel. „Interpretation:“ und „Bemerkenswert:“ werden blockierend.

Betroffene Dateien: `src/lib/edition-schema.mjs` (`editorialChecks`), `scripts/validate.mjs`

Status: wartet auf Manuels OK

## KW49-2026: Lesender Suchschritt für die Textfelder einer Ausgabe

Begründung: Die Ausgabe-Dateien sind je rund 500 KB groß, weil die Kursreihen mit einem Wert je Zeile darin stehen. Der Stilprüfer konnte deshalb nur rund sieben von 146 Artikeln lesen und die verlangte Suche nach den festen Sperrwörtern nicht ausführen. Der Inhaltsprüfer las außer den Leitartikeln nur Stichproben. Vorschlag: ein rein lesender Schritt, etwa `stil-suche <DATUM>`, der nur headline, dek, body, mechanik, lehre, sapBezug, factcheck, Kachelnotizen und Bildunterschriften ausgibt und die Treffer für die festen Wörter und Formeln zählt. Das erlaubt eine vollständige Prüfung und spart Lesekosten.

Betroffene Datei: `scripts/automatik.sh` (neuer Schritt)

Status: wartet auf Manuels OK

## KW49-2026: Tokenbericht mit Zügen und Kontext je Hilfsagent und Live-Uhrzeit

Begründung: Die Hilfsagenten stellen an jedem Tag mehr Züge als der Hauptlauf (06.12.: 80 Hauptzüge und 187 Hilfszüge), der Bericht zeigt sie aber nur als Summe. Der Lauf vom 06.12. kostet mit 80 Hauptzügen 34,5 Mio Kontext, der vom 01.12. mit 106 Hauptzügen 28,4 Mio. Wo der Unterschied entsteht, ist nicht sichtbar. Vorschlag als Ergänzung zum Tokenbericht-Vorschlag aus KW48: eine Zeile je Hilfsagent (Presse, Bilder, weitere) mit Zügen, Kontext und häufigsten Werkzeugen, dazu die Live-Uhrzeit aus `qa/laufstand.md`. Das Skript bleibt rein lesend.

Betroffene Datei: `scripts/tokenbericht.py`

Status: wartet auf Manuels OK

## KW49-2026: Abmeldung einer Zeitung als eigenes Ergebnis mit Einmal-Ping

Begründung: Am 05.12. und 06.12. stand bei wiwo.de/themen/sap „nicht lesbar: abgemeldet“ im Presse-Bericht, alle SAP-Stücke zeigten „Lorem ipsum“. Die Bitte um Neuanmeldung stand nur in der Datei, der zweite Tag lief mit derselben Lücke. Vorschlag: `presse-pruefen` gibt bei diesem Eintrag ein eigenes Ergebnis aus, etwa PRESSE_ABGEMELDET mit dem Namen der Zeitung, und nutzt den vorhandenen Einmal-Ping des Deploy-Laufs für eine Nachricht an Manuel. Die Anmeldung selbst bleibt Handarbeit.

Betroffene Datei: `scripts/automatik.sh` (Schritt `presse-pruefen`)

Status: wartet auf Manuels OK

## KW50-2026: Ausfall und Verspätung im Laufstand sichtbar machen und um 7 Uhr melden

Begründung: Am 11.12. startete kein Lauf, am 12.12. erst um 13:47. Beides steht nur indirekt in `qa/laufstand.md`: Die Zeile für den 11.12. fehlt, und der 12.12. trägt „LIVE_OK 14:15“. Der Tokenbericht zählt für sieben Tage sechs Läufe, einen Presse-Bericht für den 11.12. gibt es nicht. Die Regeln der Lernliste greifen erst, wenn ein Lauf startet. Vorschlag in zwei Teilen. Erstens schreibt der Schritt `fertig` bei Start nach 7 Uhr „VERSPÄTET, Start <Uhrzeit>“ in die Laufstand-Zeile. Zweitens prüft eine vom Lauf unabhängige Zeitsteuerung um 7:00, ob die Zeile des Tages fehlt, schreibt dann „<Datum> | AUSGEFALLEN, kein Start bis 07:00“ in `qa/laufstand.md` und löst den vorhandenen Einmal-Ping aus. So fällt ein zweiter Fehlstart in Folge wie am 12.12. am selben Morgen auf. Die Ursache des Ausfalls vom 11.12. ist aus den Dateien nicht ablesbar und müsste dabei geklärt werden (Wachfenster, geschlossener Deckel). Der Vorschlag ergänzt die beiden offenen Vorschläge aus KW48 zum Kennzeichen im Tokenbericht und zum Schritt `status`.

Betroffene Dateien: `scripts/automatik.sh` (Schritt `fertig`), `scripts/morgens-wach-einrichten.sh` (Prüfung um 7:00)

Status: wartet auf Manuels OK

## KW50-2026: Tokenbericht zerlegt den Startkontext

Begründung: Der Startkontext liegt an allen sechs Lauftagen bei 89k bis 95k und damit bei rund zwei Dritteln des Höchststands von 132k bis 151k, bevor der erste Zug läuft. Bei 58 bis 80 Hauptzügen trägt er einen großen Teil der 24,1 bis 31,4 Mio Kontext je Lauf. Welche Dateien ihn füllen, zeigt der Bericht nicht. Vorschlag: `tokenbericht` nennt die Größe der beim Start geladenen Dateien (Anleitung, Lernliste, Vortagsausgaben). Die Aufschlüsselung nach Presse-Helfer und Bild-Helfer ist schon im Vorschlag aus KW49 enthalten und bleibt nötig: Die Hilfszüge liegen bei 117 bis 174 je Lauf und erscheinen weiter nur als Summe. Mit beiden Teilen kann die Konferenz am größten Posten kürzen, ohne Presse-Lektüre oder Bildprüfung anzutasten. Das Skript bleibt rein lesend.

Betroffene Datei: `scripts/tokenbericht.py`

Status: wartet auf Manuels OK
