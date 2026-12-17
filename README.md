# RaidLootDPS 0.26.0

<img src="assets/logo.png" width="100" alt="RaidLootDPS">

**BiS, Upgrades und Raidbeute für alle neun Klassen und ihre Spezialisierungen in WoW Forever.** Mit `/rld sims` öffnest du die erkannte Spezialisierung und kannst jedes Profil auswählen. Katze und Bär haben eigene Profile. Für Wiederherstellungsdruiden gibt es einen Guide und ein vereinfachtes Modell. Persönliche Set- und Skillungsvergleiche sind bisher auf Schamanen beschränkt.

[Download](https://github.com/Koruyo/RaidLootDPS/releases/latest) · [Änderungen](CHANGELOG.md) · [CurseForge einrichten](docs/VEROEFFENTLICHEN.md)

## Installation

Das ZIP aus den [GitHub Releases](https://github.com/Koruyo/RaidLootDPS/releases/latest) entpacken und den Ordner `RaidLootDPS` nach `_forever_/Interface/AddOns/` kopieren. Danach WoW neu starten oder bei einer Aktualisierung `/reload` eingeben.

Die 27 Referenzprofile aus WoWSims Forever 1.0.71 sind enthalten. Mit `/rld sims` öffnest du die Listen. Persönliche Neuberechnungen benötigen den separat installierten lokalen Simulationsdienst. Bei Updates einer solchen Installation vorhandene `*Results.lua` im Spielordner behalten.

## Welches BiS-Set gilt?

Die Raidprofile unter `/rld sims` vergleichen Schaden und Tanks an einem Boss, Heiler mit vier Heilzielen. Der Heildruide hat einen separaten Guide. Unter `/rld bis` gilt das ausgewählte Szenario des Schamanen. Für Verstärker zeigt der Waffen-Tooltip die Empfehlungen für Einzelziel und für zwei, drei und fünf Ziele. „Ref.“ kennzeichnet ein Vergleichsprofil mit abweichender Skillung.

## BiS nach Instanz

Öffne `/rld sims` und wähle unter „BiS-Set“ unten eine Quelle. `/rld barrow` führt direkt zu Barrow Deeps. Auch Hyjal und Onyxia stehen zur Auswahl.

- **Bestes getestetes Instanzset** zeigt die Teile der stärksten getesteten Kombination aus der gewählten Quelle. Dafür wurden die Kandidaten aus Einzeltauschen zu Sets kombiniert, kurz verglichen und die Finalisten mit 950 Durchläufen geprüft. Die Auswahl ist begrenzt. Es wurden nicht alle denkbaren Kombinationen simuliert.
- **Nur Teile des Gesamt-BiS** zeigt, was für das allgemeine Zielset in der gewählten Instanz zu holen ist.

Die Instanzsets verwenden die angegebene Referenzskillung und das Ausgangsset für Plätze ohne passenden Drop. Eine Zweihandwaffe belegt beide Hände. Die Leistungsangabe gilt für das ganze Set. Persönliche Filter wie PvP-Rang und Rüstungsklasse gelten in der separaten Schamanenansicht.

## Schmuck und Questbelohnungen

Unter `/rld schmuck` kannst du nach Namen, ID und Quelle suchen. Die Referenzwerte zeigen den Tausch auf Platz 1 und 2 getrennt. Ein Strich bedeutet, dass für den Platz kein Vergleich vorliegt. Die Werte sind Alternativen und dürfen nicht addiert werden. Bei Tanks ist eingesparter Schaden positiv. Die Tests umfassen Schmuck aus Phase 1, auch aus Quests, PvP und Dungeons. Berufsspezifische Geräte sind im erweiterten Vergleich ausgeschlossen. Nicht alle Spezialeffekte sind in WoWSims modelliert.

Mit dem lokalen Dienst zeigt „Mein Set“ für Schamanen den besten einzelnen Tausch je Schmuckstück beim gespeicherten Szenario. „Zur Referenz“ wechselt zum allgemeinen Vergleich.

Bei bekannten Questbelohnungen prüft das Addon den Questabschluss und den Bestand des aktuellen Charakters. Abgeschlossene Belohnungen ohne erfassten Besitz erscheinen grau, bleiben aber für den Vergleich sichtbar. Ein Stern bei „Bank“ bezeichnet gespeicherte Daten. Öffne bei unsicherem Bestand die Bank. Optional nutzt das Addon auch die Bank- und Postdaten von Syndicator. Ein abgeschlossener Auftrag sagt nichts über mögliche Ersatzhändler aus.

## Materialien für Verzauberungen

Unter `/rld ench` im Schamanenfenster zeigt „Nur Taschen“ alle Verzauberungen, für die du das Material dabeihast. „Inkl. Bank“ berücksichtigt zusätzlich deine Bank. Öffne sie einmal, um den Bestand zu speichern. Ein Stern markiert gespeicherte Mengen. „Mats fehlen“ zeigt bestätigte Fehlmengen. Fahre für die einzelnen Zutaten über die Zeile. Jede Zeile rechnet für eine Anwendung, auch wenn mehrere Rezepte dieselben Vorräte nutzen. „BiS pro Slot“ filtert die besten Verzauberungen, ohne sie durch schwächere Alternativen zu ersetzen.

Unter dem Gesamtpreis steht der Einkaufspreis für die noch fehlenden Mengen laut Auctionator. „Restkosten ↑“ zeigt die günstigsten zuerst, „Restkosten ↓“ die teuersten. Unbekannte Bestände und fehlende Preise stehen in beiden Fällen am Ende. Manuelle Gesamtpreise ändern die Restkosten nicht.

## Änderungen

Die Item-Tooltips unter `/rld sims` zeigen die Bewertung für die ausgewählte Spezialisierung und die BiS- und Upgrade-Zuordnungen aus den Raidprofilen.

## 0.23.1

Mit `/rld mana` öffnest du die Mana-Alternative 13/35/3. Verbesserter Geisterwolf und Waffen der Geister bleiben erhalten. Wähle oben die Zielanzahl und öffne „BiS für diese Skillung“. Im Profilmenü wechselt „Automatisch“ wieder auf deine gespeicherten Talente. Die Add-Szenarien setzen durchgehend aktive Gegner voraus. Die Set-Auswahl gewichtet drei und fünf Minuten gleich. Persönliche Vergleichswerte erfordern einen passenden lokalen Export.

Unter `/rld skill enh` zeigt das passende Einzelzielprofil die Empfehlung für drei und fünf Minuten. Der persönliche Vergleich gilt nur für die gespeicherten Items, Verzauberungen und Talente. Für andere Sets verwendet das Addon die passenden Ergebnisse des Simulationsdienstes.

Die Raid-Priorität nutzt die simulierten BiS-Sets. Bei einem BiS-Teil zeigt der Prozentwert den Vorteil gegenüber dem Startitem im selben Slot, während das restliche BiS-Set gleich bleibt. Andere Kandidaten werden direkt gegen das BiS-Set getestet. Nur bestätigte Vergleiche ab 0,3 % erscheinen in der Rangliste. BiS bleibt auch ohne messbaren Einzelgewinn sichtbar. Die Startset-Vergleiche unter `/rld sims` bleiben separat verfügbar.


## Neu in 0.23.0

- Der lokale Dienst schreibt jedes fertige Simulationsprofil in den Spielordner. Beim Login oder nach `/reload` übernimmt RaidLootDPS die Ergebnisse. Bis dahin bleibt die geladene Ansicht erhalten. „Alt“ bezeichnet den Stand vor dem Hotfix. Für den Wiederherstellungsdruiden gibt es Guide-Empfehlungen und ein getrenntes Modell.
- Der Tooltip nennt BiS-Spezialisierungen auch ohne positiven Einzeltausch. Für Tanks zählt weniger erlittener Schaden. Bei Tokens zählt pro Spezialisierung das beste Ergebnis. „Dein Raid“ bleibt ein eigener Vergleich mit ausgelesener Ausrüstung.
- Im Raid erscheint eine Zusammenfassung für alle Klassen. `/rld raidloot` schaltet sie um, `/rld bisloot` schaltet die normalen Beute-Popups um. Die Option „Nur BiS-Kandidaten“ blendet reine Upgrades aus. Mehrere Drops lassen sich nacheinander ansehen. Im Kampf wartet die Anzeige bis zum Kampfende.
- `/rld sims` zeigt alle Spezialisierungen, `/rld raid` die Raid-Prioritäten und `/rld bis` die BiS-Ansicht. Beim Schamanen bleiben individuelle Setvergleiche und Offspec-Meldungen erhalten. Die reguläre BiS-Liste nutzt neue passende Ergebnisse für einen Einzelboss bzw. vier Heilziele. Für andere Szenarien, abweichende feste Skillungen oder ausgeschlossene Ausrüstung bleiben die passenden Vergleichslisten erhalten.


## Neu in 0.22.0

- Unter `/rld gear` stehen die automatisch erkannten Hauptberufe mit ihren Fertigkeitsstufen. Beruf und Rang fließen für alle drei persönlichen Sets in WoWSims ein. Ein Wechsel wird beim nächsten Speichern durch WoW an den lokalen Dienst übergeben.
- Für das gnomische Kampfhuhn braucht der Charakter Ingenieurskunst 230. Ohne diese Voraussetzung verwendet der Verstärkervergleich das getestete Alternativset mit der Rune des Wachhauptmanns. Die BiS-Liste für 16/33/2 im Einzelzielprofil enthält die Variante mit 61 Trefferwertung. Der Filter nutzt bekannte Anforderungen an den Träger. Er sperrt keine Gegenstände allein aufgrund der Herstellung.
- Die neuen persönlichen Berechnungen verwenden WoWSims Forever 1.0.71. `/rld sims` markiert die Ergebnisse des vorigen Nachtlaufs, bis das jeweilige Profil neu berechnet ist. Feste Vergleichslisten und Raidreferenzen können noch ältere Werte enthalten.


## Neu in 0.21.0

- `/rld sims` zeigt den lokalen Nachtlauf mit Talentcodes, BiS-Kandidaten, Einzeltausch und Statgewichten für 27 Profile. Wiederherstellung beim Druiden bleibt eine Näherung. Ergebnisse werden nach `/reload` geladen. Ein frischer Nachtlauf braucht den lokalen Simulationsdienst.
- `/rld skill` zeigt beim Zweihand-Verstärker einen gewichteten Vergleich für 19 angenäherte Bossprofile über drei und fünf Minuten. Verbesserter Geisterwolf und Waffen der Geister sind gesetzt. Die Empfehlung gilt nur für die passende Ausrüstung und Talentkennung. Der Wechselcheck mit sechs festen Skillungen bewertet das einzelne gewählte Szenario über drei Minuten.
- `/rld gear` behält beim Verstärker das gespeicherte Zweihand-Set, wenn versehentlich ein Schildset zugeordnet wird. Die Schamanen-Sets lassen sich getrennt prüfen.
- Der Nachtlauf verwendet frei verfügbare Ausrüstung ohne persönlichen Ruf- oder Rangfilter. Die BiS-Ansicht im Addon berücksichtigt die eingestellten Filter. Unterschiede nahe null können Simulationsrauschen sein. Heilerwerte enthalten Überheilung, Tanks werden nach erlittenem Schaden bewertet.


Persönlicher Beutevergleich für einen Stufe-60-Orc mit Verstärker-, Elementar- und Heilungsprofil in WoW Forever 1.60.1. Den Ordner RaidLootDPS in Interface/AddOns legen und das Spiel neu starten.

- `/rld test` zeigt Wyr’raendor. Manuelle Vergleiche sind mit „Check“ markiert.
- `/rld` öffnet die letzten 40 erkannten Drops und Vergleiche der Sitzung. `/rld clear` leert sie.
- `/rld 278217` prüft eine ID. Auch Itemlinks funktionieren.
- **Raidlead** bereitet ein Flüstern vor, **Raid** einen Raidchat-Entwurf. Erst Enter im Chat sendet. Klick auf eine Zeile erlaubt Kopieren.
- `/rld skill` zeigt die Empfehlungen und Talentcodes für dein Gear.
- `/rld items` sortiert die Items nach DPS. `/rld bis` zeigt das BiS-Set. Über den Szenario-Button zwischen einem Ziel, Onyxia P1 und zwei, drei oder fünf Zielen wechseln.
- `/rld ench` vergleicht 229 Verzauberungen und Slot-Kombinationen auf dem Startgear gegen ein Ziel. Sortierung und Slot per Klick ändern. Klick auf einen Eintrag, Gesamtpreis in Gold eingeben und Enter drücken. Leer + Enter löscht die Preisvorgabe. Auctionator hat Vorrang vor gespeicherten Materialpreisen vom 15.12.2026. Trinkgeld und Verfügbarkeit sind nicht eingerechnet.
- Popup und Tooltip sind getrennt abschaltbar. Nur über Beutefenster, Würfeln oder Beutechat sichtbare Gegenstände können erfasst werden.

## Neu in 0.4.0

- `/rld raid` zeigt den Raidkatalog für alle Klassen. Ein Item, eine ID oder einen Boss eingeben und suchen. Klick auf eine Zeile vergleicht die Specs für dieses Item. Über „Spec“ lässt sich die Beute einer Spezialisierung anzeigen. `/rld raid 278217` öffnet ein Beispiel.
- Der Tooltip zeigt die drei größten bestätigten Gewinne ab 0,3 % je BiS-Referenzset. Die ausführliche Raidansicht nennt auch das Vergleichsitem.
- Die Rangliste nutzt WoWSims Forever v1.0.65 gegen ein Ziel über 180 ± 5 Sekunden. Für Tanks zählt weniger erlittener Schaden (DTPS), für Heiler Rohheilung inkl. Überheilung und für Schadensklassen die DPS. Die Werte entscheiden keine Lootvergabe. Der Wiederherstellungsdruide hat nur eine getrennte Näherung für Heilende Berührung, da seine Heilzauber in dieser Version unvollständig sind.
- Die persönliche Auswertung für den Orc-Schamanen (Stufe 60) verwendet für jede Rolle das zugeordnete oder zuletzt erkannte Set. Andere Klassen haben den Raidvergleich. Beim Schamanen wählt „Auto“ die aktuell erkannte oder zuletzt gesehene Skillung pro Rolle, andernfalls das jeweilige Referenzprofil. Die Talentvorschau verändert keine Punkte. Ein Profil kann für Verstärkung manuell gewählt werden.
- Im Tooltip bedeutet **Sim** ein passender vorberechneter Vergleich und **Profil-Sim** eine zum Gear passende Simulation mit anderen Talenten. **Schätzung** nutzt Statgewichte, Hit, Waffenschaden, Slot-Verzauberungen und gemessene Schwellen für Five Thunders und die drei Spiritcaller-Sets. Procs, spezielle Effekte und unbekannte Sets sind nur teilweise abgebildet. **Referenz** bezeichnet einen Rückfall auf die Ausgangsdaten, etwa bei ungeeigneter Nebenhand. Bei Zweihand wird die Referenz-Nebenhand für Elementar mit Bandalar’s Grasp und für Heilung mit Matron’s Call getestet.
- Das persönliche Loot-Ranking und die Verstärker-Talentberatung werden mit der Ausrüstung neu berechnet. BiS-Sets, Enchant-Rangliste und die allgemeine Raid-Priorität verwenden vorberechnete Vergleiche. Ein BiS-Teil muss kein sofortiges Upgrade sein. Die Hinweise im Chat nennen alle interessierten Rollen, auch beim Spielen einer anderen Spezialisierung.

## Lokale Simulation

Beim Ausrüstungswechsel reagiert die Schätzung im Spiel. Bei aktiviertem Auto-Sim schreibt WoW mit dem nächsten UI-Neuladen oder Ausloggen die Anforderung in RaidLootDPSDB. Der getrennte, lokal installierte Linux-Dienst liest ausschließlich die Anforderung in den SavedVariables dieses Addons, führt die Simulationen lokal aus und aktualisiert SimResults.lua. Nach der Desktopmeldung lädt ein weiteres `/reload` die neuen Daten. `/rld sync` zeigt den Stand im Speicher. Ohne den Dienst bleiben Schätzung und mitgelieferte Daten nutzbar.

Jeder Vergleich übernimmt die permanente Slotverzauberung. Bei einem Zweihänder entfällt die Nebenhand. Verglichen werden Item- und Enchant-IDs, Talentcode und Szenario. Zufallsattribute, besondere Skalierungsvarianten, tatsächliche Buffs, Bewegung und reale Bossphasen werden nicht live ausgelesen. Nur Onyxia P1 hat ein individuelles Skript. Die Mehrzielprofile beim Verstärker verwenden dauerhafte Adds. Kleine Unterschiede sind unsicher. Ein neuer direkter Upgrade-Hinweis beginnt beim ursprünglichen Einzelzielprofil bei 3 DPS, sonst bei 7 DPS oder 5 Roh-HPS.

## Ältere Versionen

## Neu in 0.20.0

- Unter **BiS** die Rolle und oben rechts das Szenario wählen. **Set und Talente** öffnet die passenden Änderungen und den Talentcode. Unter **Talente** wechselt das Rollenmenü direkt zwischen allen drei Spezialisierungen. Die Befehle `/rld skill ele` und `/rld skill heal` führen ebenfalls dorthin.
- Elementar vergleicht 1, 2, 3 und 5 Gegner sowie Onyxia P1. Heilung vergleicht Einzelheilung, vier Heilziele, einen 300-Sekunden-Kampf mit manasparender Rotation und vier Heilziele bei Onyxia. Die Standarddauer beträgt 180 Sekunden. Roh-HPS enthalten Überheilung. Simulierte Heilziele bilden keinen realen Schadensverlauf ab.
- Die BiS-Liste zeigt das stärkste getestete komplette Set innerhalb der gewählten Rüstungs- und PvP-Grenzen. Sie enthält die im Set verwendeten Verzauberungen. Die Zahl oben ist die Gesamtleistung im Modell. Die Spalte rechts bewertet nur den Einzeltausch mit der jeweils angegebenen Datenquelle. Ein Setbonus kann ein Teil trotz negativem Einzelwert interessant machen.
- WoWSims hat aus 463 Gegenständen, 100 Elementar- und 252 Heilungsskillungen Kandidaten verglichen. Die Suche prüft legale Verschiebungen eines Talentpunktes um ausgewählte Ausgangsskillungen, Einzeltausche, Waffenpaare, Setvarianten und ausgewählte Verzauberungen. Die engere Auswahl wird je Szenario erneut verglichen. Die Zahl der Kombinationen zählt unterschiedliche Finalisten aus Gear, Talenten und Verzauberungen. Für die veröffentlichten Sets liefen je 5.000 Durchgänge. Eine vollständige Suche über alle möglichen Kombinationen wäre erheblich größer.
- **Dein Set** vergleicht die Talente auf deiner gespeicherten Ausrüstung samt Verzauberungen. Der lokale Simulationsdienst prüft die Ausgangsskillung und die drei führenden Alternativen mit jeweils 5.000 Durchgängen. Ohne gespeicherte Skillung dient der WoWSims-Standard als Ausgangspunkt. Kleine Abstände können durch Zufall entstehen. Bei identischen Gegenständen für Elementar und Heilung erscheint ein Hinweis.
- Für aktualisierte persönliche Vergleiche unter **Ausrüstung** die Sets prüfen, **Simulation starten** und nach der Desktopmeldung **Ergebnisse laden**. Auch der normale Logout mit aktivierter Auto-Simulation stößt den Vergleich an. Die vorberechneten BiS-Listen sind ohne lokalen Dienst verfügbar.

## Neu in 0.19.0

- `/rld sync` oder **Ausrüstung → Fortschritt** zeigt den Stand pro Rolle. Nach dem Start öffnet sich die Ansicht automatisch. Die Balken berücksichtigen die Reihenfolge der Itemvergleiche. Sie schätzen die Dauer aus lokalen Messungen und früheren vollständigen Läufen je Profil und Zielanzahl.
- Das Addon liest die Zähler beim Laden ein und schreibt die Schätzung jede Sekunde fort. Nur geladene Ergebnisse zählen als 100 %. Wenn der Zeitansatz überschritten ist, bleibt der Status offen. Die laufende KDE-Anzeige des lokalen Dienstes zählt tatsächlich abgearbeitete Vergleiche. Cachetreffer benötigen keinen neuen Simulationslauf.
- Talent- und Wechselchecks sind eigene Aufgaben. Die Restzeiten der Itemvergleiche enthalten diese Zusatzaufgaben nicht. Vor „Ergebnisse laden“ auf die gemeinsame Desktop-Meldung warten.
- „BiS-Ref.“ markiert Ersatzprofile beim Verstärker. Der persönliche Einzeltausch kann eine andere Bewertung ergeben. Es erfolgt keine vollständige Neusuche aller möglichen Setkombinationen.

## Neu in 0.18.0

- Unter **Ausrüstung** (`/rld gear` oder `/rld sync`) zeigt jede Rolle ihren Stand. „Neu“ bedeutet geänderte Daten. „Gesendet“ bedeutet, dass der Auftrag beim letzten Laden vorlag. „Sim“ bedeutet, dass passende Simulationsergebnisse geladen sind. Einzelne Items ohne Simulationswert können weiterhin Schätzungen oder Referenzen anzeigen.
- Mit aktivierter Option **Auto-Sim lokal** werden beim normalen Ausloggen alle vollständigen Sets samt Verzauberungen und Talenten gespeichert. Der lokale WoWSims-Dienst verarbeitet neue Aufträge für Verstärker, Elementar und Heilung. Beim nächsten Login stehen bereits fertig berechnete Vergleiche automatisch zur Verfügung. Die Linux-Sitzung mit dem Dienst muss während der Berechnung weiterlaufen.
- Während des Spiels auf **Simulation starten** klicken. Die Oberfläche lädt neu und öffnet die Set-Ansicht wieder. Erst nach der gemeinsamen Desktop-Meldung **Ergebnisse laden** anklicken. Auch dieser Button lädt die Oberfläche neu. Beide Aktionen sind im Kampf gesperrt. Es gibt keinen erzwungenen Reload.
- Unveränderte Ergebnisse kommen aus dem lokalen Cache. Ein Fehler einer Rolle verhindert die anderen Vergleiche nicht. Aktive Schätzungen bleiben bis zum Laden der Simulation sichtbar, soweit Daten vorliegen.

## Neu in 0.17.0

- **Ausrüstung** zeigt mit `/rld gear` oder `/rld setwechsel` die drei Schamanenrollen nebeneinander. Die 17 relevanten Slots zeigen Icon, Name und Vergleich mit der gerade getragenen Ausrüstung. Grün bedeutet identisch, Gold abweichend, Grau ungeklärt. Mouseover öffnet den Tooltip mit Item-ID und Verzauberung. Strg + Linksklick öffnet die Anprobe.
- Die Dropdowns über den Spalten lesen vorhandene WoW-Ausrüstungssets. Automatisch wird ein eindeutig passender Rollenname wie Enhancer, Elementar oder Heal verwendet. Andere Namen oder mehrere mögliche Sets kannst du direkt wählen. Die Zuordnung wird je Charakter über die Set-ID gespeichert. Die Auswahl wechselt keine Gegenstände im Spiel.
- Vollständige WoW-Sets haben bei der Berechnung Vorrang. „Letztes getragenes Set“ schaltet zur bisherigen Erkennung zurück. Ignorierte oder unbekannte Slots können eine vollständige Simulation verhindern. In diesem Fall zeigt die Spalte eine Vorschau und die Berechnung verwendet ein gespeichertes Set oder Referenzdaten. Unbekannte Verzauberungen zählen als 0 und sind mit ? gekennzeichnet. Set einmal anlegen, um die Daten zu aktualisieren. Bei geändertem Simulationsauftrag mit `/reload` übertragen und nach der Fertigmeldung erneut laden.

## Neu in 0.16.0

- Verstärker, Elementar und Heilung speichern je Charakter ihr letztes erkanntes vollständiges Set inklusive Verzauberungen. Die zuletzt erkannte Talentverteilung wird getrennt nach Rolle gespeichert. Vergleiche, Schätzungen, Tooltip, Chatentwurf und Simulationsaufträge verwenden das passende Set. „Referenz“ bedeutet, dass für diese Rolle noch ein eigenes Set fehlt oder nur Referenzwerte verfügbar sind.
- Die Zuordnung nutzt Übereinstimmungen mit bekannten Sets, Ausrüstungswerte, Waffe und aktive Talente. Ein Schild allein entscheidet die Rolle nicht. Unvollständige oder der lokalen Datenbank unbekannte Sets ersetzen keine gespeicherten Daten. Bei ähnlichen Mischsets kann die Erkennung irren.
- Unter `/rld options` stehen die manuellen Zuweisungen. Die drei Schaltflächen ordnen das aktuell getragene Set manuell zu. Alternativ funktionieren `/rld gear enh`, `/rld gear ele` und `/rld gear heal`. Die Zuordnung ändert keine ausgerüsteten Gegenstände.
- `/rld skill` verwendet das letzte Verstärker-Set, auch während du heilst. Der Wechselcheck nutzt das Zweihand-Set des Verstärkers. Bei geänderten Daten mit `/reload` an den lokalen Dienst übertragen und nach der Fertigmeldung erneut laden. Beim Aktualisieren die lokalen Dateien mit der Endung Results.lua erhalten.

## Neu in 0.15.0

- `/rld skill` und `/rld build` vergleichen deine aktive Verstärker-Skillung auf deiner angelegten Ausrüstung mit zwei Empfehlungen. Beide haben 1/1 Waffen der Geister. Mit Wolf bedeutet 2/2 Verbesserter Geisterwolf, ohne Wolf 0/2. Für die Bedrohungsreduktion keinen Felsbeißer verwenden. Die Simulation nutzt Windzorn. Die Schaltflächen wechseln zwischen Empfehlungen. Rot zeigt entfernte, Grün neue Punkte. Die Talentbäume zeigen die Zielränge.
- Der lokale Dienst prüft 114 Varianten mit einem festen Verstärker-Kern und variiert unter anderem Gezeitenfokus, Nachklang und Verbesserter Sturmschlag. Eine passende aktive Skillung kann zusätzlich teilnehmen. Pro Variante laufen 420 Iterationen. Die besten drei je Gruppe und die aktive Skillung werden mit 6.000 Iterationen verglichen. Kleine Differenzen können Simulationsrauschen sein. Keine vollständige Suche über alle Talentbäume.
- Bei geändertem Gear, Enchants, aktiven Talenten oder anderer Zielanzahl mit `/reload` übertragen, nach der Benachrichtigung erneut `/reload`. Erfordert den lokalen Dienst, automatische Simulation, Stufe 60, Orc, bekannte Verstärker-Talente und bekannte Gegenstände. Die Auswahl des Vergleichsprofils ändert die aktive Grundlage der Empfehlung nicht. `/rld builds` öffnet historische Referenzprofile, auch solche ohne Bedrohungsreduktion. Der Zweihand-Wechselcheck priorisiert Waffen der Geister.
- Suche mit mehreren Wörtern, Itemlink oder ID für Drops, BiS, Katalog, Verzauberungen, AoE und PvP. Direktaufrufe wie `/rld pvp r14 destroyer` und `/rld bis Kopf` übernehmen die Suche. BiS nach Besitz filtern und die Bank für aktuelle Bestände öffnen. Die PvP-Ansicht bewahrt die vorherige Rolle. Der manuelle Enchant-Preis bleibt nur für eine sichtbare Auswahl editierbar.

## Neu in 0.14.0

- Unter `/rld pvp` zeigt die Kopfzeile das geschätzte Ranglimit, die bis zum Limit verfügbaren RP und den nächsten Reset. „Frühester Kauf“ sortiert nach Kaufzeitpunkt. Das Datum mit ~ in der Zeile ist eine Schätzung bei durchgehendem Spielen samt Warteschlangen. Der Tooltip trennt die Rangfreigabe vom möglichen Kauf. „Jetzt“ bezieht sich auf die erfassten PvP-Voraussetzungen. Bei unbekannten Kosten bleibt der Kaufzeitpunkt offen.
- Das Addon verteilt die benötigten RP über die Wochen. Überschüsse am Limit verfallen im Modell. Während erzwungener Pausen können Ehre und Marken gesammelt werden. Die Farmstunden enthalten keine Wartezeit auf den Reset. Die Schätzung setzt Stufe 60 und die erste Saison voraus. Sie berücksichtigt keine künftigen Hotfixes, Questboni oder Wartungszeiten.
- Die [Ranggrenzen und der EU-Versatz](https://wowhonor.com/guides/pvp-ranks/) sind eine Prognose nach Spielerdaten vom Dezember 2026. Der Client liefert nach Möglichkeit die Zeit bis zum nächsten Reset. Ohne diese Angabe gelten angenäherte Resetzeiten, ohne Regionsangabe EU. Die Projektion setzt R11 ab 9. Dezember in Europa und ab 15. Dezember in Nordamerika an.
- `/rld cap` zeigt die Einstellung. Wenn das tatsächliche Wochenlimit abweicht, setzt z. B. `/rld cap 11` das Limit der laufenden Woche auf Rang 11. Die folgenden Grenzen rücken bei jedem Reset weiter. `/rld cap auto` setzt den Kalender zurück. Den persönlichen Rangfilter für BiS ändert das nicht.

## Neu in 0.13.0

- Unter `/rld pvp` stehen die verbleibenden Schlachtfelder (BG) und Stunden pro Gegenstand. Im Tooltip findest du Spielzeit, Warteschlange und die vorgeschlagenen Schlachtfelder. Sortiere nach Zeit, Partien oder DPS pro Stunde.
- Zuerst werden die nötigen Marken eingeplant, danach fehlende Rangpunkte und Ehre nach geschätztem Ertrag pro Minute. Gleichzeitige Gewinne zählen mit. Bei Ruf zählt nur das zugehörige Schlachtfeld. Jedes Item wird einzeln berechnet. „Teil“ kennzeichnet unvollständige Angaben. Quests, Zeit zwischen Partien und Einkäufe für andere Items sind nicht eingerechnet.
- Die Startwerte sind Rechenannahmen. AB, WSG und DI starten mit 20 + 5 Minuten, 300 Ehre, 62,5 RP und 2 Marken, AV mit 30 + 5 Minuten, 400 Ehre, 0 RP und 2 Marken. Ruf pro Partie für AB, WSG, DI und AV jeweils 200, 100, 200 und 400. Siehe [Rangpunkte](https://wowhonor.com/guides/pvp-ranks/) und [Marken](https://wowhonor.com/guides/marks-of-honor/).
- Bis zu zehn abgeschlossene Partien je Schlachtfeld werden lokal berücksichtigt. Die Startwerte zählen wie zwei Partien. Erfasst werden verfügbare Differenzen zwischen Betreten und Ende sowie gemeldete Wartezeiten. Fehlende Messwerte behalten die Schätzung. Späte Belohnungen, laufenden Spielen beitreten und ein Reload während der Partie können das Ergebnis beeinflussen.
- `/rld bg AB` zeigt die Werte. `/rld bg AB 20 5 300 62.5 2 200` setzt Minuten, Wartezeit, Ehre, RP, Marken und Ruf pro Spiel manuell. `/rld bg AB auto` aktiviert wieder die eigenen Messungen. Für andere Schlachtfelder AB durch AV, WSG oder DI ersetzen.

## Neu in 0.12.0

- `/rld pvp` oder `/rld farm` zeigt fehlende PvP-Teile mit positivem Einzelgewinn oder einem Platz im Zielset. Für die Planung gelten auch künftig erreichbare Ränge und Rufstufen. Die persönliche BiS-Grenze bleibt unverändert.
- Filtere nach Schlachtfeld oder Ehre. Sortiere nach DPS, Restaufwand oder DPS je 1.000 fehlendem Ruf bzw. fehlender Ehre. Die Kennzahlen betrachten ein Teil und eine Ressource auf einmal. Rangpunkte (RP) bestimmen den Rang, Ehre und Marken den Kauf. Grundteile und Siegel reduzieren den Restpreis. Öffne die Bank für einen aktuellen Bestand.
- Ruf bis zur benötigten Stufe steht beim Item, Ruf bis ehrfürchtig beim gewählten Schlachtfeld. Unbekannte Preise und fehlende Clientdaten erscheinen als ?. [Ränge](https://wowhonor.com/guides/pvp-ranks/) und [Händlerpreise](https://wowfdb.com/pvp/rewards/honor-gear/) sind hinterlegt.
- 13 zusätzliche Belohnungen der Dunkelspeerinseln für beide Skillungen mit Waffen der Geister. Kleine DPS-Differenzen können im Simulationsrauschen liegen.

## Neu in 0.11.2

- In `/rld bis` beim Verstärker oder in `/rld aoe` unter PvP „Auto · Rang und Ruf“ wählen. Ohne gespeicherte manuelle Grenze ist die Automatik aktiv. Der Tooltip der Schaltfläche zeigt Ehrenrang und Ruf für Alteractal, Kriegshymnenschlucht, Arathibecken und Dunkelspeerinseln.
- Die Automatik verwendet die Daten des eingeloggten Horde-Charakters. Für Rufbelohnungen gilt die nötige Rufstufe, für Rangbelohnungen der aktuelle Ehrenrang. Nicht verfügbare Werte erscheinen als unbekannt. Betroffene Gegenstände werden bis zum nächsten erfolgreichen Auslesen ausgelassen. Bereits getragene Ausrüstung bleibt Grundlage des DPS-Vergleichs. Währung, Marken und Händlerangebot werden nicht geprüft.
- Neue Ruf- und Ehrendaten aktualisieren die BiS- und AoE-Listen, den Wechselcheck und die Beutehinweise. Die manuellen Ranggrenzen und „PvP aus“ bleiben verfügbar.

## Neu in 0.11.1

- Unter `/rld bis` beim Verstärker oder `/rld aoe` die PvP-Auswahl öffnen. Sie gilt für alle Verstärkerprofile dieses Charakters. Standardmäßig ist bis Rang 14 alles zugelassen. „PvP aus“ schließt auch Schlachtfeld-Rufbelohnungen und bereits getragene PvP-Teile aus dem Zielset aus. „PvP nur rangfrei“ erlaubt Belohnungen ohne Rangvoraussetzung. Bei den Stufen 1 bis 14 kommen Gegenstände bis zum gewählten Ehrenrang hinzu.
- Die Liste verwendet vollständige simulierte Sets. Vier der 60 Zielsets enthalten aktuell eine Schlachtfeld-Rufbelohnung. Ohne PvP kommen vier alternative WoWSims-Finalisten zum Einsatz. Es gibt derzeit kein Zielset mit einem rangpflichtigen Teil. Der Rang begrenzt auch Wechselwege wie den mit dem Rang-14-Zweihänder und die automatischen Beutehinweise. Die tatsächliche Ausrüstung zählt beim DPS-Vergleich weiterhin. Der Katalog bleibt vollständig.
- Die Begrenzung ist manuell. Sie prüft weder den aktuellen Ehrenrang noch Ruf, Währung oder Händlerangebot. Grundlage für die Premier-Aufwertungen und Rangbelohnungen ist die [Forever-Ehrenübersicht](https://wowfdb.com/pvp/rewards/honor-gear/). Die Zuordnung älterer Ehrengegenstände ist nicht im Spiel bestätigt.

## Neu in 0.11.0

- Unter `/rld build` stehen 16/32/3 und 19/32/0 mit 2/2 verbessertem Geisterwolf und Waffen der Geister („Wolf + W.“). Für 19/32/0 wechseln drei Punkte aus Gezeitenfokus in Nachklingen (+2) und Trial by Fire (+1). Im Profilmenü bezeichnet „19/32/0 Wolf + Waffen“ die neue Variante. „19/32/0 ohne Fokus“ bleibt der ältere Vergleich ohne Waffen der Geister.
- `/rld wechsel` prüft beide Richtungen mit identischer Ausrüstung und Verzauberung. Der Vergleich mit Waffen der Geister gilt bei einer der beiden aktiven Skillungen, bei Auswahl eines der zwei neuen Profile oder beim ursprünglichen 12/36/3 im Automatikmodus. Die Anzeige nennt das Talentpaar. Bei höchstens 3 DPS Abstand wird kein Wechsel empfohlen. 50 bzw. 80 Hit sind Ziele der BiS-Suche. Für den Wechsel entscheidet der simulierte Schaden. Ein Wechsel wird nie automatisch ausgeführt.
- Der lokale Dienst verwendet separate Ergebnisse für die beiden Talentpaare. Für neue Ausrüstung mit aktivem Auto-Sim einmal /reload, nach der Desktopmeldung erneut /reload. Die eingebauten Vergleiche gelten für das Startgear, die gelisteten BiS-Sets und ausgewählte Wechselwege. Die Beutehinweise und die Bankprüfung nutzen die jeweils passende Richtung. Die Bank zum Aktualisieren einmal öffnen.
- Zehn neue BiS-Listen für 19/32/0 mit Waffen der Geister. Simuliert mit Stufe 60, Orc und Zweihänder. Vorauswahl anhand von Einzelwechseln, Statgewichten, Hit, Setboni und Tragebeschränkungen. WoWSims-Finalisten mit 6.000 Iterationen. Die Listen geben die besten getesteten Sets an. Knappe Unterschiede können im Bereich der Simulationsstreuung liegen.
- Über `/rld items` und die Quelle „PvP“ sind 102 zusätzliche Kandidaten für beide Varianten verfügbar, darunter sechs Zweihandwaffen aus Ehrenbelohnungen und dem Alteractal. Die PvP-Auswahl umfasst ausgewählte Horde-Gegenstände aus der WoWSims-Datenbank. Rang, aktuelles Händlerangebot und Ruf werden nicht ausgelesen. Rang 14 für den Premier High Warlord’s Destroyer laut https://www.wowhead.com/forever/item=272682/premier-high-warlords-destroyer . Der zusätzliche PvP-Weg im Wechselcheck gilt für das exportierte Startgear.
- Die DPS-Werte gelten für PvE. Einzelsimulationen nutzen 480 Iterationen, ausgewählte Spitzenkandidaten 6.000. Die Verzauberungen bleiben am jeweiligen Platz. Der Wechselcheck nutzt eigene Zufallsstarts und 6.500 Iterationen für das Startgear, daher kleine Abweichungen zur Talentansicht.

## Neu in 0.10.0

- Unter `/rld bis` im Profilmenü „16/32/3 Wolf + Waffen“ wählen oder bei aktiver Skillung auf „Automatisch“ lassen. Auch über `/rld build` und „BiS für diese Skillung“ erreichbar. Die zehn neuen Listen umfassen Einzelziel, Onyxia P1 und 2, 3 oder 5 Ziele mit allen Rüstungstypen oder ausschließlich schwerer Rüstung auf acht Plätzen. Die AoE-Sammelliste, Beutehinweise und Tooltips folgen dem gewählten Profil. Die Enchantliste nutzt weiterhin die ausgewiesene Wolf-Referenz.
- „Statgewichte“ zeigt die DPS je Punkt für dieses Szenario auf dem exportierten Startgear. Gemessen mit 2.400 Iterationen pro Variante. Hit getrennt für 40 bis 50 und 50 bis 60. Andere Gewichte nutzen Änderungen um 20 bis 60 Punkte und sind Näherungen. Auf anderem Gear können sie abweichen.
- Der Katalog enthält 70 zusätzliche Kandidaten aus Handwerk, Quests, Ruf, Dungeons und Handel. Für 16/32/3 wurden diese in allen fünf Szenarien gegenüber dem Startgear simuliert. Die Suche umfasst ausgewählte Forever-Quests für die Horde in Mount Hyjal, Blackmaw Hold und The Shaper’s Terrace, passende epische Handwerksstücke auf Gegenstandsstufe 65, Watchers-Ringe und weitere Ringe. Quellen gemäß lokaler WoWSims-Datenbank. Bereits abgegebene Quests und Ruf werden nicht ausgelesen.
- Die Suche kombiniert Einzelsimulationen und Statgewichte per dynamischer Programmierung. Sie berücksichtigt mindestens 50 Hit, ausgewählte Setboni, Zweihänder, alternative Questbelohnungen und gemeinsame Ringbeschränkungen. WoWSims prüfte 593 verschiedene Kombinationen aus Set und Szenario in 897 Läufen inklusive Wiederholungen, davon 33 Finalisten mit je 6.000 Iterationen. Verglichen wurde mit den Verzauberungen des Startgears. Angezeigt wird das stärkste getestete Set. Modellvorauswahl, Streuung und fehlende Items können das Ergebnis beeinflussen. Eine Einzelsimulation aller Kombinationen ist rechnerisch nicht praktikabel.

## Neu in 0.9.1

- Das separate AoE-Popup meldet fehlende Zusatzteile des unter `/rld aoe` gewählten Verstärker-Sets (standardmäßig drei Ziele), auch bei einem DPS-Verlust gegen ein Ziel. Ein Klick öffnet die passende Seite. Bei einem gleichzeitigen Wechselhinweis gibt es dafür eine eigene Taste. Ausrüstung, Taschen und der letzte Bankstand zählen. Öffne die Bank einmal zum Einlesen. Bei Tokens zählt der eingelöste Gegenstand. Unter Optionen lässt sich das Popup abschalten.
- `/rld build` zeigt 16/32/3 mit 2/2 verbessertem Geisterwolf, Waffen der Geister und 3/5 Gezeitenfokus. Gegenüber 17/31/3 mit Wolf geht ein Punkt aus Trial by Fire in Waffen der Geister. Die fünf Vergleiche nutzen das exportierte Startgear mit 50 Hit und 6.000 WoWSims-Durchläufe je Variante und Szenario. Bei aktiver 16/32/3-Skillung pausieren die Wechselhinweise. Seit 0.10.0 hat 16/32/3 eigene BiS-Listen.

## Neu in 0.9.0

- Unter **Bosse** (`/rld bosse`) gibt es Empfehlungen für Verstärker zu den 13 Begegnungen in Hyjal Summit, den fünf Bossen aus dem Barrow-Deeps-Katalog, Onyxia und Trash. Ein Klick öffnet die BiS-Liste und setzt Rolle und Szenario für die weiteren Vergleiche. Die Zielzahlen sind Empfehlungen nach der Nahkampfsituation. Die Simulationen verwenden feste Zielzahlen und bilden die einzelnen Kampfphasen nicht nach.
- **AoE-Set** (`/rld aoe`) zeigt alle zusätzlichen Gegenstände für zwei, drei oder fünf Ziele gegenüber der Einzelziel-Liste desselben Profils und Rüstungsfilters. Die Auswahl startet mit drei Zielen und wird gespeichert. Aus der BiS-Ansicht führt „Zusatzteile“ direkt zum Vergleich für die gewählte Zielzahl. Gemeinsame Ringe und Schmuckstücke zählen auch bei vertauschten Plätzen als vorhanden.
- „Nur fehlende anzeigen“ berücksichtigt angelegte Gegenstände, Taschen und den bekannten persönlichen Bankbestand. Die Bank zum Aktualisieren einmal öffnen. Bei der DPS-Spalte zählt der Einzeltausch gegen das aktuell getragene Gear. Ein einzelnes Teil kann DPS kosten und trotzdem zum AoE-Set gehören. Der Verstärker-Tooltip nennt die passenden Zielzahlen.
- Hintergrund zur Einordnung der Kämpfe geben die Guides für [Hyjal Summit](https://forevermeta.me/en/guides/wow-forever-hyjal-summit-raid-guide), [Council of Thorns](https://mobalytics.gg/wow-forever/raids/council-of-thorns-boss-guide) und [Barrow Deeps](https://www.wowforever.info/dungeons-raids/the-barrow-deeps).

## Neu in 0.8.1

- „DPS-Gewinn“ oder „HPS-Gewinn“ in der Tabelle anklicken, um die Reihenfolge umzudrehen. Im Wechselcheck sortiert „DPS-Gewinn je Weg“ nach dem Unterschied zwischen den zwei Skillungen auf demselben Set. Das obere Menü sortiert die Einzelitems.

- Der Wechselcheck folgt der aktiven Talentverteilung. Bei 19/32/0 ist das Ziel 17/31/3 mit Geisterwolf und 50 Hit. Bei 17/31/3 ist es 19/32/0 mit Geisterwolf und 80 Hit. Die Profilvorschau verändert diese Richtung nicht.
- „Set bereit“ bedeutet, dass die benötigten Teile vorhanden sind. Erst nach dem Anlegen empfiehlt das Addon den Wechsel mit dem aktuellen Gear. Es meldet einen Vorteil über 3 DPS auf demselben Set. Beide Skillungen behalten 2/2 Geisterwolf. Ein Klick öffnet den Vergleich. Die Skillung wird im Spiel manuell geändert.
- Die lokale Simulation prüft eine Auswahl von bis zu vier Tauschen, auch wenn sie Hit durch andere Werte ersetzen. Für neue Kombinationen wie bisher per /reload exportieren und nach der Desktopmeldung neu laden.

## Neu in 0.8.0

- „Popup bei komplettem Wechselset“ meldet eine verfügbare, simulierte Kombination mit mehr als 3 DPS Vorteil für die andere Wolf-Skillung. Es berücksichtigt angelegte Teile, Taschen und die persönliche Bank. Einmal die Bank öffnen, damit ihr Bestand für diesen Charakter gespeichert wird. Der gespeicherte Bestand kann bis zum nächsten Bankbesuch veralten. Das Popup wartet im Kampf und öffnet per Klick den passenden Weg. Es gelten die simulierten Slot-Verzauberungen. Der Wechselcheck nutzt die hinterlegten Wege unabhängig vom BiS-Rüstungsfilter.
- BiS für Zweihand-Verstärker bietet „Alle Rüstungen“ und „Nur schwere Rüstung“. Die Auswahl gilt für die acht Rüstungsplätze außer Rücken und wirkt auch auf die BiS-Bewertung im Tooltip. Hals, Rücken, Ringe, Schmuck, Waffe und Totem bleiben frei.
- Vier Talentprofile, fünf Szenarien und zwei Rüstungsvarianten ergeben 40 Listen. Im Pool lagen 38 Stoff-, 51 Leder- und 60 schwere Rüstungsteile zusätzlich zur Startausrüstung. Ein Modell kombiniert die einzeln simulierten Wechsel unter Berücksichtigung von Hit, ausgewählten Setboni und Ausrüstungsbeschränkungen. WoWSims prüfte eine Auswahl ganzer Sets in 315 Vorläufen und 80 Finaldurchläufen mit jeweils 3.500 Iterationen im Finale. Eine vollständige WoWSims-Simulation jeder möglichen Kombination war nicht praktikabel. Die Werte sind die besten getesteten Kandidaten je Variante.
- Sortiermenüs in Drops, BiS, Katalog, Wechselcheck und Raid. DPS im Wechselcheck beziehen sich bei der Sortierung auf einzelne Tausche. Die Empfehlung vergleicht den gesamten Weg. Getrennte AH-Preise (Auctionator) und Händlerwerte, unbekannte Preise am Ende. Enchants unterstützt unter anderem Materialpreis, DPS sowie DPS pro Gold.

## Neu in 0.7.1

Unter Optionen ist „Extra-Popup für Wechselitems“ standardmäßig aktiv. Es meldet erkannte Drops aus den simulierten Wechselwegen auch bei DPS-Verlust, unabhängig von Rollenfiltern und „Nur BiS-Kandidaten“. „Popup aktiv“ bleibt der Hauptschalter. Im Kampf wartet die Meldung bis zum Kampfende. Ein Klick öffnet den passenden Weg. Die DPS im Popup vergleichen beide Skillungen auf dem vollständigen Weg.

## Neu in 0.7.0

- `/rld wechsel` vergleicht 17/31/3 mit 19/32/0, beide mit 2/2 Geisterwolf. „Empfohlene Talente“ öffnet die Änderungen. Die Empfehlung bezieht sich auf das gewählte Szenario und diese beiden Skillungen. Bis einschließlich 3 DPS Abstand gilt der Vergleich als unentschieden.
- Die Zeilen unter einem Weg gehören zusammen. Sie setzen die Verzauberungen der bisherigen Slots voraus. Unter 80 Hit kann ein Wechsel bereits DPS bringen. Ein grüner Hit-Wert zeigt das erreichte Ziel ohne Gezeitenfokus an. Die Taschenprüfung berücksichtigt seit 0.8.0 die persönliche Bank. Tokens zuerst einlösen.
- Für den lokalen Dienst auf diesem Rechner muss „Auto-Sim lokal“ aktiv sein. Die Berechnung erfordert einen Stufe-60-Orc mit Zweihänder. Bekannte Kombinationen erscheinen direkt. Sonst mit `/reload` exportieren und nach der Desktopmeldung erneut laden. Der Dienst testet eine Auswahl von bis zu vier Tauschen mit zusätzlichem Hit. Weitere Wege sind möglich.

## Neu in 0.6.1

Unter Talente wählt „BiS für diese Skillung“ das angezeigte Profil für den Vergleich aus. „Automatisch“ im Profilmenü folgt wieder der erkannten Verstärkerskillung. Die vier Profile haben je fünf vorausberechnete BiS-Vergleiche. Katalog, Tooltip und BiS verwenden dieselbe Auswahl. Bei eigenen Varianten dient ein Set mit ausreichender Zweihand-Trefferwertung als Referenz.

Mit 19/32/0 und 2/2 Geisterwolf erreichen alle fünf Sets mindestens 80 Hit. Die drei Einzelziel-Finalisten wurden je 30.000 Mal simuliert. Sie liegen weniger als 1 DPS auseinander. Die Sets setzen die Verzauberungen des Exports voraus. Einzelne Tausche können das Hit-Ziel verfehlen. Die DPS in der Kopfzeile gilt für das vollständige Set, die Zeilen vergleichen jeweils einen Tausch. Die Enchant-Liste verwendet für 19/32/0 weiterhin die Wolf-Referenz mit 3/5 Gezeitenfokus.

## Neu in 0.6.0

- Die Seitenleiste öffnet Drops, Katalog, BiS, Raid-Priorität, Enchants, Talente und Optionen. Im Katalog nach Namen, ID, Slot oder Boss suchen. Eine Itemzeile auswählen, um zu teilen oder den Raidvergleich zu öffnen.
- Tooltips zeigen die ausgewählte Rolle zuerst. Die Raidansicht bündelt Items nach dem größten relativen Gewinn. Ein Klick zeigt die Rangfolge für dieses Item.
- Enchants bietet BiS pro Slot und die komplette Liste mit Abstand zum Bestwert. Verglichen wird die DPS auf der Startausrüstung gegen ein Ziel. Bei Gleichstand wird für die Übersicht der günstigste bekannte Preis bevorzugt.
- Unter Talente gibt es eine dritte Vorschau mit 2/2 Geisterwolf und 0/5 Gezeitenfokus (19/32/0). Die Vorschau verändert weder die aktive Skillung noch die Profilwahl. Für den Zweihandvergleich sind dann 80 statt 50 Trefferwertung nötig. 5/5 Waffe des Mahlstroms gibt dauerhaft 9 % Zaubertrefferchance.
- „80 Hit“ zeigt beim Darüberfahren ein Beispiel mit Blackmaw Chopper, Kindred Bands und Dreadspun Legwraps. Diese drei Wechsel bringen zusammen 30 zusätzliche Trefferwertung gegenüber dem Export. Die Simulation mit 6.000 Durchläufen je Variante erreicht damit 1.007,7 DPS ohne Gezeitenfokus und 989,7 mit 3/5. Auf dem Startgear sind es 940,2 und 969,9 DPS.

## Neu in 0.2.0

- `/rld build` zeigt den Wechsel zu 17/31/3 mit zwei Punkten in Verbesserter Geisterwolf. Über die Schaltflächen oben zwischen mit und ohne Wolf wechseln. „Talentbäume“ zeigt die Zielränge aller drei Bäume. Die Farben vergleichen sie mit den erkannten Talenten, ersatzweise mit dem Export. Die Vorschau verteilt keine Punkte und erzwingt kein Lootprofil.
- Oben in den Beutelisten zwischen automatisch erkanntem Profil, 12/36/3, 17/31/3 ohne Wolf und 17/31/3 mit Wolf wechseln. Jedes hat eigene Drop- und Enchant-Vergleiche.  Der direkte Profilvergleich auf Startgear nutzt 6.000 Kämpfe je Szenario. Die Wolf-Variante tauscht gegenüber der Variante ohne Wolf je einen Punkt Spirit Weapons und Improved Stormstrike gegen zwei Punkte Improved Ghost Wolf.
- `/rld ele` und `/rld heal` öffnen die Offspec-Listen. Die früheren Referenzwerte bleiben als Rückfall für die Standardszenarien verfügbar. Die Buttons wechseln auch im Beutefenster das Profil für den Chatentwurf. Popup bei Upgrade oder Zielteil für mindestens eine Rolle. Seit 0.20.0 hat jede Rolle eine eigene Szenarioauswahl.
- Gold bedeutet BiS-Kandidat. „BiS + Upgrade“ schlägt die Referenz sofort, „BiS · sammeln“ ist für die Kombination gedacht. Grün steht für direkte Upgrades. Grau bedeutet, dass der Gegenstand für diese Rolle in dieser Simulation klar schlechter abschneidet. Blau bedeutet knappe Differenz oder fehlende Daten. Das gilt pro Rolle und Szenario. Die Markierungen sind keine Anweisung zum automatischen Passen.
- Die ursprüngliche Referenz für Elementar nutzt den WoWSims-Standardbuild mit einem Boss. Heilung nutzt die Riptide-Skillung, Kettenheilung und vier zusätzliche Gruppenmitglieder über 180 Sekunden. Roh-HPS schließen Überheilung ein. Beide Vergleiche starten mit den exportierten Gegenständen ohne permanente Verzauberungen, nicht mit einem individuellen Offspec-Set. Nebenhände werden gegenüber einer leeren Nebenhand mit der jeweiligen Zielwaffe getestet. Die Schwellwerte sind 7 DPS für Elementar und 5 HPS für Heilung. Für die Kombinationen wurden zusätzliche Waffenpaare und Setvarianten simuliert. Die BiS-Sets sind keine Garantie für das globale Optimum.

## Neu in 0.3.0

- Linksklick auf den Minimap-Button öffnet oder schließt die Beute. Umschalt + Linksklick öffnet den Katalog, Rechtsklick die Optionen. Ziehen verschiebt den Button. LibDBIcon und LibDataBroker werden genutzt, falls vorhanden.
- Einstellungen im Reiter Optionen, über `/rld options` und unter WoW → Optionen → AddOns → RaidLootDPS. Eigene Schalter für die drei Rollen und Benachrichtigungen nur für BiS-Kandidaten. Größe, Position, Fixierung, Minimap-Button und letzte Rolle werden pro Charakter gespeichert. `/rld minimap` schaltet den Button um. `/rld reset` stellt Größe, Position und Minimap-Button wieder her und lässt Preise unverändert.
- `/rld katalog` zeigt den Beutekatalog. Slot, Raid und Boss oben auswählen. Die Bewertung lässt sich per Menü auswählen. „Brauchbar“ zeigt BiS und direkte Upgrades der ausgewählten Rolle. „Für eine Rolle brauchbar“ berücksichtigt alle drei. „Alle Filter“ setzt die Filter zurück. Die 225 zugeordneten Items sind standardmäßig sichtbar. Sechs unbestätigte Varianten sind gesondert unter „Theorie“ zu finden.
- `/rld enh`, `/rld ele` und `/rld heal` wählen die Rolle aus. `/rld hilfe` zeigt die Kurzbefehle.

## 0.5.0 · Raidmitglieder und LFL

- Bei Raidmitgliedern auf Stufe 60 liest das Addon verfügbare Ausrüstung über die LFL-Schnittstelle. Es inspiziert außerhalb von Kampf und PvP automatisch, sofern kein manuelles Inspect-Fenster offen ist. LFL ist optional. Es werden keine eigenen Nachrichten an Gilde oder Raid gesendet.
- `/rld scan` zeigt Gearquelle, Alter und Talente. `/rld scan refresh` fordert einen neuen Durchlauf an. `/rld scan on`, `/rld scan off` und `/rld scan lfl` steuern die Erfassung. LFL-Daten ohne Talentinfo, veraltete Informationen über fünf Minuten und nicht verbundene Spieler werden nicht einsortiert. Für Feral muss die Gruppenrolle Tank oder Schaden gesetzt sein. Heildruiden haben keine vergleichbare Spielersimulation.
- `/rld raid 278217` öffnet die BiS-Referenzsets. Über „Raidspieler“ lässt sich der gesonderte Vergleich mit dem Raid aufrufen.
- Für bis zu zwölf zuletzt betrachtete oder erkannte Raiditems übergibt das Addon bei /reload oder Ausloggen numerische Profile mit vollständigen Talentcodes an den separat installierten lokalen Dienst. Dieser verwendet 850 Kämpfe je Vergleich und die Standardrotation der erkannten Spezialisierung. Im Export stehen keine Spielernamen oder GUIDs. Nach der Desktopmeldung /reload und erneute Inspektion abwarten. Nur Ergebnisse für ein identisches Profil werden übernommen. Ausrüstung, Talente und Verzauberungen können den Rang ändern. Tankwerte messen nur Schadensreduktion und Heilwerte schließen Überheilung ein.

## 0.5.1 · Gegenstandsvorschau

In Drops, BiS, Katalog und Raidübersicht zeigt der Mauszeiger den WoW-Gegenstandstooltip mit den RaidLootDPS-Vergleichen. Strg + Linksklick auf eine Itemzeile öffnet die Anprobe für sichtbare Ausrüstung. Bei Tokens in der persönlichen Liste gilt die Belohnung der gewählten Rolle. Das normale Anklicken und die Chatbuttons bleiben unverändert.

## Quellen

Die Referenzwerte stammen aus [WoWSims Forever](https://github.com/wowsims/forever) ([MIT-Lizenz](WoWSims-LICENSE.txt)). Für Wiederherstellungsdruiden gibt es zusätzlich den [Guide von wowtbc.gg](https://wowtbc.gg/warcraftforever/bis-list/restoration-druid/).

### Setwechsel

„DPS-Gewinn“ bewertet persönliche Einzelitems ohne Abzug für einen verlorenen Setbonus. Das gilt auch für Sortierung, Einstufung und Beutenachrichten. „Sofort“ im Tooltip zeigt die tatsächliche Änderung beim direkten Tausch. Ein ≈ kennzeichnet eine geschätzte Korrektur. Neue Boni zählen weiterhin. Bei Heilung ist „Langfristig HPS“ separat wählbar.

Über die Sortierung „Setwechsel anzeigen“ oder `/rld setwechsel` siehst du gemeinsam simulierte Wechsel für dein gespeichertes Schamanenprofil. Die lokale Simulation testet ausgewählte Partner und größere Kombinationen der besten Slot-Kandidaten. Sie übernimmt die Verzauberungen pro Slot. Der Gesamtgewinn gilt gegenüber dem Ausgangsset. Die Einzelwerte lassen sich nicht addieren. Ergebnisse erfordern den aktualisierten lokalen Simulator und ein passendes Gear-, Talent-, Berufs- und Kampfprofil.

Für Verstärker mit 16/33/2 vergleicht `/rld t1` die vollständigen Einzelzielsets mit zwei, vier und fünf T1-Teilen. Die obere Zahl gilt für den mechanischen Referenzboss, die untere für einen Elementar. Ein Stern markiert Varianten mit unbestätigten Token-Drops. Im BiS-Set bilden Schultern und Stiefel das T1-Paar. Bei den persönlichen Wechseln kann sich ein anderes Paar lohnen. „T1-Wechsel“ und „Reihenfolge“ erscheinen nur mit passenden lokalen Simulationsergebnissen.
