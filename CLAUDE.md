# ForeverPad

Sonden-Addon für WoW Forever (WoW-Variante mit eigener Controller-UI): misst im Spiel, was Controller-Code dort darf (Fokus, Tasten, Taint). Die eigentlichen Funktionen (Baganator und alle installierten Addons per Controller) entstehen als Module in einem Fork von ImprovedForever; Plan und Entscheidungen liegen dort. Dieses Addon wird nicht ausgeliefert.

## Aufbau

- `ForeverPad/` ist das Addon: `ForeverPad.toc`, `ForeverPad.lua` (SavedVariables `ForeverPadDB`, Chat-Ausgabe, Log, `/fp`), `Probe.lua` (Sonden, nur per `/fp probe <name>`). Taschen über das Radialmenü und die Befehlsliste liegen in ImprovedForevers Modulen Baganator und Addons.
- `docs/sonde.md`: wie die Sonden laufen und wohin ihre Ergebnisse gehen.
- Test-Fenster `/fp tests` (`ForeverPad/Tests.lua`, Prüfungen in `TestChecks.lua`): `docs/tests.md`. `ForeverPad/TestData.lua` erzeugt `python3 tools/tests_to_lua.py` aus `ImprovedForever/plans/tests.md`, nie von Hand ändern; Ergebnisse liest `luajit tools/test_results.lua`. Nach jeder Änderung an `tests.md` den Generator laufen lassen.
- `wow_addons` ist ein Link auf den AddOns-Ordner des Spiels: nur lesen, nie committen. Die installierten Addons dort (Baganator, BaganatorGamepad, KeepOrSell, Titan …) sind Referenz für die echte API dieses Clients; Blizzards Quellcode liegt nicht auf dem Rechner.
- Die Sandbox schreibt nicht in den AddOns-Ordner. Der Nutzer verlinkt `ForeverPad/` einmal von Hand dorthin.

## Regeln

- Im Arbeitsbaum von `ImprovedForever/` nie einen anderen Branch auschecken: das Spiel lädt die Module per Link von dort, ein `/reload` in der Zwischenzeit lädt den falschen Stand. Arbeit an anderen Branches in einem Klon im Scratchpad, zurück per `git fetch`.

- Forevers Fenster-Manager `GamepadMode.FrameControlsManager` nie aufrufen (`FrameShown`, `AddManagedFrame`, `Focus*`, `ShowUIPanel` über ihn) und nie in seine Tabellen schreiben: das blockiert die Controller-Steuerung (Taint). Nur lesen (`shownFrames`, `focusedFrame`, `isUIFocused`) und `hooksecurefunc`/`HookScript`.
- Code, der tainten kann, läuft nur auf eine Handlung des Nutzers (Befehl, Tastendruck, ein per `hooksecurefunc` beobachteter Aufruf des Spiels), nie beim Laden; Hooks dürfen beim Login gesetzt werden. Was davon im Spiel blockiert, steht in `docs/sonde.md`.
- Der Spielclient ist deutsch: Rahmen nur am Namen erkennen, nie an Beschriftungen.
- Code-Kommentare und Log-Zeilen auf Englisch, Doku und Chat-Ausgaben auf Deutsch.

## Prüfungen

- Syntax: `luajit -bl <datei>`.
- Versehentliche globale Variablen: `luajit -bl <datei> | grep -oE 'G[GS]ET.*"[A-Za-z_0-9]+"'`; jede `GSET` außer `ForeverPadDB` und `SLASH_*`/`SlashCmdList` ist ein Fehler, jede `GGET` muss eine Spiel-API sein.
- Logs im Spiel: `FP.Log` schreibt nach `ForeverPadDB.probe`; auf der Platte erst nach `/reload` oder Logout, in `WTF/Account/<Konto>/SavedVariables/ForeverPad.lua`.
