# WoW Forever: Controller-Arbeitsplatz

Arbeitsordner für Controller-Unterstützung in WoW Forever (WoW-Variante mit eigener Controller-UI). Jeder Unterordner mit eigenem `.git` ist ein eigenes Repo mit eigener `CLAUDE.md`:

- `ImprovedForever/`: Fork von ImprovedForever; die Funktionen entstehen dort als Module.
- `ForeverTestPad/`: Test-Addon (Sonden und Tests im Spiel), wird nicht ausgeliefert.
- `hearthmarket/`: Dienst, der die Auktionsdaten über die Blizzard-API sammelt (Plan `collector.md`).
- Pläne, Todos und Review-Befunde liegen versioniert in `ImprovedForever/plans/`, committet nur auf `test/all` (nie in Feature- oder PR-Branches); Pläne dieses Arbeitsordners in `plan/`.
- Die Tests im Spiel liegen in `ForeverTestPad/tests/` (`tests.md`, `next-tests.md`).
- `wow_addons` ist ein Link auf den AddOns-Ordner des Spiels: nur lesen, nie committen. Die installierten Addons dort sind Referenz für die echte API dieses Clients; Forevers UI-Quellcode liegt nicht auf dem Rechner, sondern auf GitHub (`Ketho/wow-ui-source-forever`).
- Die Sandbox schreibt nicht in den AddOns-Ordner. Der Nutzer verlinkt die Addon-Ordner von Hand dorthin.

## Plans

- order: ImprovedForever/plans/order.md
- log: ImprovedForever/plans/execution-log.md

## Regeln

- Das Pad hat keine Modifier-Taste (Shift/Strg): eine Zusatzfunktion am Pad bekommt eine Taste, die im jeweiligen Fenster sinnvoll und noch frei ist, nie `IsShiftKeyDown()`; Shift mit Maus und Tastatur bleibt erlaubt.
- Im Arbeitsbaum von `ImprovedForever/` nie einen anderen Branch auschecken: das Spiel lädt die Module per Link von dort, ein `/reload` in der Zwischenzeit lädt den falschen Stand. Arbeit an anderen Branches in einem Klon im Scratchpad, zurück per `git fetch`.
- Forevers Fenster-Manager `GamepadMode.FrameControlsManager` nie aufrufen (`FrameShown`, `AddManagedFrame`, `Focus*`, `ShowUIPanel` über ihn) und nie in seine Tabellen schreiben: das blockiert die Controller-Steuerung (Taint). Nur lesen (`shownFrames`, `focusedFrame`, `isUIFocused`) und `hooksecurefunc`/`HookScript`.
- Der Spielclient ist deutsch: Rahmen nur am Namen erkennen, nie an Beschriftungen.
- Vor einer Aussage, was ein Knopf im Spiel tut, die gespeicherten Belegungen und Einstellungen des Nutzers lesen (SavedVariables in `wow_addons/../../WTF/`), nicht nur Code-Kommentare oder Standardwerte.
- Code-Kommentare, Log-Zeilen und Texte im Spiel auf Englisch; Doku und Antworten an den Nutzer auf Deutsch.
- Vor Aussagen über Forevers Fenster und Fokus dessen UI-Quellcode lesen (GitHub `Ketho/wow-ui-source-forever`), nicht aus Retail-Wissen schließen.
- Ein Spielfenster, das unser sicherer Code direkt zeigt (`:Show()` über eine Frame-Ref), nimmt nie das Pad: Forevers Fenster-Manager übernimmt nur Fenster aus `ShowUIPanel` (ihr Knopf) und `FrameShown` (Quellcode; im Spiel prüft es Test 143).
- Vor jeder UI-Änderung mehrere Varianten als ASCII in der Antwort zeigen und die Wahl des Nutzers abwarten, erst dann Code schreiben; ein Artefakt nur, wenn der Nutzer es ausdrücklich freigibt.
- Bei jeder UI auf die Ränder achten: Inhalt mit gleichem Abstand innerhalb des Rahmens, kein Fenster über den Rand seines Elternfensters, nichts scheint durch, kein Text und kein Knopf auf einer Rahmenlinie, nichts überlappt (auch nicht mit Knöpfen des Elternfensters: beim Platzieren die Nachbarn in derselben Zeile prüfen); Höhe aus dem Inhalt berechnen und mit dem längsten Fall prüfen. Die UI hat hohen Qualitätsanspruch.
- Fixes, die in `test/all` schon gelöst sind, im Scratchpad-Klon je Branch mit `git apply -3` einspielen und dort gleich committen, kein `git stash` über Branches; Konflikte beim Merge nach `test/all` aus dem geprüften Arbeitsbaum übernehmen, Branch für Branch statt Octopus-Merge.
- Pushen nur auf Zuruf und nur mit dem nackten Aufruf `/home/wallek/Projects/wow_forever_addons_controler_support/push-all.sh`: die Ausnahme von der Sandbox gilt für genau diesen Befehl, eingebettet in andere läuft er in der Sandbox und ohne SSH.
