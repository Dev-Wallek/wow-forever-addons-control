# WoW Forever: Controller-Arbeitsplatz

Arbeitsordner für Controller-Unterstützung in WoW Forever (WoW-Variante mit eigener Controller-UI). Jeder Unterordner mit eigenem `.git` ist ein eigenes Repo mit eigener `CLAUDE.md`:

- `ImprovedForever/`: Fork von ImprovedForever; die Funktionen entstehen dort als Module.
- `ForeverTestPad/`: Test-Addon (Sonden und Tests im Spiel), wird nicht ausgeliefert.
- Pläne, Todos und Review-Befunde liegen in `ImprovedForever/plans/`, über `.git/info/exclude` von Git ausgeschlossen: nur lokal, in keinem Repo. Nur die Tests im Spiel liegen versioniert in `ForeverTestPad/tests/` (`tests.md`, `next-tests.md`).
- `wow_addons` ist ein Link auf den AddOns-Ordner des Spiels: nur lesen, nie committen. Die installierten Addons dort sind Referenz für die echte API dieses Clients; Blizzards Quellcode liegt nicht auf dem Rechner.
- Die Sandbox schreibt nicht in den AddOns-Ordner. Der Nutzer verlinkt die Addon-Ordner von Hand dorthin.

## Regeln

- Im Arbeitsbaum von `ImprovedForever/` nie einen anderen Branch auschecken: das Spiel lädt die Module per Link von dort, ein `/reload` in der Zwischenzeit lädt den falschen Stand. Arbeit an anderen Branches in einem Klon im Scratchpad, zurück per `git fetch`.
- Forevers Fenster-Manager `GamepadMode.FrameControlsManager` nie aufrufen (`FrameShown`, `AddManagedFrame`, `Focus*`, `ShowUIPanel` über ihn) und nie in seine Tabellen schreiben: das blockiert die Controller-Steuerung (Taint). Nur lesen (`shownFrames`, `focusedFrame`, `isUIFocused`) und `hooksecurefunc`/`HookScript`.
- Der Spielclient ist deutsch: Rahmen nur am Namen erkennen, nie an Beschriftungen.
- Vor einer Aussage, was ein Knopf im Spiel tut, die gespeicherten Belegungen und Einstellungen des Nutzers lesen (SavedVariables in `wow_addons/../../WTF/`), nicht nur Code-Kommentare oder Standardwerte.
- Code-Kommentare und Log-Zeilen auf Englisch, Doku und Chat-Ausgaben auf Deutsch.
