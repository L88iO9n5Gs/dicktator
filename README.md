# Dicktator

Taste halten, sprechen, loslassen: Der Text steht dort, wo der Cursor ist. In jedem Programm auf dem Mac, auf Deutsch.
Die Sprache wird auf dem Mac erkannt, der Ton geht nirgends hin. Ins Internet geht Dicktator nur, um nach einer neuen
Fassung zu sehen.

Gleich abschicken: nach dem Loslassen sofort Enter drücken. Dicktator merkt es sich und drückt Enter, sobald der Text da ist.
Kommt kein Text, wird nichts abgeschickt.

Dicktator ist [Handy](https://github.com/cjpais/Handy) mit dem kleinen Sprachmodell
[tinyasr](https://github.com/dkaraush/tinyasr), eigenem Namen und deutscher Voreinstellung. Mit den Machern von beiden hat
es nichts zu tun.

## Installieren

1. `Dicktator-x86_64.dmg` unter [Releases](../../releases/latest) laden. Gebaut wird nur für Macs mit Intel-Prozessor.
2. Öffnen und Dicktator in „Programme“ ziehen.
3. Dicktator starten. macOS sperrt das beim ersten Mal, weil die App nicht bei Apple angemeldet ist. Dann:
   Systemeinstellungen → Datenschutz & Sicherheit → nach unten → „Dennoch öffnen“.
4. Mikrofon und Bedienungshilfen erlauben. Ohne Bedienungshilfen darf Dicktator nichts eintippen.
5. In ein Textfeld klicken, Option + Leertaste halten, sprechen, loslassen. Die Taste lässt sich in den Einstellungen ändern.

## Neue Fassungen

Kommen von allein. Dicktator sucht beim Start und danach alle sechs Stunden, lädt die neue Fassung und startet neu, sobald
zwei Minuten lang nichts läuft. Abschalten geht in den Einstellungen.

Gebaut wird montags auf GitHub (`.github/workflows/dicktator.yml`): Gibt es eine Fassung von Handy, die mindestens sieben
Tage alt ist, kommen unsere Änderungen darauf, die App wird gebaut und muss einen gesprochenen Satz verstehen. Erst dann
wird sie veröffentlicht. Geht etwas schief, bleibt überall die alte Fassung, und GitHub schreibt dem Besitzer eine Mail.

## Etwas ändern

| Datei | Wofür |
|---|---|
| `fassung` | Fassung von Handy und unsere Nummer dazu, `0.10.3 1` wird 0.10.301 |
| `dicktator.patch` | alles, was anders ist als bei Handy |
| `holen.sh` | holt Handy nach `handy/` und legt den Patch darauf |
| `bauen.sh`, `probe.sh` | bauen und prüfen, Ergebnis in `ausgabe/` |
| `suchen.sh`, `veroeffentlichen.sh` | nur für GitHub |

1. `bash holen.sh`, dann in `handy/` ändern.
2. Patch neu schreiben: `git -C handy add -A && git -C handy diff --cached --binary --full-index v0.10.3 > dicktator.patch`
   (statt 0.10.3 die Fassung aus `fassung`).
3. In `fassung` die zweite Zahl um eins erhöhen, committen, pushen.
4. Auf GitHub: Actions → Dicktator → Run workflow. Oder bis Montag warten.

**Der Montags-Lauf ist rot, weil der Patch nicht mehr passt:** in `fassung` die neue Fassung von Handy eintragen,
`bash holen.sh` zeigt die Stellen. Die Konflikte in `handy/` lösen, dann weiter ab Schritt 2.

**Schlüssel:** Stempel und Update-Schlüssel liegen als Secrets in diesem Repository und auf dem Mac des Besitzers in
`~/.config/dicktator`. Geht der Update-Schlüssel verloren, nehmen die installierten Apps keine neue Fassung mehr an, und
jeder muss sie einmal neu laden. Beim Stempel verlangt macOS die Freigaben neu.

## Lizenz

Handy steht unter MIT (`LICENSE-Handy.txt`), tinyasr 0.1.0 unter GPL-3.0-or-later. Die fertige App und dieses Repository
stehen deshalb unter GPL-3.0-or-later (`LICENSE`). Den ganzen Quelltext ergibt `holen.sh`.
