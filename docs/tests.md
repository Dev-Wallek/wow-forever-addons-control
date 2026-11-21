# Tests im Spiel

`/fp tests` öffnet ein Fenster mit dem nächsten offenen Test aus `ImprovedForever/plans/tests.md`, in der Reihenfolge von `next-tests.md`.

- **Start** beginnt einen Lauf: Die Prüfungen des Tests (`ForeverPad/TestChecks.lua`) laufen jede Sekunde, erfüllte bekommen einen Haken. Jede Blockade (`ADDON_ACTION_BLOCKED` / `FORBIDDEN`) wird mit Addon und Funktion festgehalten und macht einen Screenshot. Ist das Fenster zu, zeigt ein Band oben den laufenden Test.
- **Bestanden**, **Nicht bestanden**, **Überspringen** schließen den Lauf ab (mit Notiz, falls eingetragen) und gehen zum nächsten offenen Test; Bestanden und Nicht bestanden machen einen Screenshot. Ein Test mit vollständiger Selbstprüfung (z. B. 88) besteht von selbst.
- **Screenshot** jederzeit; das Fenster ist dabei kurz weg. Die Bilder liegen im Ordner `Screenshots` des Spiels, die Zeiten stehen im Ergebnis.
- Ein `/reload` beendet einen Lauf ohne Ergebnis; Tests, die ein `/reload` verlangen, danach mit Bestanden / Nicht bestanden abschließen.

Ergebnisse landen in `ForeverPadDB.tests` (auf der Platte erst nach `/reload` oder Logout). `luajit tools/test_results.lua` listet sie. Nach einer Änderung an `tests.md` oder `next-tests.md`: `python3 tools/tests_to_lua.py`, dann `/reload`.
