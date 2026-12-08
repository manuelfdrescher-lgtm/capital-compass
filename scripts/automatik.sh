#!/bin/bash
# Einziger Einstiegspunkt für den täglichen, unbeaufsichtigten Deploy-Lauf
# (geplante Aufgabe „capital-compass-deploy“). Die Aufgabe führt Shell-
# Befehle nur über dieses Skript aus; genau dafür ist es in
# BPS/Claude/.claude/settings.local.json freigegeben. So kann kein Lauf an
# einer Rückfrage hängen bleiben.
#
# Aufruf aus dem Ordner BPS/Claude:
#   bash capital-market-daily/scripts/automatik.sh <schritt> [argumente]
# Das Datum ist immer heute, außer DATUM=JJJJ-MM-TT steht als letztes Argument.
set -uo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO" || exit 1
export GIT_AUTHOR_NAME="Manuel Drescher" GIT_AUTHOR_EMAIL="manueldrescher@MacBook-Pro-6.local"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
REMOTE="https://github.com/manuelfdrescher-lgtm/capital-compass.git"
LIVE="https://manuelfdrescher-lgtm.github.io/capital-compass"

schritt="${1:-hilfe}"; shift || true
DATUM="$(date +%Y-%m-%d)"
for a in "$@"; do [[ "$a" =~ ^DATUM=([0-9]{4}-[0-9]{2}-[0-9]{2})$ ]] && DATUM="${BASH_REMATCH[1]}"; done
MMTT="${DATUM:5:2}${DATUM:8:2}"
EIN="incoming/$DATUM-morning.json"
AUSGABE="content/editions/$DATUM-morning.json"

case "$schritt" in
  status)
    echo "Datum: $DATUM"
    [ -f "$AUSGABE" ] && echo "AUSGABE_SCHON_IM_REPO: $AUSGABE" || echo "AUSGABE_FEHLT_IM_REPO"
    [ -f "$EIN" ] && echo "INCOMING_VORHANDEN: $EIN" || echo "INCOMING_FEHLT"
    ls -t ~/Downloads/"$DATUM"-morning*.json 2>/dev/null | head -3 | sed 's/^/DOWNLOAD: /' || true
    ls ~/Downloads/cc-art-"$MMTT"-*.png 2>/dev/null | wc -l | sed 's/^ */BILDER_IN_DOWNLOADS: /'
    echo "Letzte Ausgaben im Repo:"; ls content/editions | tail -3
    ;;

  chrome|chrome-wecken)
    # Chrome ohne offenes Fenster meldet die Erweiterung als "nicht verbunden"; ein Fenster im Hintergrund öffnen behebt das.
    # Nur ein Fenster öffnen, wenn keines da ist; sonst sammeln sich leere Tabs an (Hinweis Manuel 29.11.)
    fenster=$(osascript -e 'tell application "Google Chrome" to count windows' 2>/dev/null || echo 0)
    if [ "${fenster:-0}" -gt 0 ]; then echo "CHROME_FENSTER_DA"; else open -g -a "Google Chrome" about:blank && sleep 8 && echo "CHROME_FENSTER_OFFEN"; fi
    ;;

  tabs-aufraeumen)
    # Schließt am Ende jedes Laufs alle Tabs, die Läufe öffnen: leere Tabs, ChatGPT, Cowork-Seite, Presse-Seiten.
    # Falle (07.12.): Laufen verwaiste unsichtbare Test-Chromes (headless, Profil .../T/proof-*), spricht AppleScript
    # mit einem davon statt mit Manuels Chrome und schließt nichts. Solche Reste (älter als 1 Stunde) zuerst beenden.
    for p in $(pgrep -f "Contents/MacOS/Google Chrome --headless=new .*user-data-dir=/var/folders/.*/T/proof-"); do
      alter=$(ps -o etime= -p "$p" | tr -d ' ')
      case "$alter" in *-*|*:*:*) kill "$p" && echo "VERWAISTES_HINTERGRUND_CHROME_BEENDET: $p ($alter)";; esac
    done
    sleep 2
    osascript <<'OSA'
