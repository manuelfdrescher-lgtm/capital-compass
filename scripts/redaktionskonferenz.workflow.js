export const meta = {
  name: 'capital-compass-redaktionskonferenz',
  description: 'Wöchentliche Redaktionskonferenz: vier Prüfer bewerten die Ausgaben der Woche, ein Chefredakteur pflegt die Lernliste',
  whenToUse: 'Sonntagabend, nach dem letzten Morgenlauf der Woche',
  phases: [
    { title: 'Prüfen', detail: 'Inhalt, Sprache, Bilder, Ablauf parallel' },
    { title: 'Chefredaktion', detail: 'Belege prüfen, Lernliste und Wochenbericht schreiben' },
  ],
}

// args: { von: 'JJJJ-MM-TT', bis: 'JJJJ-MM-TT', kw: 'KW48-2026', daten: ['JJJJ-MM-TT', ...] }
const A = args || {}
const R = '/Users/manueldrescher/Library/Mobile Documents/com~apple~CloudDocs/HHL/Courses/4th term/BPS/Claude/capital-market-daily'
const daten = (A.daten || []).join(', ')

const GEMEINSAM = `Du arbeitest in der wöchentlichen Redaktionskonferenz der Finanzzeitung „The Capital Compass“ (deutschsprachig, erscheint täglich, Leser sind Studierende und Berufseinsteiger mit Interesse an Märkten). Repository: ${R}
Woche: ${A.kw} (${A.von} bis ${A.bis}). Ausgaben dieser Woche: ${R}/content/editions/<DATUM>-morning.json für die Daten ${daten}.
Weitere Quellen: ${R}/scripts/lernliste.md (geltende Regeln), ${R}/qa/laufstand.md, ${R}/qa/presse-<DATUM>.md (Berichte des täglichen Presse-Abgleichs, falls vorhanden), ${R}/qa/bilder-<DATUM>.json (Bildzuordnung mit alt und caption).
Arbeite nur lesend. Ändere keine Datei. Öffne keine Websites. Shell nur, wenn der Auftrag einen automatik.sh-Schritt nennt, und dann nur als: bash "${R}/scripts/automatik.sh" <schritt>.
Sparsam lesen: Ausgabe-Dateien gezielt durchsuchen (Grep) oder abschnittsweise lesen, nicht alles doppelt.
Feste Regeln der Zeitung, die nie aufgeweicht werden: keine Wörter „sondern“ und „nicht nur“, keine Gedankenstriche, keine Anrede mit du, keine persönlichen Bezüge (Manuel, Praktikum, Corporate Strategy Group), keine SAP-internen Inhalte, nur seriöse Quellen, eigenes KI-Foto je Artikel, anatomisch korrekte Menschen, kein lesbarer Text und keine Logos in Bildern.
Liefere nur Befunde mit konkretem Beleg (Datum, Artikel-id, Zitat oder Bildnummer). Keine allgemeinen Ratschläge ohne Beleg. Höchstens 6 Befunde, höchstens 3 neue Regeln, höchstens 2 Code-Vorschläge, das Wichtigste zuerst.`

const SCHEMA = {
  type: 'object',
  properties: {
    befunde: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          titel: { type: 'string' },
          beleg: { type: 'string' },
          schwere: { type: 'string', enum: ['hoch', 'mittel', 'niedrig'] },
        },
        required: ['titel', 'beleg', 'schwere'],
      },
    },
    regeln: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          bereich: { type: 'string', enum: ['Inhalt und Presse', 'Sprache und Stil', 'Bilder', 'Ablauf'] },
          regel: { type: 'string' },
          anlass: { type: 'string' },
        },
        required: ['bereich', 'regel', 'anlass'],
      },
    },
    code_vorschlaege: {
      type: 'array',
      items: {
        type: 'object',
        properties: { titel: { type: 'string' }, begruendung: { type: 'string' }, datei: { type: 'string' } },
        required: ['titel', 'begruendung'],
      },
    },
    lob: { type: 'string' },
  },
  required: ['befunde', 'regeln', 'code_vorschlaege'],
}

