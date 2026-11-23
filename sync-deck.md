# Sync PC ↔ Steam Deck mit Syncthing

Ziel: Einstellungen und Daten der Addons (SavedVariables) und die Fremd-Addons sind auf beiden Geräten gleich. Das Spiel läuft nie auf beiden gleichzeitig.

## Was gesynct wird

- `WTF/Account/`: SavedVariables (Account und Charakter) und `AddOns.txt` je Charakter (welche Addons an sind).
- `Interface/AddOns/` ohne die git-Ordner (`ImprovedForever*`, `ForeverTestPad`): die kommen auf dem Deck per git.
- Nicht gesynct: `WTF/Config.wtf` (Grafik, Auflösung), `WTF/GamePadConfig_Default.json`, `WTF/gamecontrollerdb.txt`; sie liegen außerhalb von `WTF/Account/` und bleiben je Gerät.
- Tastenbelegungen und Makros laufen vermutlich schon über den Server (die `-cache`-Dateien in `WTF/Account/<Account>/`).

## 1. PC (CachyOS)

```
sudo pacman -S syncthing
systemctl --user enable --now syncthing
```

Oberfläche: `http://127.0.0.1:8384`.

## 2. Steam Deck (Desktop-Modus, Konsole)

Das System ist schreibgeschützt; als User-Dienst im Home-Ordner läuft Syncthing auch im Spielmodus.

1. Von github.com/syncthing/syncthing/releases `syncthing-linux-amd64-<Version>.tar.gz` laden und entpacken.
2. `mkdir -p ~/.local/bin ~/.config/systemd/user`, dann `syncthing` aus dem Archiv nach `~/.local/bin/` kopieren.
3. `etc/linux-systemd/user/syncthing.service` aus dem Archiv nach `~/.config/systemd/user/` kopieren, darin `ExecStart=/usr/bin/syncthing` durch `ExecStart=/home/deck/.local/bin/syncthing` ersetzen (der Rest der Zeile bleibt).
4. `systemctl --user daemon-reload && systemctl --user enable --now syncthing`

Oberfläche im Browser des Decks: `http://127.0.0.1:8384`.

WoW-Ordner auf dem Deck finden:

```
find ~ -maxdepth 12 -type d -path '*_forever_/WTF' 2>/dev/null
```

## 3. Geräte koppeln

Auf einem Gerät „Aktionen → ID anzeigen“, auf dem anderen „Gerät hinzufügen“ mit dieser ID; auf beiden bestätigen.

## 4. Vorher sichern

Auf beiden Geräten `WTF/Account` und `Interface/AddOns` als Kopie ablegen (z. B. als `.zip`).

## 5. Ordner „wow-wtf“

- Pfad PC: `…/drive_c/Program Files (x86)/World of Warcraft/_forever_/WTF/Account`, auf dem Deck der entsprechende.
- Gleiche Ordner-ID auf beiden Geräten (z. B. `wow-wtf`).
- Tab „Ignorierungsmuster“, auf beiden Geräten (die Muster syncen nicht mit):

  ```
  *.bak
  *.old
  ```

- Dateiversionierung: „Gestaffelt“, 30 Tage.
- Erster Abgleich, damit der aktuellere Stand gewinnt (meist der PC): auf dem PC Ordnertyp „Nur senden“, auf dem Deck „Nur empfangen“. Ist der Abgleich fertig, auf dem Deck „Lokale Änderungen zurücksetzen“, danach beide auf „Senden & Empfangen“.

## 6. Ordner „wow-addons“

- Pfad: `…/_forever_/Interface/AddOns` auf beiden Geräten, Ordner-ID z. B. `wow-addons`.
- Ignorierungsmuster, auf beiden Geräten:

  ```
  ImprovedForever*
  ForeverTestPad
  ```

  Kommt ein weiterer git-Ordner dazu, hier eintragen.
- Dateiversionierung und erster Abgleich wie in Schritt 5.

## 7. Regel beim Wechseln

Spiel beenden, warten bis Syncthing beide Ordner als „Aktuell“ zeigt, erst dann das Deck in den Standby schicken oder auf dem anderen Gerät starten. Das Spiel schreibt die SavedVariables beim Beenden komplett: wer zu früh wechselt, überschreibt den anderen Stand.

Auf dem Deck vor dem Spielen die git-Ordner aktualisieren (`git pull` in jedem), damit die Addon-Stände zusammenpassen.

## 8. Probe

Auf dem PC eine ImprovedForever-Einstellung ändern, Spiel beenden, warten bis „Aktuell“, auf dem Deck starten: die Einstellung steht dort.

## Wenn's schiefgeht

- Dateien `*.sync-conflict-*`: die Regel aus Schritt 7 wurde verletzt. Die neuere Datei behalten (Datum im Namen), die andere löschen.
- Ältere Stände liegen in `.stversions/` im jeweiligen Ordner.