tell application "Google Chrome"
  set n to 0
  repeat with w in (every window)
    repeat with i from (count of tabs of w) to 1 by -1
      set u to URL of tab i of w
      if u is "about:blank" or u starts with "chrome://newtab" or u starts with "https://chatgpt.com" or u starts with "https://claude.ai/scheduled-task" or u starts with "https://claude.ai/code/session" or u starts with "https://www.handelsblatt.com" or u starts with "https://www.wiwo.de" or u starts with "https://www.ft.com" then
        close tab i of w
        set n to n + 1
      end if
    end repeat
  end repeat
  set offen to 0
  repeat with w in (every window)
    set offen to offen + (count of tabs of w)
  end repeat
  return "TABS_GESCHLOSSEN: " & n & " | OFFEN_GEBLIEBEN: " & offen
end tell
OSA
    ;;

  holen)
    f="$(ls -t ~/Downloads/"$DATUM"-morning*.json 2>/dev/null | head -1)"
    [ -z "$f" ] && { echo "FEHLER: keine Datei $DATUM-morning*.json in ~/Downloads"; exit 1; }
    cp "$f" "$EIN" && python3 -c "import json,sys; e=json.load(open(sys.argv[1])); print('OK', sys.argv[1], len(e['articles']), 'Artikel')" "$EIN"
    ;;

  umlaute-bericht)
    python3 scripts/fix-umlauts.py "$EIN" report
    echo "Entscheidungen als JSON nach qa/manuell-$DATUM.json schreiben (leerer Wert = unverändert), dann: umlaute-anwenden"
    ;;

  umlaute-anwenden)
    m="qa/manuell-$DATUM.json"; [ -f "$m" ] || echo '{}' > "$m"
    python3 scripts/fix-umlauts.py "$EIN" apply "$m"
    rest="$(grep -o -E '\b(fuer|ueber|Ueber|waehrend|koennen|muessen|moeglich|Aenderung|Laender|Groesse|haelt|faellt|stuetzt|Gebuehr)\b' "$EIN" | sort | uniq -c)"
    [ -n "$rest" ] && { echo "UMLAUT-RESTE:"; echo "$rest"; } || echo "KEINE_UMLAUT_RESTE"
    ;;

  bilder-liste)
    # Kontaktbogen der heruntergeladenen Bilder in Prompt-Reihenfolge, mit
    # Nummern, dazu die Artikel-Reihenfolge der Ausgabe.
    python3 -I - "$MMTT" "$EIN" <<'PY'
