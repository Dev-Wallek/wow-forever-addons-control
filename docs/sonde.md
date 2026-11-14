# Sonde

Alle Sonden schreiben nach `ForeverPadDB.probe`. Die Datei auf der Platte entsteht erst bei `/reload` oder Logout: `WTF/Account/<Konto>/SavedVariables/ForeverPad.lua` im Ordner `_forever_`. `/fp probe clear` leert das Log, `/fp` allein listet alle Sonden.

## S-2: Tasten und Fokus

1. `/fp probe clear`, dann `/fp probe start`.
2. Fenster nacheinander öffnen, in jedem L1, R1, L2 und R2 drücken.
3. `/fp probe stop`, dann `/reload`.

Das Log hat eine `state`-Zeile bei jeder Änderung von Fokus-Rahmen, `shownFrames` oder der Belegung von L1/R1/L2/R2, und eine `press`-Zeile bei jedem Tastendruck des Pads: Belegung der Taste, Element unter Forevers Cursor (`nav`) und alle sichtbaren Rahmen, die Pad-Tasten selbst annehmen (`receivers`).
