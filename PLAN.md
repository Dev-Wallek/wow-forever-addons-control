# ForeverPad

Ein Addon für WoW Forever, das BaganatorGamepad ersetzt und jedes installierte Addon per Controller bedienbar und einstellbar macht. Basis ist Forevers eigene Controller-UI; jede Anbindung an ein anderes Addon ist optional.

Die fehlenden Begleiter-Pads in ImprovedForever_Immersion werden getrennt behoben, als Pull Request an ImprovedForever. Das passiert vor diesem Plan.

Forevers eigener Quellcode (Blizzard_Gamepad, FrameControlsManager, AddonList) liegt nicht auf diesem Rechner. Was der Plan über ihn sagt, stammt aus Kommentaren in ImprovedForever und BaganatorGamepad und gilt bis zur Messung im Spiel als Annahme. Der Spielclient ist deutsch; ForeverPad erkennt Rahmen nur am Namen, nie an Beschriftungen.

## Entscheidungen

- D-1: Name `ForeverPad`.
- D-2: Fensterwechsel nach dem Verfahren von ImprovedForever: ForeverPad ruft Forevers Fenster-Manager (`GamepadMode.FrameControlsManager`) nie auf, weder `FrameShown` noch `AddManagedFrame` noch Focus-Funktionen, weil das die Controller-Steuerung blockiert (Taint). Es beobachtet den Manager, fängt L2/R2 nur ab, solange ein ForeverPad-Fenster den Controller hat, und erkennt die Rückkehr an Fokuswechseln des Managers.
- D-3: L2/R2 ist immer Fensterwechsel. L1/R1 gehört dem Fenster (Tabs). ForeverPad belegt L1/R1 nie.
- D-4: Cursor: nachgebauter Cursor im Aussehen von Forevers Cursor (Atlas, Farbe, Größe, Animation vom echten abgelesen). Forevers echter Cursor ist tabu: `SmartNavigation:SelectButton` aus Addon-Code blockiert (S-3).
- D-5: Der Cursor ist ein allgemeiner Fenster-Navigator: Buttons, Checkboxen, Regler, Eingabefelder, Item-Plätze, in jedem Fenster. Baganator ist der erste Nutzer. Eingabefelder bekommen nur den Fokus, getippt wird mit der Steam-Tastatur.
- D-6: Baganator-Fenster im Wechsel: Taschen, Bank (mit Bank-Tabs), Gildenbank, jedes ein eigener Platz, sortiert nach Bildschirmposition.
- D-7: Eigener Code, kein Code aus ImprovedForever oder CF; nur das Prinzip "beobachten, nicht steuern" ist übernommen.
- D-8: Verträglichkeit: Tasten nur, solange ein ForeverPad-Fenster aktiv ist und kein Kampf läuft; nie Tasten zurückholen, die ein anderes Addon belegt. Solange sein Fenster aktiv ist, belegt ForeverPad seine Tasten mit Vorrang (Override-Binding mit Priorität), weil Forevers eigene Belegung sonst oben bleibt (S-3); beim Verlassen gibt es sie sofort frei.
- D-9: Befehlsliste automatisch aus vier Quellen, gruppiert nach Addon, Bibliotheks-Befehle ausgeblendet. Slash-Befehle: ForeverPad findet das Addon hinter einem `SLASH_*`-Eintrag mit `issecurevariable`; Befehle über AceConsole ordnet es über `LibStub("AceConsole-3.0").commands` zu, weil dort sonst das Addon mit der geladenen Bibliothekskopie erscheint. Einstellungsfenster des Spiels (`Settings`). Addon-Fach über das TOC-Feld `AddonCompartmentFunc` (das Addon-Fach selbst gibt es auf Forever womöglich nicht). Minikarten-Knöpfe über `LibDataBroker`, `OnClick` mit einem echten Anker-Rahmen. Reihenfolge beim Öffnen eines Addons: zuerst seine `AddonCompartmentFunc` (Baganator, SkillUpForever: ohne Blockade), dann seine Einstellungsseite über `securecallfunction(C_SettingsUtil.OpenSettingsPanel, id)` wie ForeverCore (nur bei Zahlen-ID; Seiten mit Text-ID wie Baganators öffnet ForeverPad nicht direkt), zuletzt `OnClick` des Minikarten-Knopfs: Spokens Knopf läuft über `Settings.OpenToCategory` und löst „Interface-Aktion fehlgeschlagen“ aus.
- D-10: Slash-Befehle laufen über einen geschützten Makro-Button, wie getippt.
- D-11: Keine Unterbefehl-Suche (kein Scanner, keine Hilfe-Auswertung). AceConfig-Addons öffnet die Liste direkt in ihrem AceConfig-Dialog; den bedient der Navigator (S-17).
- D-12: Die Befehlsliste schließt bei Kampfbeginn und öffnet nicht im Kampf, mit Hinweis. Das gilt auch für den Makro-Button, dessen Text und Belegung im Kampf gesperrt sind.
- D-13: Eigene Befehle: Name und Text über die Steam-Tastatur, "Als Vorlage" aus jedem Eintrag, mehrere Zeilen, für alle Charaktere gespeichert, eigene Gruppe "Eigene". Höchstens 255 Zeichen: Mehr führt der Makro-Button nicht aus (S-3).
- D-14: Die Befehlsliste öffnet über einen eigenen Eintrag in den Tastenbelegungen und über `/fp`.
- D-15: Die Liste hat in der Gruppe "Spiel" den Eintrag "Addons speichern und neu laden" (`C_AddOns.SaveAddOns()`, dann `ReloadUI()`). Er liegt über der offenen Addon-Liste, ohne sie zu schließen, und belegt keine Taste in ihrem Fenster.
- D-16: Muster statt Einzelfälle: Fenster mit Esc (`UISpecialFrames`), Einstellungsfenster des Spiels, AceConfig-Dialoge, Ausklapp- und Rechtsklick-Menüs.
- D-17: Jedes benutzte Addon bekommt einen Eintrag in einer Abdeckungstabelle; jede Lücke wird ein eigener Schritt.