import glob, json, os, sys
from PIL import Image, ImageDraw
mmtt, ein = sys.argv[1], sys.argv[2]
bilder = sorted(glob.glob(os.path.expanduser(f"~/Downloads/cc-art-{mmtt}-*.png")))
print(f"{len(bilder)} Bilder")
for b in bilder: print("  ", os.path.basename(b), os.path.getsize(b) // 1024, "KB")
if bilder:
    w, h = 300, 200
    spalten = 5
    bogen = Image.new("RGB", (spalten * (w + 8), ((len(bilder) + spalten - 1) // spalten) * (h + 8)), "white")
    for i, b in enumerate(bilder):
        im = Image.open(b).convert("RGB"); im.thumbnail((w, h))
        x, y = (i % spalten) * (w + 8), (i // spalten) * (h + 8)
        bogen.paste(im, (x, y))
        ImageDraw.Draw(bogen).rectangle([x, y, x + 34, y + 22], fill="black")
        ImageDraw.Draw(bogen).text((x + 6, y + 5), os.path.basename(b)[-6:-4], fill="white")
    os.makedirs("qa", exist_ok=True)
    ziel = f"qa/kontaktbogen-{mmtt}.jpg"; bogen.save(ziel, quality=85)
    print("KONTAKTBOGEN:", os.path.abspath(ziel))
if os.path.exists(ein):
    e = json.load(open(ein))
    print("Artikel in Reihenfolge:")
    for i, a in enumerate(e["articles"], 1): print(f"  {i:02d} {a['id']} | {a['headline'][:70]}")
PY
    ;;

  bild-weg)
    # Altes Bild vor dem Neuerzeugen beiseiteschieben, damit Chrome den neuen Download nicht umbenennt
    nn="${1:-}"; [[ "$nn" =~ ^[0-9]{2}$ ]] || { echo "FEHLER: zweistellige Nummer angeben, z. B. bild-weg 03"; exit 1; }
    alt=~/Downloads/"cc-art-$MMTT-$nn.png"
    [ -f "$alt" ] || { echo "KEIN_ALTES_BILD $nn"; exit 0; }
    mkdir -p qa/bilder-ersetzt && mv "$alt" "qa/bilder-ersetzt/cc-art-$MMTT-$nn-$(date +%H%M%S).png" && echo "BILD_WEG $nn"
    ;;

  bilder)
    # Zuordnung aus qa/bilder-<DATUM>.json:
    # [{"id": "artikel-id", "nr": 1, "datei": "motiv-slug", "alt": "...", "caption": "..."}, ...]
    z="qa/bilder-$DATUM.json"; [ -f "$z" ] || { echo "FEHLER: $z fehlt"; exit 1; }
    python3 -I - "$z" "$EIN" "$MMTT" <<'PY'
import json, os, subprocess, sys
z, ein, mmtt = sys.argv[1:4]
zuordnung = json.load(open(z)); e = json.load(open(ein))
artikel = {a["id"]: a for a in e["articles"]}
fehler = 0
for b in zuordnung:
    png = os.path.expanduser(f"~/Downloads/cc-art-{mmtt}-{int(b['nr']):02d}.png")
    jpg = f"public/images/{b['datei']}.jpg"
    if b["id"] not in artikel or not os.path.exists(png):
        print("FEHLER:", b["id"], png); fehler += 1; continue
    subprocess.run(["sips", "-Z", "1400", "-s", "format", "jpeg", "-s", "formatOptions", "82", png, "--out", jpg], check=True, capture_output=True)
    artikel[b["id"]]["image"] = {"file": f"{b['datei']}.jpg", "alt": b["alt"], "caption": b["caption"], "credit": "Bild: KI-generiert (redaktionelle Illustration)"}
json.dump(e, open(ein, "w"), ensure_ascii=False, indent=2)
ohne = [a["id"] for a in e["articles"] if not a.get("image")]
dateien = {a["image"]["file"] for a in e["articles"] if a.get("image")}
print("Artikel:", len(e["articles"]), "| eindeutige Bilder:", len(dateien), "| ohne Bild:", ohne or "keine")
print("BILDER_OK" if not ohne and len(dateien) == len(e["articles"]) and not fehler else "BILDER_FEHLER")
PY
    ;;

  einspielen)
    node scripts/ingest.mjs "$EIN" || { echo "FEHLER: Ingest abgelehnt (Meldungen oben). Betroffene Stelle in $EIN korrigieren und einspielen wiederholen."; exit 1; }
    node scripts/validate.mjs | tail -3 || { echo "FEHLER: Validierung"; exit 1; }
    python3 -I - "$AUSGABE" "$DATUM" <<'PY'
import json, sys, re
datei, datum = sys.argv[1:3]
e = json.load(open(datei))
leit = e["articles"][0]
sap = "SAP" in (leit.get("kicker", "") + leit["headline"])
andere = [a for a in e["articles"][1:] if a.get("ressort") != "lernecke"]
mit = sum(1 for a in andere if (a.get("sapBezug") or "").strip())
print(f"SAP-LEITARTIKEL: {'ja' if sap else 'NEIN'} ({leit['headline'][:60]})")
print(f"SAP-KAESTEN: {mit} von {len(andere)}")
log = open("content/stock-picks-log.md").read()
neu = []
for p in e.get("stockPicks", []):
    if f"{datum}-morning | {p['name']}" in log: continue
    these = re.split(r"(?<=[.!?])\s", p.get("thesis", "").strip())[0][:140].rstrip(".")
    cap = (p.get("marketCapEUR") or "").replace("ca. ", "rund ").replace(" EUR", " €")
    neu.append(f"- {datum}-morning | {p['name']} ({p['ticker']}) | — _({cap}; {these})_")
if neu:
    with open("content/stock-picks-log.md", "a") as f: f.write("\n".join(neu) + "\n")
print("PICKS_EINGETRAGEN:", len(neu))
PY
    ;;

  qa)
    unset GITHUB_REPOSITORY
    npm run build >/tmp/cc-build.log 2>&1 || { tail -20 /tmp/cc-build.log; echo "FEHLER: Build"; exit 1; }
    node scripts/design-qa.mjs 2>&1 | tail -4
    # Datum im Seitenkopf (= Datum, das der Vorspann tippt) vor dem Veröffentlichen prüfen
    python3 -I - "$DATUM" <<'PY'
import sys, re, datetime
d = datetime.date.fromisoformat(sys.argv[1])
tage = ["Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag", "Sonntag"]
monate = ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"]
soll = f"{tage[d.weekday()]}, {d.day}. {monate[d.month - 1]} {d.year}"
m = re.search(r'class="datumszeile"[^>]*>\s*<span[^>]*>([^<]+)<', open("dist/index.html").read())
ist = m.group(1).strip() if m else "nichts gefunden"
print("VORSPANN_DATUM:", "ok" if ist == soll else f"FALSCH (Soll {soll}, Ist {ist})", f"({ist})")
PY
    ;;

  veroeffentlichen)
    msg="${1:-Ausgabe $DATUM-morning mit eigenem Bild je Artikel}"
    [[ "$msg" == DATUM=* ]] && msg="Ausgabe $DATUM-morning mit eigenem Bild je Artikel"
    git add -A
    git diff --cached --quiet || git commit -q -m "$msg" || { echo "FEHLER: Commit"; exit 1; }
    git push -q origin main 2>&1 | tail -2
    # dist frisch anlegen: iCloud legt sonst Doppel an ("x 2") und lässt Dateien aus
    rm -rf dist
    GITHUB_REPOSITORY="manuelfdrescher-lgtm/capital-compass" npm run build >/tmp/cc-build.log 2>&1 || { tail -20 /tmp/cc-build.log; echo "FEHLER: Build mit Basispfad"; exit 1; }
    cd dist || exit 1
    rm -rf .git && git init -q && git checkout -q -b gh-pages && touch .nojekyll
    git add -A && git commit -q -m "Deploy $DATUM" || { echo "FEHLER: gh-pages-Commit"; exit 1; }
    git config http.postBuffer 524288000; git config http.version HTTP/1.1
    git push -f -q "$REMOTE" gh-pages 2>&1 || { sleep 20; git push -f -q "$REMOTE" HEAD:refs/heads/gh-pages 2>&1; }
    lokal="$(git rev-parse --short HEAD)"; fern="$(git ls-remote "$REMOTE" gh-pages | cut -c1-7)"
    echo "gh-pages lokal $lokal, GitHub $fern"
    [ "$lokal" = "$fern" ] && echo "VEROEFFENTLICHT" || { echo "FEHLER: GitHub-Stand weicht ab"; exit 1; }
    ;;

  live)
    python3 -I - "$AUSGABE" "$DATUM" "$LIVE" <<'PY'