const PRUEFER = [
  {
    key: 'inhalt',
    label: 'Prüfer Inhalt und Presse',
    auftrag: `Prüfe die Inhalte der Woche wie ein Ressortleiter beim Handelsblatt: stimmen Zahlen innerhalb eines Artikels und zwischen Artikel und Marktübersicht (marketSnapshot) überein, werden Fakten über Tage veraltet weitergetragen, wiederholen sich Geschichten ohne neuen Stand, fehlt Einordnung (was heißt das für Anleger), sind Quellen seriös und datiert, nutzt der Presse-Abgleich (qa/presse-*.md) die gelesenen Artikel gut, ist der SAP-Leitartikel stark und öffentlich belegt. Achte auf Widersprüche zwischen Tagen.`,
  },
  {
    key: 'sprache',
    label: 'Prüfer Sprache und Stil',
    auftrag: `Prüfe Sprache und Stil der Woche: klar, konkret, faktenstark wie Handelsblatt, WirtschaftsWoche und FT, dabei etwas einfacher und erklärender. Werden Fachbegriffe beim ersten Auftreten erklärt, sind Überschriften präzise und nicht reißerisch, sind Sätze zu lang, gibt es Füllwörter, englische Floskeln, Wiederholungen, Verstöße gegen die festen Regeln (per Grep nach „sondern“, „nicht nur“, „ – “, „ — “, „ du “, „dein“ suchen). Prüfe auch Bildunterschriften in qa/bilder-*.json.`,
  },
  {
    key: 'bilder',
    label: 'Prüfer Bilder',
    auftrag: `Prüfe die Bilder der Woche. Sieh dir mit Read die Kontaktbögen ${R}/qa/kontaktbogen-<MMTT>.jpg der Woche an (MMTT = Monat und Tag, z. B. 1129) und gleiche sie mit qa/bilder-<DATUM>.json und den Überschriften ab. Achte auf: Bild passt zur Geschichte, Abwechslung im Bildaufbau innerhalb eines Tages und über die Woche (z. B. immer wieder Person am Fenster vor Bildschirmen), sichtbare Anatomiefehler, lesbarer Text, Logos, Flaggen bei Politikmotiven, ähnliche Motive an aufeinanderfolgenden Tagen. Gib bei Regeln konkrete Prompt-Hinweise für den Bild-Redakteur.`,
  },
  {
    key: 'ablauf',
    label: 'Prüfer Ablauf und Verbrauch',
    auftrag: `Prüfe den technischen Ablauf der Woche. Führe aus: bash "${R}/scripts/automatik.sh" tokenbericht 7 . Lies qa/laufstand.md und die Abschnitte „Probleme“ der qa/presse-*.md. Ziel: gleiche Prüftiefe bei weniger Verbrauch und ohne Hänger. Bewerte Kontext gesamt je Lauf, Züge, Startkontext, häufigste Werkzeuge, ausgefallene oder verspätete Läufe (Lauf nach 7 Uhr gilt als verspätet). Regeln nur für das Verhalten der Läufe (Lesen, Warten, Werkzeugwahl); Änderungen an Skripten als code_vorschlaege mit Datei. Schlage nie vor, die Presse-Lektüre oder Bildprüfung zu kürzen.`,
  },
]

phase('Prüfen')
const ergebnisse = await parallel(
  PRUEFER.map((p) => () =>
    agent(`${GEMEINSAM}\n\nDein Auftrag als ${p.label}:\n${p.auftrag}`, { label: p.label, phase: 'Prüfen', schema: SCHEMA }).then((r) => (r ? { ...r, pruefer: p.label } : null)),
  ),
)
const da = ergebnisse.filter(Boolean)
log(`${da.length} von ${PRUEFER.length} Prüfern haben geliefert`)

phase('Chefredaktion')
const bericht = await agent(
  `Du bist Chefredakteur von „The Capital Compass“ und leitest die Redaktionskonferenz ${A.kw} (${A.von} bis ${A.bis}). Repository: ${R}
Hier die Ergebnisse der Prüfer als JSON:
${JSON.stringify(da, null, 1)}

Aufgaben:
1. Prüfe jeden Befund und jede vorgeschlagene Regel an der genannten Stelle selbst nach (Read oder Grep in ${R}/content/editions/, ${R}/qa/). Verwirf alles ohne tragfähigen Beleg. Verwirf jede Regel, die Presse-Lektüre oder Bildprüfung abschwächt oder einer festen Regel widerspricht.
2. Aktualisiere ${R}/scripts/lernliste.md: neue Regeln in den passenden Abschnitt als „- <Regel> (seit ${A.bis}, Anlass: <kurz>)“. Höchstens 25 Regeln insgesamt. Streiche Regeln, die sich erledigt haben oder doppelt sind. Formuliere jede Regel als klare Handlungsanweisung für den Morgenlauf, den Presse-Redakteur oder den Bild-Redakteur. Den Kopf der Datei unverändert lassen.
3. Schreibe den Wochenbericht ${R}/redaktion/${A.kw}.md für Manuel: Was gut lief, die wichtigsten Befunde mit Beleg, welche Regeln neu sind und welche gestrichen wurden, Verbrauch der Woche (aus dem Befund des Ablauf-Prüfers). Ganze, normale Sätze, Fließtext statt Stichpunkt-Kaskaden, keine Gedankenstriche, höchstens eine Seite.
4. Hänge Code-Vorschläge mit tragfähigem Beleg an ${R}/redaktion/vorschlaege.md an (Datei anlegen, falls sie fehlt): „## ${A.kw}: <Titel>“, darunter Begründung, betroffene Datei und „Status: wartet auf Manuels OK“. Setze keinen Vorschlag selbst um, ändere keine Skripte und keine Website-Dateien.
Antworte zum Schluss mit höchstens 6 Zeilen: Zahl der übernommenen Regeln, gestrichene Regeln, Code-Vorschläge, wichtigster Befund.`,
  { label: 'Chefredakteur', phase: 'Chefredaktion' },
)
return { pruefer: da.length, bericht }