## Phase 1: Grundlagen

### S-1 Repo und Addon-Gerüst

Legt das Git-Repo an und ein leeres Addon, das das Spiel lädt. Ohne Repo gibt es keine Commits für `/plan-step`.

- [x] `git init` im Projektordner; `.gitignore` schließt `wow_addons` und `BagProbe` aus
- [x] Ordner `ForeverPad/` mit `ForeverPad.toc` (Interface-Version aus `select(4, GetBuildInfo())`, im Spiel abgelesen; bis dahin die Liste aus BagProbe.toc), `## SavedVariables: ForeverPadDB` und `ForeverPad.lua`, das beim Login eine Zeile in den Chat schreibt
- [x] `CLAUDE.md` im Projekt mit den Prüfungen (`luajit -bl` für Syntax, Suche nach versehentlichen globalen Variablen), dem Hinweis, dass die Sandbox nicht in den AddOns-Ordner schreibt, und der Regel "Rahmen nur am Namen erkennen"
- [x] Du verlinkst `ForeverPad/` in den AddOns-Ordner (Befehl steht im Bericht des Schritts), startest das Spiel neu und siehst die Login-Zeile

Depends on: none
Refs: D-1

## Phase 2: Messen im Spiel

### S-2 Sonde: Tasten und Fokus pro Fenster

ForeverPad bekommt `/fp probe`. Die Sonde schreibt nach `ForeverPadDB.probe`, bei jedem Fokuswechsel des Managers: welches Fenster den Fokus hat, die Liste `shownFrames`, und welche Aktion auf L1, R1, L2 und R2 liegt (`GetBindingAction(key, true)`). Weil der Manager die Tasten auch über Rahmen-Handler lesen kann, protokolliert sie zusätzlich jeden Tastendruck des Pads (`OnGamePadButtonDown`) mit dem Rahmen, der ihn bekommt.

- [x] Du öffnest nacheinander: Händler, Charakter, Zauberbuch, Berufe, Weltkarte, Spielmenü, Addon-Liste, und drückst in jedem L1, R1, L2, R2
- [x] Zweiter Lauf: Spieltaschen (Baganator aus), Baganator-Taschen, Händler mit Baganator-Taschen, Charakter und Zauberbuch gleichzeitig offen; in der Addon-Liste den Cursor bis ganz nach unten
- [x] `/console exportInterfaceFiles code` im Chat bewirkt nichts; Forevers Quellcode bleibt unbekannt
- [x] Ergebnis als Tabelle in `docs/sonde.md`: Fenster, Fokus-Rahmen, `shownFrames`, Belegung und Empfänger von L1/R1/L2/R2
- [x] Die Tabelle beantwortet, ob Forevers Fenster L1/R1 für Tabs nutzen, ob eines L2/R2 selbst belegt, ob Baganator in `shownFrames` auftaucht und ob Forevers Cursor den Neu-laden-Knopf der Addon-Liste erreicht

