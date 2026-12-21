# Decky Terminal für Claude Code

Fork von Decky Terminal (Alex4386/decky-terminal, BSD-3) nach `~/Projects/decky-terminal`, damit Claude Code im Spielmodus gut mit dem Pad läuft: Pfeiltasten funktionieren, bessere Optik, Tastenleiste fürs Pad.

### S-70 Klonen, Code lesen, Ursache der Pfeiltasten-Probleme finden

Kind: research
Depends on: none

- [ ] Repo liegt in ~/Projects/decky-terminal, Build läuft durch
- [ ] Ursache benannt, mit Stelle im Code (Datei:Zeile): Steam-Navigation fängt die Taste ab, xterm bekommt den Fokus nicht o. ä.
- [ ] Fix-Ansatz beschrieben

### S-71 UI-Varianten als Artefakt, Nutzer wählt

Kind: decision
Depends on: S-70

- [ ] Artefakt mit 2–3 Varianten: Optik, Schrift, Farben, Pad-Tastenleiste (Pfeile, Esc, Tab, Enter, Strg-C)
- [ ] Gewählte Variante samt Tastenbelegung festgehalten

### S-72 Pfeiltasten-Fix

Depends on: S-70

- [ ] Pfeiltasten wirken in Claude Code (Auswahlmenüs, Verlauf), vom Nutzer im Spielmodus geprüft

### S-73 Gewählte UI umsetzen

Depends on: S-71, S-72

- [ ] Optik und Tastenleiste wie gewählt, vom Nutzer im Spielmodus geprüft

## Definition of done

- [ ] `LICENSE` mit beiden Copyright-Zeilen unverändert
