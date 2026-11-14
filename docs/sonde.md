# Sonde

Alle Sonden schreiben nach `ForeverPadDB.probe`. Die Datei auf der Platte entsteht erst bei `/reload` oder Logout: `WTF/Account/<Konto>/SavedVariables/ForeverPad.lua` im Ordner `_forever_`. `/fp probe clear` leert das Log, `/fp` allein listet alle Sonden.

## S-2: Tasten und Fokus

1. `/fp probe clear`, dann `/fp probe start`.
2. Fenster nacheinander öffnen, in jedem L1, R1, L2 und R2 drücken.
3. `/fp probe stop`, dann `/reload`.

Das Log hat eine `state`-Zeile bei jeder Änderung von Fokus-Rahmen, `shownFrames` oder der Belegung von L1/R1/L2/R2, und eine `press`-Zeile bei jedem Tastendruck des Pads: Belegung der Taste, Element unter Forevers Cursor (`nav`) und alle sichtbaren Rahmen, die Pad-Tasten selbst annehmen (`receivers`).

## S-3: Taint-Experimente

Jedes Experiment allein, ohne laufende S-2-Sonde, und dreimal so:

1. `/console taintLog 1`, dann `/reload` (das Taint-Log beginnt bei jedem `/reload` neu).
2. Experiment wie unten ausführen, danach Forevers Fensterwechsel (L2/R2), Select (A), Esc und einen Kampf ausprobieren; blockierte Aktionen notieren.
3. `/console taintLog 0`, `/reload`. Danach `Logs/taint.log` im Ordner `_forever_` sichern, bevor der nächste Durchgang es überschreibt.

| Befehl | Vorher | Was es tut |
|---|---|---|
| `/fp probe cursor` | Baganator-Taschen offen | Setzt Forevers echten Cursor über `SmartNavigation:SelectButton` auf das erste Item. Danach Fenster bedienen, schließen, Kampf. |
| `/fp probe settings [Name]` | – | `Settings.OpenToCategory` für eine AceConfig-App (Vorgabe `RareScanner`) oder eine Kategorie-ID. Das Log nennt alle bekannten AceConfig-Namen. |
| `/fp probe compartment [Addon]` | – | Ruft die `AddonCompartmentFunc` des Addons auf (Vorgabe `Baganator`; auch `RareScanner`, `SkillUpForever`, `Leatrix_Plus`). |
| `/fp probe ldb [Name]` | – | Ruft `OnClick` des LibDataBroker-Starters auf, mit seinem Minikarten-Knopf als Anker, sonst einem Rahmen von ForeverPad. Ohne Name listet das Log alle Starter. |
| `/fp probe bags` | Baganator an | Schaltet um: Nach jedem `ToggleBackpack_Combined` (Radialmenü „Taschen“) schließt ForeverPad die unsichtbaren Spieltaschen. Danach Esc und Kampf. |
| `/fp probe pad1` | Baganator-Taschen offen | Legt A für 10 Sekunden ohne Priorität auf einen Knopf von ForeverPad und liest jeden Frame, was auf A liegt. In der Zeit A im Baganator-Fenster drücken. |
| `/fp probe addons` | – | Zeigt oben den Knopf „FP: Speichern + neu laden“. Addon-Liste öffnen, ein Addon umschalten, Knopf anklicken. Nach dem Neuladen steht im Log, ob sich ein Zustand geändert hat (`changed={}` heißt: alles gespeichert). Die Änderung danach wieder zurückstellen. |
| `/fp probe macro` | – | Zeigt den Knopf „FP: Makro“ mit 30 `/run`-Zeilen, zusammen über 1700 Zeichen. Anklicken; jede gelaufene Zeile steht im Log. Fragt das Spiel, ob Skripte erlaubt sind, mit Ja bestätigen. |

Ergebnisse gehen danach hier ein, je Experiment: blockiert ja oder nein, mit der Taint-Zeile.
