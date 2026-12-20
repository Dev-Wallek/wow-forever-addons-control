# Sync PC ↔ Steam Deck mit git

Ziel: Einstellungen und Daten der Addons (SavedVariables) sind auf beiden Geräten gleich. Das Spiel läuft nie auf beiden gleichzeitig.

## Was gesynct wird

- `WTF/Account/` als privates GitHub-Repo, ganz: SavedVariables (Account und Charakter), `AddOns.txt` je Charakter (welche Addons an sind) und die `-cache`-Dateien (`bindings-cache.wtf`, `config-cache.wtf`, `macros-cache.txt`, `edit-mode-cache-account.txt`, `cache.md5`: Tastenbelegung, Makros, Edit Mode). Etwa 27 MB Text.
- Nicht gesynct: `WTF/Config.wtf` (Grafik, Auflösung), `WTF/GamePadConfig_Default.json`, `WTF/gamecontrollerdb.txt`; sie liegen außerhalb von `WTF/Account/` und bleiben je Gerät.
- `Interface/AddOns/` (1,8 GB) bleibt außen vor: Fremd-Addons von Hand auf beiden Geräten aktualisieren, die git-Ordner (`ImprovedForever*`, `ForeverTestPad`) per `git pull`.

## Wie es läuft

`wow-sync.sh` liegt im Repo selbst. Ein systemd-Timer ruft es jede Minute auf, auch im Spielmodus des Decks. Läuft `Wow.exe`, tut es nichts; sonst committet es lokale Änderungen, holt den Stand des anderen Geräts (`git pull --rebase`) und schiebt den eigenen hoch (`git push`).

- Vor dem Start: wie das Spiel gestartet wird (Battle.net, Faugus, Steam), ist gleich; solange es nicht läuft, ist der Stand höchstens eine Minute alt.
- Im Spiel: nichts; das Spiel schreibt die SavedVariables erst beim Ausloggen oder `/reload`.
- Nach dem Beenden: spätestens eine Minute später ist der Stand hochgeladen.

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

Dann im gefundenen `WTF` (der SSH-Schlüssel des Decks muss bei GitHub hinterlegt sein und ohne Passwortabfrage gehen, der Spielmodus kann keine zeigen):

```
mv Account Account.deck-alt
git clone git@github.com:<user>/wow-wtf.git Account
cd Account
git config user.name "Steam Deck" && git config user.email "<deine Mail>"
./wow-sync.sh install
```

## Regel beim Wechseln

Spiel beenden und eine Minute warten, bevor das Deck in den Standby geht oder am anderen Gerät gespielt wird: so lange braucht der Timer zum Hochladen.

## Probe

Auf dem PC eine ImprovedForever-Einstellung ändern, Spiel beenden, eine Minute warten, auf dem Deck starten: die Einstellung steht dort.

## Anzeige auf dem Deck

Das Decky-Plugin im Repo `wow-sync-decky/` neben dieser Datei zeigt im Schnellmenü Zustand, lokale Änderungen, nicht Hochgeladenes, letzte Prüfung, letztes Hoch- und Herunterladen und hat „Jetzt abgleichen“. Es liest `.git/wow-sync.status`, die `wow-sync.sh` bei jedem Lauf schreibt. Bauen und installieren: README dort.

## Wenn's schiefgeht

- Stand kommt nicht an: das Plugin oder `journalctl --user -u wow-sync` zeigt den Grund (Commit, Netz oder Konflikt), in einer Konsole in `WTF/Account` zeigt `./wow-sync.sh` ihn sofort.
- Konflikt (auf einem Gerät gespielt, bevor das andere hochgeladen hatte): in `WTF/Account` mit `git status` / `git log` entscheiden, welcher Stand bleibt; bis dahin gleicht der Timer nicht ab.
- Ältere Stände: `git log`, eine Datei zurückholen mit `git checkout <commit> -- <Datei>`.
- Das Repo wird groß (Preisdaten des Auktionshauses, bis Hearthmarket sie liefert): die alte Geschichte einmal zusammenfassen.