Depends on: S-1
Kind: spike
Refs: D-2, D-3

### S-3 Taint-Experimente

Fragen, die nur das Spiel beantwortet. `/fp probe` bekommt dafür Unterbefehle, je einen pro Experiment. Jede Probe läuft einmal nach einem `/reload`; blockierte Aktionen schreibt ForeverPad über `ADDON_ACTION_BLOCKED` und `ADDON_ACTION_FORBIDDEN` ins eigene Log. Nur wenn ein Ergebnis unklar ist, läuft die Probe noch einmal.

- [x] Forevers echter Cursor auf dem Baganator-Fenster: öffnen, bedienen, schließen, danach ein Kampf; blockierte Aktionen ja oder nein
- [x] Einstellungsfenster (`Settings.OpenToCategory`), `AddonCompartmentFunc` und Minikarten-Knopf `OnClick` aus ForeverPad-Code geöffnet: blockiert danach Forevers Fensterwechsel oder Select (Fach: nein; Minikarten-Knopf von Spoken: ja; Einstellungsseite per Zahlen-ID: prüft S-11 im Spiel)
- [x] Unsichtbare Spieltasche aus einem `hooksecurefunc` auf `OpenBackpack` geschlossen (ein Hook auf `ToggleBackpack_Combined` feuert beim Radialmenü nicht), danach Esc und ein Kampf: blockierte Aktionen ja oder nein
- [x] A ohne Priorität per Override-Binding auf einen Baganator-Item-Button gelegt, solange das Fenster offen ist; die Sonde liest jeden Frame `GetBindingAction("PAD1", true)`: bleibt die Belegung, oder setzt Forever seine wieder darüber
- [x] `/fp probe addons`: `C_AddOns.SaveAddOns()` und `ReloadUI()` aus der Liste heraus bei offener Addon-Liste; die Änderung bleibt nach dem Neuladen erhalten
- [x] Makro-Button mit einem Text über 255 Zeichen: läuft er ganz (nein, nach 255 Zeichen ist Schluss)
- [x] Ergebnisse in `docs/sonde.md`

Depends on: S-1
Kind: spike
Refs: D-4, D-8, D-9, D-13, D-15

### S-4 Entscheidung nach den Messungen

- [x] Cursor: echt oder nachgebaut (D-4): nachgebaut
- [x] Wie A/X die Item-Buttons erreichen, falls Forever die Belegung überschreibt (D-8): Vorrang, solange ForeverPads Fenster aktiv ist
- [x] Wie ForeverPad Einstellungsfenster, Addon-Fach und Minikarten-Knöpfe öffnet, falls S-3 Blockaden zeigt (D-9): Fach, dann Einstellungsseite per Zahlen-ID, dann Minikarten-Knopf
- [x] Längengrenze für eigene Befehle (D-13): 255
- [x] Ob das Problem mit `ToggleBackpack_Combined` als Issue an Baganator geht: nein, das Radialmenü gibt es nur in Forever
- [x] Betroffene Entscheidungen oben aktualisiert

Depends on: S-2, S-3
Kind: decision
Refs: D-4, D-8, D-9, D-13, D-15

## Phase 3: Taschen öffnen

### S-5 Baganator über Forevers Radialmenü öffnen

Forevers Radialmenü ruft `ToggleBackpack_Combined` direkt auf; Baganator hängt sich dort nicht ein. Die Spieltaschen öffnen sich unsichtbar (Baganator hängt sie an einen versteckten Rahmen) und schlucken danach Esc. ForeverPad hängt sich nur ein, wenn Baganator geladen ist, ersetzt die Funktion nicht, schaltet über Baganators `ToggleAllBags` um (das einen zweiten Aufruf im selben Frame ignoriert) und schließt die unsichtbaren Spieltaschen, so wie S-3 es als sauber gemessen hat.

