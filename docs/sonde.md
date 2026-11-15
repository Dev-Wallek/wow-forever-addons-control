# Sonde

Alle Sonden schreiben nach `ForeverPadDB.probe`. Die Datei auf der Platte entsteht erst bei `/reload` oder Logout: `WTF/Account/<Konto>/SavedVariables/ForeverPad.lua` im Ordner `_forever_`. `/fp probe clear` leert das Log, `/fp` allein listet alle Sonden. Blockierte Aktionen (`ADDON_ACTION_BLOCKED`, `ADDON_ACTION_FORBIDDEN`) landen immer im Log, mit dem Addon, dem das Spiel die Schuld gibt.

## S-2: Tasten und Fokus

1. `/fp probe clear`, dann `/fp probe start`.
2. Fenster öffnen, in jedem L1, R1, L2 und R2 drücken.
3. `/fp probe stop`, dann `/reload`.

Das Log hat eine `state`-Zeile bei jeder Änderung von Fokus-Rahmen, `shownFrames` oder der Belegung von L1/R1/L2/R2, und eine `press`-Zeile bei jedem Tastendruck des Pads: Belegung der Taste, Element unter Forevers Cursor (`nav`) und alle sichtbaren Rahmen, die Pad-Tasten selbst annehmen (`receivers`).

### Ergebnis, Lauf 1 (Client 1.60.1, Build 16001)

| Fenster | Fokus-Rahmen | L1/R1 | L2/R2 |
|---|---|---|---|
| Händler | `MerchantFrame` | `MerchantFrameTabIndicatorsLeft/RightTabButton` | Forevers allgemeine Belegung |
| Charakter | `CharacterFrame` | `CharacterFrameTabIndicatorsLeft/RightTabButton` | allgemein |
| Berufe | `ProfessionsFrame` | `ProfessionsFrameLeft/RightTabButton` | allgemein |
| Zauberbuch | `PlayerSpellsFrame` | allgemein | allgemein |
| Weltkarte | `WorldMapFrame` | leer | allgemein |
| Spielmenü | `GameMenuFrame` | leer | allgemein |
| Addon-Liste | `AddonList` | leer | allgemein |
| kein Fenster | – | allgemein oder leer | leer |

"Allgemein" heißt `CLICK InputFunctionBindingButton_<Taste>`, Forevers eigene Tastenfunktion.

- Fenster mit Tabs legen L1/R1 auf ihre Tab-Knöpfe. Kein Fenster belegt L2/R2 selbst. Das bestätigt D-3.
- `shownFrames` hatte immer genau ein Fenster, weil jedes allein offen war.
- In der Addon-Liste landet Forevers Cursor zuerst auf `AddonListCloseButton`.
- Bei einem R2-Druck im Händlerfenster nahm `GamepadPetActionFlyout` (Begleiter-Ausklappmenü) Pad-Tasten an.
- Offen: Baganator und Spieltaschen, mehrere Fenster gleichzeitig, Bank.

## S-3: Taint-Experimente

Je Experiment einmal:

1. `/reload`, damit kein Taint vom vorigen Experiment bleibt.
2. Experiment wie unten ausführen.
3. Danach L2/R2, A, Esc und einen kurzen Kampf ausprobieren.

Das Taint-Log des Spiels ist nicht nötig; blockierte Aktionen stehen im ForeverPad-Log.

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

`/fp probe frame <Name>` schreibt einen Rahmen und seine Eltern-Kette ins Log (sichtbar, Alpha, Ebene, Maus).

Ergebnisse gehen danach hier ein, je Experiment: blockiert ja oder nein, mit der Log-Zeile.
