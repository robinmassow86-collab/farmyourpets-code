# Credits

Farm Your Pets verwendet folgende Assets. Vielen Dank an alle Künstlerinnen und Künstler!

| Asset-Pack | Künstler | Verwendet für | Lizenz (laut Anbieter) | Quelle |
|---|---|---|---|---|
| Sunnyside World | Daniel Diggle | Boden, Wege, Wasser, Haus, Bäume, Büsche, Steine, Blumen, Bauer (6 Frisuren), Tiere, Gemüse, Ei, Oberfläche | Freie und kommerzielle Nutzung sowie Veränderung erlaubt, Credit erwünscht; kein Weiterverkauf, kein KI-Training | https://danieldiggle.itch.io/sunnyside |
| 400 Sounds Pack / 96 Extra SFX | Autoren laut itch.io-Seite (Links werden nachgetragen) | Soundeffekte: Graben, Gießen, Säen, Ernten, Kaufen, Schritte, Vogelgezwitscher | frei nutzbar (vom Nutzer als Free-Pack heruntergeladen) | itch.io |
| Pixel Food | Ghostpixxells | Gerichte-Symbole für das Kochen | frei nutzbar (Free-Pack von itch.io, Lizenzdatei fehlt im Download) | itch.io (Ghostpixxells) |
| Paper UI System v1.1 | Humble Pixel | Papier-Hintergründe der Menüs | kommerziell und nicht-kommerziell nutzbar (License.pdf im Pack) | https://humblepixel.itch.io |

Das Haus-Bild wurde aus der Beispielszene des Packs ausgeschnitten und bereinigt.

## Engine

