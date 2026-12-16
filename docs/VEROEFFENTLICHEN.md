# RaidLootDPS auf CurseForge

1. Im [Autorenportal](https://authors.curseforge.com/) das Projekt **RaidLootDPS** für World of Warcraft anlegen. WoW Forever 1.60.1, Sprache Deutsch. Als Kategorien bieten sich Loot und Tooltips an.
2. Als Logo `assets/logo.png` verwenden. Kurztext aus `docs/curseforge-summary.txt` und englische Beschreibung aus `docs/curseforge-description.md` einsetzen. [Quellcode](https://github.com/Koruyo/RaidLootDPS) und [Fehlermeldungen](https://github.com/Koruyo/RaidLootDPS/issues) verlinken. Für den eigenen Code ist keine freie Lizenz festgelegt. Empfehlung ist „All Rights Reserved“. Die MIT-Lizenz von WoWSims bleibt enthalten.
3. Für die erste manuelle Veröffentlichung das fertige Addon-ZIP als Release hochladen und den passenden Abschnitt aus CHANGELOG.md übernehmen. Keine GitHub-Quellarchive oder Dateien aus dem Spielordner verwenden. Dieselbe Version nur einmal hochladen.
4. Die numerische Projekt-ID als [Actions-Variable CURSE_PROJECT_ID](https://github.com/Koruyo/RaidLootDPS/settings/variables/actions) speichern. Den eigenen CurseForge-API-Schlüssel ausschließlich als [Actions-Secret CF_API_KEY](https://github.com/Koruyo/RaidLootDPS/settings/secrets/actions/new) eintragen.
5. Für neue Releases Version in RaidLootDPS.toc und README aktualisieren, CHANGELOG.md ergänzen und main pushen. Nur den passenden Tag vX.Y.Z pushen. Den [Release-Lauf](https://github.com/Koruyo/RaidLootDPS/actions/workflows/release.yml) und den Status im Autorenportal prüfen.

Ein manueller Workflow-Start testet nur das Paket. Ohne beide Einstellungen veröffentlicht ein Tag nur auf GitHub. Eine unvollständige Einrichtung stoppt den Lauf. Bei automatischer Veröffentlichung entfällt der manuelle Upload.