Neue Datei `Bags.lua`. Beim Login, nur mit geladenem Baganator: `hooksecurefunc("OpenBackpack")`. Der Hook schließt bei jedem Aufruf die unsichtbaren Spieltaschen (`ContainerFrameCombinedBags`, `ContainerFrame1-6`); damit gilt die Spieltasche für das Spiel immer als zu, und jedes „Taschen“ im Radialmenü läuft wieder über `OpenBackpack`, auch nach einem Öffnen beim Händler. Baganator schaltet er nur um, wenn `GamepadRadial` im Aufruf-Stack steht. Ein saubereres Signal gibt es nicht: das Radialmenü hält seine eigene Referenz, ein Hook auf `ToggleBackpack_Combined` feuert nicht, und Baganator selbst erkennt `OpenAllBags` auf dieselbe Weise im Stack. Andere Wege (Händler, `OpenAllBags`, Baganators eigene Aufrufe) schalten nicht um; käme doch ein zweiter Aufruf im selben Frame, ignoriert ihn Baganators `ToggleAllBags`. Die Sonde `bags` nutzt dieselbe Schließ-Funktion.

- [x] `Bags.lua` hängt sich nur bei geladenem Baganator ein (`C_AddOns.IsAddOnLoaded`) und ersetzt keine globale Funktion
- [x] Umschalten nur auf dem Weg über das Radialmenü, über Baganators `ToggleAllBags`
- [x] Unsichtbare Spieltaschen nach jedem `OpenBackpack` geschlossen
- [ ] Im Spiel: „Taschen“ im Radialmenü öffnet Baganators Taschen sichtbar, ein zweites Mal schließt sie
- [ ] Im Spiel: nach dem Öffnen über das Radialmenü schließt ein Esc die Taschen
- [ ] Im Spiel: Händler öffnet und schließt Baganator wie bisher; „Taschen“ im Radialmenü danach schaltet mit einem Druck um
- [ ] Im Spiel: keine `ADDON_ACTION_*`-Zeile im Log nach Radialmenü, Esc und einem Kampf

Depends on: S-2, S-3
Refs: D-8

## Phase 4: Fensterwechsel und Navigator

### S-6 Baganator-Fenster im L2/R2-Wechsel

Wartet auf die Entscheidung, ob ForeverPad ein Modul von ImprovedForever wird und dann dessen `IF.Focus` nutzt.

Depends on: S-4, S-5
Refs: D-2, D-3, D-6, D-7, D-8

### S-7 Allgemeiner Fenster-Navigator mit Baganator als erstem Fenster

Gibt seine Tasten bei Kampfbeginn ab (`PLAYER_REGEN_DISABLED`) und holt sie danach zurück, falls das Fenster noch offen ist.

Depends on: S-6
Refs: D-4, D-5, D-8

### S-8 Item-Aktionen in Baganator

Aufheben, benutzen oder anlegen, beim Händler verkaufen, im Kampf ohne Tasten. Dazu KeepOrSell: Items markieren (sonst nur per Modifier-Klick) und sein "? KoS"-Knopf im Baganator-Fenster. Die Belegung der Tasten wird beim Detaillieren entschieden.

Depends on: S-7
Refs: D-5, D-8

### S-9 BaganatorGamepad abgelöst

Du deaktivierst BaganatorGamepad; alles, was es konnte, geht mit ForeverPad.

Depends on: S-8
Kind: human

## Phase 5: Befehlsliste

### S-10 Einträge aus den vier Quellen sammeln

Nur Daten, noch kein Fenster. Neue Datei `Commands.lua` mit `FP.Commands()`: eine Liste von Gruppen, je Addon eine, benannt nach dem TOC-Feld `Title` ohne Farbcodes, sortiert nach Name. Jeder Eintrag hat eine Art (`slash`, `settings`, `compartment`, `ldb`) und was S-11 zum Ausführen braucht.