- [Godot Engine](https://godotengine.org) (MIT-Lizenz)

## Weitere Packs (noch nicht eingebaut, aber vorhanden)

Pixel Crawler (Anokolisa), Farm RPG (Emanuelle Costa), Super Pixel Effects Gigapack (Will Tice / unTied Games),
PVFX Foundry (CC0), Cute Fantasy, Modern Interiors, Mystic Woods, Raven Fantasy Icons, Zerie Tiny RPG,
Sound-Packs, Super Retro Ranch Free Tier (Gif, nur nicht-kommerziell), Interior Free. Sobald etwas davon im Spiel auftaucht, steht es hier und im Credits-Bildschirm (Taste C).

## Hinweis

Die Asset-Dateien dürfen nicht öffentlich weiterverteilt werden. Der Ordner `assets/`
liegt deshalb nur in einem privaten Repo und ist hier nicht enthalten. Dieses Repo enthält nur den Code;
der Build holt die Assets mit einem Schlüssel aus dem privaten Repo. Veröffentlicht werden ausschließlich fertige Spiel-Installer.

## Musik
Hintergrundmusik (Tag und Nacht): eigene Komposition, synthetisch erzeugt mit `tools/make_music.py` (Quellcode im Repo).

## Tierwelt, Licht, Schatten
Fische, Insekten, Vögel am Himmel, Lichtstrahlen, Nachtlicht und Schatten sind im Spiel selbst gezeichnet/programmiert; Möwen, Enten, Pilze und Pflanzen stammen aus Sunnyside World (Daniel Diggle).

## Oberfläche (v2)
- Schrift **Jersey 10** - The Soft Type Project Authors, SIL Open Font License 1.1 (`assets/fonts/OFL-Jersey10.txt`).
- Rahmen, Slots, Bänder, Münze, Jahreszeiten- und Ressourcen-Symbole: eigene Pixelgrafik, erzeugt mit `tools/make_ui.py`.

## Hausinneres
- Möbel (Betten, Regale, Sofa, Kamin, Pflanzen, Teppiche, Fenster usw.): **Modern Interiors - Free** von LimeZu (limezu.itch.io/moderninteriors), nur für nicht kommerzielle Projekte, Ausschnitte erzeugt mit `tools/make_interior.py`.
- Küche (Herd, Spüle, Kühlschrank) und Bad (Wanne, Toilette, Waschbecken), Tür und Fußmatte: eigene Pixelgrafik im selben Skript.

## Angeln
- Fischsymbol und Angelanimation: eigene Pixelgrafik (`tools/make_ui.py`, `scripts/main.gd`).

## Effekte
- Staub, Wasserspritzer, Funken, Laub und Kamerawackeln: eigener Code (`scripts/main.gd`).
- Sprite-Effekte (Feuer, Treffer, Portal, Funken, Ringe): **Free Pixel Effects Pack** - Davit Masia / CodeManu (gemeinfrei), `tools/make_vfx.py`.
- Große Effekte (Explosion, Sternenpuff, Elden-Ring, Rad, Wirbel): **VFX Free Pack**, `tools/make_vfx2.py`.
- Licht, Wolkenschatten, Nebel, Wetter (Regen, Blüten, Laub, Schnee): eigene Shader und eigener Code.

## Mondhöhle und Wildwald
- Höhlen-Tiles, Fackeln, Feuerschalen, Vasen, Gold: **craftpix.net Free 2D Top-Down Pixel Dungeon** (craftpix-Lizenz), `tools/make_dungeon_tiles.py`.
- Knochen, Gräber, Ruinen, Totenthron: **craftpix.net Free Undead Tileset**, `tools/make_undead.py`.
- Animierte Truhen: **Animated Chests** (itch.io, frei).
- Schleim, Ratte, Fledermaus, Mimic: **Monsters Creatures Fantasy 2**, Feuerwurm: **Fire Worm** - Luiz Melo, `tools/make_monsters.py`.
- Wolf, Wildschwein, Bär, Reh, Hase, Fuchs: **Minifolks Forest Animals** - LYASeeK, `tools/make_forest.py`.
- Lava- und Wasserbecken: **Super Retro World Dungeon Pack** - Gif (@gif_not_jif), Noiracide, Romi.

## Stadt
- Marktstände: **Super Retro World Market Pack** (CC-BY), `tools/make_market.py`.
- Lagerfeuer: **Super Retro World Exterior Pack** - Gif (@gif_not_jif).

## Musik
- Light-/Night-Ambient-, Ambient- und Action-Pack (mp3-Paket des Nutzers), Fanfaren Victory/Complete/Death/Strange.
- **Generic Old West Audio** - Vacaroxa (A New Day, Here's To The Pioneers, First Encounter).
- Regenrauschen: synthetisch erzeugt (ffmpeg).

Cozy Farm UI Sounds Lite (Menü-, Klick-, Ernte-, Auftragsklänge; CC0, u. a. Kenney, VCSL). Holzsteg aus Cute Fantasy.

## Fundstücke, Zustände, Hofklänge (v1.5/1.6)
- Neue Waffen, Rüstungen und Arbeitsgeräte: **Raven Fantasy Icons** (32x32), `tools/make_items.py`.
- Zustands-Effekte (Brennen, Frost, Schock, Blutung, Stärkungs-Auren): **Vivid Motion 23 - Universal Status Effects**.
- Hacken, Säen, Gießen, Ernten, Morgenmelodie, Ladenglocke, Kuh, Huhn, Streicheln: **Cozy Farm UI Sounds LITE** - walrussoundqueen (CC0-Quellen: Kenney, VCSL).
- Erze und Edelsteine: **48 Free Minerals Pixel Art Icons Pack** (craftpix.net), `tools/make_items.py`.
- Pilz-Sammelalbum (30 Arten): **ValleyFriends Edible Mushrooms**, `tools/make_shrooms.py`.
- Tropenfrüchte: **Tropical Food Asset Pack (32x32)**; Säfte, Shake, Bubble-Tea: **Wish's Drinks Pack**.
- Neue Feldfrüchte (Erdbeere, Zwiebel, Brokkoli, Tomate, Paprika, Aubergine, Mais, Lauch): Wachstum **Super Retro Ranch**, Symbole **Vegetables** (32x32), `tools/make_crops2.py`.
- Treffer-Effekte je Element (Feuer, Eis, Blitz, Natur, Blut, Licht, Schatten, Kritisch, Besiegt): **Super Pixel Effects Gigapack (Free)** - Pixel Frog / unTied Games, `tools/make_fx.py`.
- Boden- und Randtexturen der Wildnis-/Gruft-Gebiete: Texturpacks **Sand, Desert, Beach, Ice, Snow Ground, Lava, Cave Floor, Ground, Mud** (herunterskaliert, `tools/make_ground.py`).
- Laufanimation der Hunde aus **Dog Mega Pack Free** abgeleitet (`tools/make_dogwalk.py`).
- Blätterdach im Wildwald: Texturpacks **Bush Hedge** und **Snowy Hedge Bush** (`tools/make_ground.py`).
- Boss-Lebensbalken und Zauber-Anzeige: **Pixel UI Pack 3**.
- Fische und Angel-Album: **Pixel Gnome Fishing Pack (Sample)**, `tools/make_fish.py`.
- Fantasy-Pets: **Tiny Creatures** von Clint Bellanger (CC0), Fantasy-Eier: **Fantasy Eggs** (`tools/make_fpets.py`).
- Nähtisch, Käserei, Komposter, Dünger: **Farm Craft DEMO** (World of Solaria, Jamie Brownhill). Käse-Bild: **Valley Friends Cheesery**. Stoffballen: **16x16 RPG Asset Pack Free** (ssugmi). Wolle: **Sunnyside World**.
- Torten und Desserts: **Cakes** und **Desserts** Sprite-Packs (itch.io, frei nutzbar).
- Blumen (Rose, Feuerlilie, Margerite, Hortensie, Hyazinthe, Orchidee, Tulpe): **Tiny Garden Free Pack** (`tools/make_flowers.py`).

## Aufwerten, Sockel, Flügel, Beute-Drachen (v1.7.10)
- Aufwertsteine, Schutzrune, Glücksstein und Sockel-Edelsteine: **48 Free Minerals Pixel Art Icons Pack** (craftpix.net).
- Beute-Drachen (8 Drachen mit Flügelschlag, 16x16): **Basic Asset Pack** - Basic Dragon Animations.
- Flügel, Leuchten der aufgewerteten Waffen und Drachenei: selbst gezeichnet (Code bzw. aus dem Ei-Symbol umgefärbt).

## Effekte je Aktion (v1.7.12)
- Jede Aktion hat ihren eigenen Effekt (main.FX_EV / fxe), erzeugt mit `tools/make_fx2.py` aus:
  **Super Pixel Effects Gigapack (Free)** - Pixel Frog / unTied Games (Rauch, Spritzer, Funken, Symbole, Warp, Explosionen, Blitze, Feuer),
  **Pixel Magic Effects** - Foozle (Wassersäule, Welle, Wind, Portal, Felsen, Erdstacheln, Explosion),
  **Pixel Art VFX Impacts (Free)** - Frostwindz (Schlag- und Sterneffekte).

## Klassen-Fertigkeiten (v1.7.13)
- Frostnova und Schildwall: **Pixel Art VFX - Frost Knight (Free)** - Frostwindz; Heiliges Licht und Segen: **Pixel Art VFX - Vampire (Free)** - Frostwindz (umgefärbt), `tools/make_fx2.py`.
- Heilung: **Holy VFX 02**; Giftpfeil: **Acid VFX 01**; Pfeilregen: **Dark VFX 1**.
- Wirbelschlag, Meteor, Feuerball-Einschlag, Schildstoß, Mehrfachschuss: vorhandene Effekte (Elden Ring / Rad, Gigapack). Geschosse selbst gezeichnet.

## MMO-Kampf, Klänge, Schrift (v1.7.14)
- Skill-Effekte (Schwertkombo, Wirbel, Schildstoß, Barriere, Krater, Berserker, Hammer, Feuerball-Einschlag, Kettenblitz, Meteor, Blizzard, Manaschild, Arkane Explosion, Pfeil-Einschlag, Dornenwall, Windklinge, Eile, Blitzschlag, Göttliche Strafe, Schutzblase, Regeneration, Heiligtum, Himmelsstrahl, Gift, Bodenstoß, Blinzeln, Zauberkreis, Aufwärtspfeil, Edelstein, Schlag): **PVFX Foundry - Thirteen Spritesheets** (CC0), `tools/make_fx3.py`.
- Klänge: nur natürliche Aufnahmen und echte Instrumente (Klavier, Vibraphon, Spieluhr, Xylophon) aus **400 Sounds Pack**, **96 Extra SFX** und **Cozy Farm UI Sounds LITE**, `tools/make_sfx_vars.py` - keine 8-Bit-Töne mehr.
- Schrift: **Inter** von Rasmus Andersson (SIL Open Font License 1.1).
