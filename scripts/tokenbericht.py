"""Tokenverbrauch der letzten Morgenläufe (geplante Aufgabe capital-compass-morgenlauf-2).

Aufruf: python3 scripts/tokenbericht.py [Tage]
Zählt je Lauf die Züge des Hauptlaufs und seiner Hilfsagenten, die Summe des gelesenen
Kontexts (das treibt den Verbrauch), den größten Kontext, die geschriebenen Tokens und die
angesehenen Bilder. Liest nur lokale Protokolle, schickt nichts weg.
"""
import collections, datetime, glob, json, os, sys

TAGE = int(sys.argv[1]) if len(sys.argv) > 1 else 7
AUFGABE = "capital-compass-morgenlauf-2"
SITZUNGEN = os.path.expanduser("~/Library/Application Support/Claude/claude-code-sessions")
PROJEKT = os.path.expanduser("~/.claude/projects/-Users-manueldrescher-Library-Mobile-Documents-com-apple-CloudDocs-HHL-Courses-4th-term-BPS-Claude")
grenze = (datetime.datetime.now() - datetime.timedelta(days=TAGE)).timestamp() * 1000


def auswerten(datei):
    w = collections.Counter(); werkzeuge = collections.Counter(); offen = {}
    for zeile in open(datei, errors="ignore"):
        try:
            e = json.loads(zeile)
        except ValueError:
            continue
        if e.get("type") == "assistant":
            u = e["message"].get("usage", {})
            k = u.get("input_tokens", 0) + u.get("cache_read_input_tokens", 0) + u.get("cache_creation_input_tokens", 0)
            w["zuege"] += 1; w["kontext"] += k; w["aus"] += u.get("output_tokens", 0); w["max"] = max(w["max"], k)
            if w["zuege"] == 1: w["start"] = k
            for c in e["message"].get("content", []):
                if c.get("type") == "tool_use":
                    name = c["name"].replace("mcp__claude-in-chrome__", "chrome:")
                    werkzeuge[name] += 1; offen[c["id"]] = name
        elif e.get("type") == "user" and isinstance(e.get("message", {}).get("content"), list):
            for c in e["message"]["content"]:
                if c.get("type") == "tool_result" and isinstance(c.get("content"), list):
                    w["bilder"] += sum(1 for x in c["content"] if x.get("type") == "image")
    return w, werkzeuge


laeufe = []
for meta in glob.glob(SITZUNGEN + "/*/*/local_*.json"):
    try:
        m = json.load(open(meta))
    except ValueError:
        continue
    if m.get("scheduledTaskId") != AUFGABE or m.get("createdAt", 0) < grenze:
        continue
    haupt = f"{PROJEKT}/{m['cliSessionId']}.jsonl"
    if not os.path.exists(haupt):
        continue
    w, werkzeuge = auswerten(haupt)
    hilfe = collections.Counter()
    for sub in glob.glob(f"{PROJEKT}/{m['cliSessionId']}/subagents/**/*.jsonl", recursive=True):
        sw, _ = auswerten(sub); hilfe.update({"zuege": sw["zuege"], "kontext": sw["kontext"], "aus": sw["aus"], "bilder": sw["bilder"]})
    laeufe.append((m["createdAt"], w, hilfe, werkzeuge))

print(f"Morgenläufe der letzten {TAGE} Tage: {len(laeufe)}")
print("Start            Züge(+Hilfe)  Kontext gesamt  Start  Max   Output  Bilder")
for t, w, h, wz in sorted(laeufe, key=lambda x: x[0]):
    zeit = datetime.datetime.fromtimestamp(t / 1000).strftime("%d.%m. %H:%M")
    gesamt = (w["kontext"] + h["kontext"]) / 1e6
    print(f"{zeit}     {w['zuege']:>4} (+{h['zuege']:>3})   {gesamt:>6.1f} Mio      {w['start'] / 1e3:>4.0f}k {w['max'] / 1e3:>4.0f}k {(w['aus'] + h['aus']) / 1e3:>5.0f}k   {w['bilder'] + h['bilder']:>3}")
    print("   häufigste Werkzeuge:", ", ".join(f"{k} {v}" for k, v in wz.most_common(6)))
if laeufe:
    schnitt = sum(w["kontext"] + h["kontext"] for _, w, h, _ in laeufe) / len(laeufe) / 1e6
    print(f"DURCHSCHNITT_KONTEXT_MIO: {schnitt:.1f}")