import json, sys, time, urllib.request, datetime
datei, datum, live = sys.argv[1:4]
e = json.load(open(datei))
tage = ["Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag", "Sonntag"]
monate = ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"]
d = datetime.date.fromisoformat(datum)
text = f"{tage[d.weekday()]}, {d.day}. {monate[d.month - 1]} {d.year}"
def holen(url):
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=30) as r: return r.status, r.read()
html = ""
for versuch in range(30):  # bis zu 5 Minuten auf GitHub Pages warten
    try:
        _, roh = holen(f"{live}/?v={int(time.time())}"); html = roh.decode("utf-8")
        if text in html: break
    except Exception: pass
    time.sleep(10)
ok = True
# Der Vorspann tippt eine Kopie der Datumszeile im Seitenkopf, also genau diese prüfen
import re
m = re.search(r'class="datumszeile"[^>]*>\s*<span[^>]*>([^<]+)<', html)
kopf = m.group(1).strip() if m else ""
print("DATUM_LIVE:", "ja" if kopf == text else "NEIN", f"({text}; Kopf und Vorspann zeigen: {kopf or 'nichts gefunden'})"); ok &= kopf == text
leit = e["articles"][0]["id"]
erster = html.find('class="artikel artikel--leit"')
print("LEITARTIKEL_VORN:", "ja" if erster >= 0 and f'id="{leit}"' in html[erster:erster + 300] else "NEIN")
reste = [w for w in [" fuer ", " ueber ", " waehrend "] if w in html]
print("UMLAUTE:", "ok" if not reste else f"RESTE {reste}"); ok &= not reste
for a in e["articles"]:
    f = a.get("image", {}).get("file")
    try:
        status, inhalt = holen(f"{live}/images/{f}")
        gut = status == 200 and len(inhalt) > 50_000
    except Exception:
        gut = False
    if not gut: print("BILD_FEHLT:", f); ok = False