- Slash-Befehle: jeder Schlüssel in `SlashCmdList` mit allen `SLASH_<Schlüssel><n>`. Das Addon nennt `issecurevariable(SlashCmdList, Schlüssel)`; sichere Einträge sind Befehle des Spiels und fehlen. Befehle aus `LibStub("AceConsole-3.0").commands` ordnet ForeverPad anders zu, weil `issecurevariable` dort das Addon mit der geladenen Bibliothekskopie nennt: zuerst über den AceConfig-Namen (`AceConfigCmd-3.0:GetChatCommandOptions`), dann über den Befehl selbst, wenn er wie ein geladenes Addon heißt, dann über einen schon zugeordneten Befehl mit derselben Funktion (RareScanner: `/rarescanner` und `/rs`). Was so kein Addon findet, gilt als Bibliotheks-Befehl (Titans Ace3: `/ace3`, `/rl`, `/print`) und ist ausgeblendet.
- Einstellungsseiten: alle Kategorien aus `SettingsPanel`, deren Name ein Addon gesetzt hat (`issecurevariable(category, "name")`), mit Name und ID. Eine Text-ID (Baganator) ist als „nicht direkt öffnbar“ markiert (D-9).
- Addon-Fach: jedes geladene Addon mit TOC-Feld `AddonCompartmentFunc`, mit dem Namen der Funktion.
- LibDataBroker: jedes Objekt mit `OnClick`, dem Addon zugeordnet, wenn sein Name wie ein geladenes Addon heißt oder damit beginnt (`TitanUI` → Titan), sonst eine Gruppe mit seinem eigenen Namen.
- `/fp probe commands` schreibt alle Gruppen mit ihren Einträgen und die ausgeblendeten Befehle ins Log.

- [x] `FP.Commands()` sammelt Slash-Befehle, Einstellungsseiten, Addon-Fach und LibDataBroker, gruppiert nach TOC-Titel
- [x] AceConsole-Befehle über AceConfig-Name, Befehlsname und gleiche Funktion zugeordnet, der Rest ausgeblendet
- [x] Text-IDs als nicht direkt öffnbar markiert
- [x] `/fp probe commands` schreibt die Liste ins Log
- [ ] Im Spiel: du prüfst die Liste im Log: jedes installierte Addon mit Befehl, Einstellungsseite, Fach oder Minikarten-Knopf steht in seiner Gruppe, keine Bibliotheks-Befehle, keine Befehle des Spiels

Depends on: S-4
Refs: D-9

### S-11 Fenster der Befehlsliste und Ausführen

Depends on: S-10, S-7
Refs: D-10, D-12, D-14

### S-12 Eigene Befehle und Vorlagen

Depends on: S-11
Refs: D-13

### S-13 AceConfig-Dialoge aus der Liste öffnen

Für jedes Addon mit AceConfig-Optionen ein Eintrag, der `LibStub("AceConfigDialog-3.0"):Open(appName)` aufruft.

Depends on: S-11
Refs: D-11

### S-14 Addons speichern und neu laden

Depends on: S-11
Refs: D-15

## Phase 6: Muster

### S-15 Fenster mit Esc automatisch erkennen

Addon-Fenster aus `UISpecialFrames` kommen in den L2/R2-Wechsel und bekommen den Navigator.

Depends on: S-7
Refs: D-2, D-16

### S-16 Einstellungsfenster des Spiels

Depends on: S-15
Refs: D-16

### S-17 AceConfig-Dialoge

Depends on: S-15
Refs: D-11, D-16

### S-18 Ausklapp- und Rechtsklick-Menüs

Depends on: S-15
Refs: D-16

## Phase 7: Abdeckung je Addon

### S-19 Abdeckungstabelle

Für Auctionator, Baganator mit Syndicator, KeepOrSell, Leatrix Plus, RareScanner, SkillUpForever, SpeedyAutoLoot, Spoken mit allen Teilen, Titan mit allen Plugins, ForeverCore und ImprovedForever mit Modulen: was bedient werden muss, was schon geht, was fehlt. Jede Lücke wird ein neuer Schritt.

Depends on: S-18, S-14
Kind: research
Refs: D-17

## Phase 8: Verträglichkeit

### S-20 Tests mit ImprovedForever, dann Steam Deck

Zwei Kombinationen: nur ForeverPad, mit ImprovedForever. Wichtigster Fall: beim Händler mit ImprovedForevers Händler-Aufgaben-Panel. Danach ein Durchgang auf dem Steam Deck.

Depends on: S-19
Kind: human
Refs: D-8
