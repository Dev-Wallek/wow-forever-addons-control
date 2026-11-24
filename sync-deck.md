# Sync PC ↔ Steam Deck mit git

Zurückgestellt auf unbestimmte Zeit: zu aufwendig einzurichten und aktuell zu halten. Nicht eingerichtet.

Ziel: Einstellungen und Daten der Addons (SavedVariables) sind auf beiden Geräten gleich. Das Spiel läuft nie auf beiden gleichzeitig.

## Was gesynct wird

- `WTF/Account/` als privates GitHub-Repo: SavedVariables (Account und Charakter) und `AddOns.txt` je Charakter (welche Addons an sind). 10 MB Text.
- Nicht gesynct: `WTF/Config.wtf` (Grafik, Auflösung), `WTF/GamePadConfig_Default.json`, `WTF/gamecontrollerdb.txt`; sie liegen außerhalb von `WTF/Account/` und bleiben je Gerät.
- `Interface/AddOns/` (1,8 GB) bleibt außen vor: Fremd-Addons von Hand auf beiden Geräten aktualisieren, die git-Ordner (`ImprovedForever*`, `ForeverTestPad`) per `git pull`.

## Wie es läuft

`wow-sync.sh` liegt im Repo selbst. Es gleicht nur ab, wenn `Wow.exe` nicht läuft: lokale Änderungen committen, `git pull --rebase`, `git push`.

- Ein systemd-Timer ruft es jede Minute auf, auch im Spielmodus des Decks und nach dem Aufwachen.
- In den Startoptionen von Steam (Battle.net) steht es vor `%command%`: vor dem Start wird abgeglichen; schlägt das fehl (kein Netz, Konflikt), startet das Spiel nicht.

## 1. PC einrichten

Vorher `WTF/Account` als `.zip` sichern. Auf GitHub ein leeres privates Repo `wow-wtf` anlegen.

```
cd "…/drive_c/Program Files (x86)/World of Warcraft/_forever_/WTF/Account"
cp ~/Projects/wow_forever_addons_controler_support/wow-sync.sh .
printf '*.bak\n*.old\n' > .gitignore
git init -b main && git add -A && git commit -m "init"
git remote add origin git@github.com:<user>/wow-wtf.git && git push -u origin main
./wow-sync.sh install
```

## 2. Deck einrichten (Desktop-Modus, Konsole)

WoW-Ordner finden:

```
find ~ -maxdepth 12 -type d -path '*_forever_/WTF' 2>/dev/null
```

Dann im gefundenen `WTF`:

```
mv Account Account.deck-alt
git clone git@github.com:<user>/wow-wtf.git Account
Account/wow-sync.sh install
```

## 3. Steam auf beiden Geräten

Battle.net → Eigenschaften → Startoptionen:

```
"<Pfad zu WTF/Account>/wow-sync.sh" %command%
```

## Regel beim Wechseln

Spiel beenden, dann ist der Rest automatisch: der Timer schiebt den Stand innerhalb einer Minute hoch. Das Deck also nicht direkt nach dem Beenden in den Standby schicken.

## Probe

Auf dem PC eine ImprovedForever-Einstellung ändern, Spiel beenden, eine Minute warten, auf dem Deck starten: die Einstellung steht dort.

## Wenn's schiefgeht

- Spiel startet nicht: in einer Konsole in `WTF/Account` `./wow-sync.sh` ausführen, es zeigt den Grund (beim Start über Steam geht die Meldung an Steam, `journalctl --user -u wow-sync` zeigt nur die Läufe des Timers). Bei einem Konflikt (beide Geräte haben ohne Abgleich gespielt) in `WTF/Account` mit `git status` / `git log` entscheiden, welcher Stand bleibt.
- Ältere Stände: `git log`, eine Datei zurückholen mit `git checkout <commit> -- <Datei>`.
