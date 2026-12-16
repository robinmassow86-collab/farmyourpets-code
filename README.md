# Farm Your Pets

Farmspiel in Godot 4 (2D, Top-Down).

## Spielen (Windows)

Den neuesten `FarmYourPets-Setup.exe` aus den [Releases](https://github.com/robinmassow86-collab/farmyourpets-releases/releases/latest) herunterladen und installieren.
Danach aktualisiert sich das Spiel beim Start automatisch, sobald eine neue Version veröffentlicht wurde.

## Steuerung

- WASD / Pfeiltasten: laufen, Shift: rennen
- E / Leertaste: Feld vor dem Bauern bearbeiten (pflügen → säen → gießen → ernten)
- 1 bis 8: Samen wählen (7 Gemüsesorten und Pet-Ei)
- B: gewählte Samen kaufen
- C: Credits anzeigen

## Pets

Pet-Eier werden wie Pflanzen angebaut. Geerntet ergeben sie ein Tier, das selbstständig hilft:
Ente = gießt, Huhn und Schaf = säen aus, Schwein = erntet, Kuh = erntet doppelt (aber langsam).

## Credits

Alle verwendeten Assets und ihre Künstler stehen in [CREDITS.md](CREDITS.md).

## Wie Updates entstehen

Jeder Push auf `main` startet GitHub Actions (`.github/workflows/release.yml`):
Godot-Export → Inno-Setup-Installer → neues GitHub-Release `v0.1.<Build-Nr>`.