print("LIVE_OK" if ok else "LIVE_FEHLER")
PY
    ;;

  bilder-warten)
    # Wartet ohne Zwischenschritte, bis alle Bilder des Tages in ~/Downloads liegen (höchstens gut 9 Minuten je Aufruf)
    soll="${1:-}"; [[ "$soll" =~ ^[0-9]+$ ]] || { echo "FEHLER: Anzahl angeben, z. B. bilder-warten 18"; exit 1; }
    vorher=$(ls ~/Downloads/cc-art-"$MMTT"-[0-9][0-9].png 2>/dev/null | wc -l | tr -d ' ')
    for i in $(seq 1 55); do
      n=$(ls ~/Downloads/cc-art-"$MMTT"-[0-9][0-9].png 2>/dev/null | wc -l | tr -d ' ')
      [ "$n" -ge "$soll" ] && break
      sleep 10
    done
    n=$(ls ~/Downloads/cc-art-"$MMTT"-[0-9][0-9].png 2>/dev/null | wc -l | tr -d ' ')
    da=$(ls ~/Downloads/cc-art-"$MMTT"-[0-9][0-9].png 2>/dev/null | sed -E 's/.*-([0-9]{2})\.png/\1/' | tr '\n' ' ')
    echo "Bilder: $n von $soll (vorher $vorher) | vorhanden: $da"
    [ "$n" -ge "$soll" ] && echo "BILDER_VOLLSTAENDIG" || echo "BILDER_UNVOLLSTAENDIG"
    ;;

  nahaufnahme)
    # Große Ansichten ausgewählter Bilder für die Anatomie-Prüfung, bis zu 6 je Bogen
    [ $# -ge 1 ] || { echo "FEHLER: Bildnummern angeben, z. B. nahaufnahme 02 05 07"; exit 1; }
    python3 -I - "$MMTT" "$@" <<'PY'
import os, sys
from PIL import Image, ImageDraw
mmtt = sys.argv[1]
nums = [a for a in sys.argv[2:] if a.isdigit()]
nums = [f"{int(a):02d}" for a in nums]
os.makedirs("qa", exist_ok=True)
for b in range(0, len(nums), 6):
    teil = nums[b:b + 6]; w = 760
    ims = []
    for n in teil:
        f = os.path.expanduser(f"~/Downloads/cc-art-{mmtt}-{n}.png")
        if not os.path.exists(f): print("FEHLT:", n); continue
        im = Image.open(f).convert("RGB"); im = im.resize((w, int(w * im.height / im.width))); ims.append((n, im))
    if not ims: continue
    h = max(im.height for _, im in ims); spalten = 2; zeilen = (len(ims) + 1) // 2
    bogen = Image.new("RGB", (spalten * (w + 8), zeilen * (h + 8)), "white")
    for i, (n, im) in enumerate(ims):
        x, y = (i % 2) * (w + 8), (i // 2) * (h + 8); bogen.paste(im, (x, y))
        ImageDraw.Draw(bogen).rectangle([x, y, x + 40, y + 26], fill="black"); ImageDraw.Draw(bogen).text((x + 8, y + 7), n, fill="white")
    ziel = f"qa/nahaufnahme-{mmtt}" + ("" if b == 0 else f"-{b // 6 + 1}") + ".jpg"
    bogen.save(ziel, quality=80); print("NAHAUFNAHME:", os.path.abspath(ziel), "|", " ".join(n for n, _ in ims))
PY
    ;;

  presse-pruefen)
    # Prüft den Bericht des Presse-Redakteurs: alle sechs Seiten gelesen, mindestens ein Volltext, Quellen eingetragen
    python3 -I - "qa/presse-$DATUM.md" "$EIN" <<'PY'
import json, os, sys, re
bericht, ein = sys.argv[1:3]
if not os.path.exists(bericht): print("PRESSE_FEHLT: kein Bericht", bericht); sys.exit(0)
t = open(bericht).read()
seiten = ["https://www.handelsblatt.com/ |", "https://www.handelsblatt.com/themen/sap |", "https://www.wiwo.de/ |", "https://www.wiwo.de/themen/sap |", "https://www.ft.com/ |", "https://www.ft.com/stream/166623cd-685e-4fc3-946d-9e67c9a4041d |"]
gelesen = [s for s in seiten if re.search(re.escape(s) + r"\s*gelesen", t)]
voll = len(re.findall(r"^- .+\|\s*https?://", t.split("## Ganz gelesen")[-1].split("## Änderungen")[0], re.M)) if "## Ganz gelesen" in t else 0
e = json.load(open(ein))
quellen = sum(1 for a in e["articles"] for q in a.get("sources", []) if re.match(r"(Handelsblatt|WirtschaftsWoche|WiWo|Financial Times|FT)\b", q.get("title", "")))
print(f"Seiten gelesen: {len(gelesen)} von 6 | Volltexte: {voll} | Presse-Quellen in der Ausgabe: {quellen}")
for s in seiten:
    if s not in gelesen: print("  NICHT GELESEN:", s.rstrip(" |"))
print("PRESSE_OK" if len(gelesen) == 6 and voll >= 1 else "PRESSE_LUECKE")
PY
    ;;

  fertig)
    # qa, veröffentlichen und live in einem Schritt; bricht beim ersten Befund ab
    msg="${1:-Ausgabe $DATUM-morning mit eigenem Bild je Artikel}"; [[ "$msg" == DATUM=* ]] && msg="Ausgabe $DATUM-morning mit eigenem Bild je Artikel"
    rm -rf dist
    q="$(bash "$REPO/scripts/automatik.sh" qa DATUM="$DATUM" 2>&1)"; echo "$q" | tail -4
    echo "$q" | grep -q "Keine automatischen Befunde" || { echo "FERTIG_ABGEBROCHEN: qa meldet Befunde"; exit 1; }
    echo "$q" | grep -q "VORSPANN_DATUM: ok" || { echo "FERTIG_ABGEBROCHEN: Vorspann-Datum falsch"; exit 1; }
    bash "$REPO/scripts/automatik.sh" veroeffentlichen "$msg" DATUM="$DATUM" | tail -2 | grep -q "VEROEFFENTLICHT" || { echo "FERTIG_ABGEBROCHEN: Veröffentlichen fehlgeschlagen"; exit 1; }
    echo "VEROEFFENTLICHT"
    l="$(bash "$REPO/scripts/automatik.sh" live DATUM="$DATUM" 2>&1)"; echo "$l"
    if echo "$l" | grep -q "LIVE_OK"; then
      nr=$(python3 -c "import json,sys;e=json.load(open(sys.argv[1]));print(e['edition']['number'], len(e['articles']))" "$AUSGABE")
      echo "$DATUM | Nr. ${nr% *} | ${nr#* } Artikel | LIVE_OK $(date +%H:%M)" >> qa/laufstand.md
    fi
    ;;

  tokenbericht)
    python3 -I scripts/tokenbericht.py "${1:-7}"
    ;;

  konferenz-daten)
    # Argumente für die wöchentliche Redaktionskonferenz (Workflow scripts/redaktionskonferenz.workflow.js)
    python3 -I - "$DATUM" <<'PY'
import datetime, json, os, sys
bis = datetime.date.fromisoformat(sys.argv[1]); von = bis - datetime.timedelta(days=6)
tage = [(von + datetime.timedelta(days=i)).isoformat() for i in range(7)]
daten = [d for d in tage if os.path.exists(f"content/editions/{d}-morning.json")]
j, w, _ = bis.isocalendar()
print("KONFERENZ_ARGS:", json.dumps({"von": von.isoformat(), "bis": bis.isoformat(), "kw": f"KW{w:02d}-{j}", "daten": daten}))
PY
    ;;

  *)
    echo "Schritte: status | chrome | tabs-aufraeumen | holen | presse-pruefen | umlaute-bericht | umlaute-anwenden | bilder-liste | bilder-warten <Anzahl> | nahaufnahme <NN> … | bild-weg <NN> | bilder | einspielen | qa | veroeffentlichen \"<Commit-Text>\" | live | fertig \"<Commit-Text>\" | tokenbericht [Tage] | konferenz-daten   (optional DATUM=JJJJ-MM-TT)"
    ;;
esac
