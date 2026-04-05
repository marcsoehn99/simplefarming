# My Little Farm - Game Design Specification

## Uebersicht

**Genre:** Farm-Simulator
**Engine:** Godot 4
**Perspektive:** Top-Down 2D
**Spieler:** Einzelspieler

Der Spieler uebernimmt die Rolle eines Farmers, der seine Farm bewirtschaftet. Er bestellt Felder, pflanzt Samen, erntet Fruechte und kuemmert sich um seine Tiere.

---

## 1. Spielwelt

### 1.1 Karte (TileMap)

**Tile-Groesse:** 128x128 Pixel (PixelLab Standard)
**Map-Groesse:** 64x64 Tiles (= 8192x8192 Pixel Gesamtflaeche)
**Zielgeraet:** Tablet im Landscape-Modus (z.B. 1280x800 / 2048x1536)
**Sichtbarer Bereich:** Ca. 10x6 Tiles gleichzeitig sichtbar auf dem Tablet
**Kamera:** Folgt dem Spieler mit sanftem Smoothing, stoppt an den Map-Raendern (kein Leerraum sichtbar)

Die Spielwelt besteht aus einer zusammenhaengenden Karte mit folgenden Bereichen:

| Bereich | Beschreibung |
|---------|-------------|
| **Farmhaus** | Zentrales Gebaeude. Hier kann der Spieler Items kaufen (Samen, Werkzeuge, Futter). |
| **Farmland** | Offene Flaeche, die der Spieler mit der Hacke bearbeiten kann, um Acker-Tiles zu erstellen. |
| **Tiergatter** | Eingezaeunter Bereich fuer **alle** Tiere (Kuehe, Huehner, Katze, Hund etc.). |

### 1.2 Map-Layout (64x64 Tiles)

```
  0         16        32        48       63
0 +--------+---------+---------+--------+
  |        |                            |
  | Gras/  |        Farmland            |
  | Baeume |     (offene Flaeche,       |
  | Dekor  |      hackbar fuer          |
  |        |      Acker-Tiles)          |
16+--------+      ca. 30x24 Tiles      |
  |Farmhaus|                            |
  | (4x4)  |                            |
  |  +Weg  |                            |
  |        |                            |
24+--------+---------+---------+--------+
  |        |                            |
  |  Weg   |     Farmland               |
  |        |   (Erweiterung)            |
  |        |                            |
32+--------+---------+---------+--------+
  |        |                            |
  | Gras   |                            |
  | Dekor  |                            |
  |        +----------------------------+
40+--------+ Tiergatter (eingezaeunt)   |
  |        | ca. 20x16 Tiles            |
  | Gras/  | Alle Tiere hier            |
  | Baeume |                            |
  | Teich  |                            |
  |        +----------------------------+
56+--------+---------+---------+--------+
  | Gras / Dekor / Teich / Baeume       |
63+--------+---------+---------+--------+
```

Ungefaehre Aufteilung:
- **Farmhaus:** ~4x4 Tiles (links, Zeile 16-19)
- **Farmland:** ~30x24 Tiles (groesster Bereich, hackbar)
- **Tiergatter:** ~20x16 Tiles (unten rechts, eingezaeunt)
- **Wege:** Verbinden Farmhaus mit Farmland und Gatter
- **Gras/Dekor/Baeume:** Raender und Freiflaechen, Atmosphaere

### 1.3 Tile-Typen

| Tile | Zustand | Beschreibung |
|------|---------|-------------|
| **Gras** | Standard | Normaler Boden, nicht bearbeitbar fuer Anbau. |
| **Acker (gehackt)** | Leer | Mit Hacke bearbeiteter Boden, bereit fuer Samen. |
| **Acker (bepflanzt)** | Wachsend | Samen gepflanzt, benoetigt Wasser. |
| **Acker (bewaessert)** | Wachsend | Wurde gewaessert, Pflanze waechst. |
| **Acker (erntereif)** | Bereit | Pflanze ist ausgewachsen und kann geerntet werden. |
| **Acker (abgeerntet)** | Leer | Nach Ernte, kann erneut bepflanzt werden. |

---

## 2. Spieler

### 2.1 Bewegung

- Top-Down 8-Richtungen Bewegung
- **Tastatur:** WASD / Pfeiltasten
- **Touch:** Virtueller Joystick (links unten auf dem Bildschirm), erscheint beim Beruehren
- Laufanimation in **8 Richtungen:** N, NO, O, SO, S, SW, W, NW
- Kollision mit Gebaeuden, Zaeunen und Weltkanten

### 2.2 Werkzeuge

Der Spieler wechselt zwischen Werkzeugen ueber eine **Hotbar am unteren Bildschirmrand**. Die Hotbar ist touch-optimiert mit grossen, klickbaren Icons.

- **Tastatur:** Tasten 1-5 oder Mausrad zum Wechseln
- **Touch:** Direkt auf das Werkzeug-Icon in der Hotbar tippen
- **Aktion ausloesen:** Leertaste / Rechtsklick / Tap auf Ziel-Tile

| Werkzeug | Slot | Funktion |
|----------|------|----------|
| **Hacke** | 1 | Gras-Tile -> Acker-Tile umwandeln |
| **Giesskanne** | 2 | Bepflanztes Acker-Tile bewaessern |
| **Samen** | 3 | Samen auf Acker-Tile pflanzen (Typ abhaengig vom ausgewaehlten Samen) |
| **Hand** | 4 | Ernten, Tiere streicheln, mit NPCs interagieren |
| **Futtereimer** | 5 | Tiere fuettern (mit geernteten Produkten) |

### 2.3 Inventar

- Einfaches Grid-Inventar (z.B. 4x4 Slots)
- Jeder Slot haelt einen Item-Typ mit Anzahl (Stacking)
- Items: Samen, geerntete Fruechte/Gemuese, Werkzeuge, Tierfutter
- **Tastatur:** Inventar oeffnen/schliessen mit `I` oder `Tab`
- **Touch:** Klickbares **Beutel-Icon** (rechts unten neben der Hotbar) oeffnet/schliesst das Inventar

---

## 3. Farming-System

### 3.1 Anbau-Zyklus

```
Gras-Tile
	|  [Hacke benutzen]
	v
Acker-Tile (leer)
	|  [Samen pflanzen]
	v
Acker-Tile (bepflanzt) -- Pflanze erscheint als Sprite Stage 1
	|  -> Tooltip erscheint: "Diese Pflanze braucht Wasser!"
	|  [Giesskanne benutzen]
	v
Acker-Tile (bewaessert) -- Pflanze waechst ueber Zeit
	|  [Timer laeuft ab]
	v
Acker-Tile (erntereif) -- Pflanze Sprite Stage 3 (voll ausgewachsen)
	|  [Hand benutzen / Ernten]
	v
Item landet im Inventar + Acker-Tile wird leer
```

### 3.2 Pflanzenarten

| Pflanze | Samen-Preis | Wachstumszeit | Ernte-Ertrag | Verkaufspreis |
|---------|-------------|---------------|--------------|---------------|
| **Karotte** | 5 Muenzen | 30 Sekunden | 1-2 Karotten | 10 Muenzen |
| **Tomate** | 8 Muenzen | 45 Sekunden | 1-3 Tomaten | 15 Muenzen |
| **Weizen** | 3 Muenzen | 20 Sekunden | 2-4 Weizen | 6 Muenzen |
| **Kohl** | 10 Muenzen | 60 Sekunden | 1 Kohl | 25 Muenzen |
| **Erdbeere** | 12 Muenzen | 50 Sekunden | 2-3 Erdbeeren | 20 Muenzen |
| **Mais** | 6 Muenzen | 40 Sekunden | 1-2 Mais | 12 Muenzen |

### 3.3 Wasser-Hinweis (Tooltip)

- Sobald Samen gepflanzt werden, erscheint ein **Tooltip** ueber dem Tile: "Diese Pflanze braucht Wasser!"
- Der Tooltip verschwindet nach 3 Sekunden oder sobald gewaessert wird
- Bei erneutem Betreten des Tiles (wenn noch nicht gewaessert) erscheint der Tooltip erneut

### 3.4 Bewaesserung

- Ohne Wasser waechst die Pflanze nicht (Timer pausiert)
- Bewaesserung haelt fuer einen Wachstumszyklus
- Visueller Indikator: nasser/dunkler Boden wenn bewaessert
- Optional spaeter: Regen-Events die automatisch bewaessern

---

## 4. Tier-System

### 4.1 Tiere (alle im gemeinsamen Gatter)

Alle Tiere leben zusammen in einem eingezaeunten Gatter und bewegen sich dort frei.

| Tier | Kaufpreis | Futter | Futter-Intervall | Produkt / Besonderheit |
|------|-----------|--------|------------------|------------------------|
| **Kuh** | 100 Muenzen | Weizen, Mais | alle 90 Sek. | Milch (30 Muenzen) |
| **Huhn** | 50 Muenzen | Weizen, Karotte | alle 60 Sek. | Ei (15 Muenzen) |
| **Schaf** | 80 Muenzen | Weizen, Kohl | alle 120 Sek. | Wolle (25 Muenzen) |
| **Hofkatze** | 30 Muenzen | Milch | alle 120 Sek. | Will gestreichelt werden (alle 60 Sek.) |
| **Hofhund** | 30 Muenzen | Beliebig | alle 90 Sek. | Will gestreichelt werden (alle 60 Sek.) |

### 4.2 Tier-Verhalten

- **Bewegung:** Zufaellige Bewegung (Random Walk) in **8 Richtungen** (N, NO, O, SO, S, SW, W, NW) innerhalb des Gatters
- **Idle:** Tiere bleiben zwischendurch stehen und haben Idle-Animationen
- **Hunger-Indikator:** Sprechblase mit Ausrufezeichen / Futter-Icon wenn hungrig
- **Streichel-Indikator:** Herz-Sprechblase wenn gestreichelt werden will (nur Katze/Hund)
- **Zufriedenheit:** Tiere die gefuettert und gestreichelt werden produzieren zuverlaessig Items. Vernachlaessigte Tiere produzieren weniger.

### 4.3 Fuetterung

- Spieler waehlt Futtereimer aus und interagiert mit dem Tier
- Es wird automatisch ein passendes Item aus dem Inventar verwendet
- Wenn kein passendes Futter vorhanden: Hinweis-Nachricht anzeigen
- Geerntete Fruechte/Gemuese dienen direkt als Tierfutter

### 4.4 Streicheln (Katze & Hund)

- Spieler waehlt Hand-Werkzeug und interagiert mit dem Tier
- Kurze Streichel-Animation + Herz-Partikel
- Zufriedenheitswert steigt

---

## 5. Farmhaus / Shop

### 5.1 Interaktion

- Spieler geht zum Farmhaus und drueckt Interaktionstaste (z.B. `E`)
- Shop-UI oeffnet sich als Overlay

### 5.2 Shop-Angebot

| Kategorie | Items |
|-----------|-------|
| **Samen** | Karotte, Tomate, Weizen, Kohl, Erdbeere, Mais |
| **Tiere** | Kuh, Huhn, Schaf, Katze, Hund |
| **Verkaufen** | Spieler kann geerntete Produkte und Tier-Produkte hier verkaufen |

### 5.3 Waehrung

- Einzige Waehrung: **Muenzen**
- Startkapital: 50 Muenzen
- Anzeige: oben rechts im HUD permanent sichtbar

---

## 6. UI / HUD

### 6.1 HUD-Elemente (immer sichtbar)

```
+--------------------------------------------------+
| [Muenzen: 50]                    [Uhrzeit/Tag]   |
|                                                    |
|                                                    |
|                   SPIELWELT                        |
|                                                    |
| (Virtual Joystick)                                 |
| [1:Hacke] [2:Kanne] [3:Samen] [4:Hand] [5:Futter] [Beutel]|
+--------------------------------------------------+
```

- **Muenzenanzeige:** Oben links
- **Tag/Zeit-Anzeige:** Oben rechts (optional: Tag-Nacht-Zyklus)
- **Hotbar:** Unten mittig, zeigt die 5 Werkzeug-Slots (touch-optimiert, grosse Icons)
- **Aktives Werkzeug:** Hervorgehoben in der Hotbar (leuchtender Rahmen)
- **Beutel-Icon:** Rechts neben der Hotbar, oeffnet das Inventar per Tap
- **Virtueller Joystick:** Links unten, erscheint nur bei Touch-Eingabe

### 6.2 Popups / Overlays

| UI-Element | Trigger | Inhalt |
|------------|---------|--------|
| **Inventar** | `I` / `Tab` / Beutel-Icon antippen | Grid mit allen Items |
| **Shop** | `E` am Farmhaus | Kauf/Verkauf-Interface |
| **Dialog** | Interaktion mit Hinweisen | Textbox unten am Bildschirm |

---

## 7. Spielmechanik-Details

### 7.1 Zeit-System

- Spielzeit laeuft kontinuierlich (1 Spielminute = ca. 1 reale Sekunde)
- Pflanzen-Wachstum und Tier-Hunger basieren auf Spielzeit-Timern
- Optional spaeter: Tag-Nacht-Zyklus mit visuellen Aenderungen

### 7.2 Interaktions-Reichweite

- Spieler kann nur mit Objekten interagieren, die innerhalb von 1-2 Tiles Entfernung sind
- Visueller Hinweis (z.B. Highlight) wenn ein Objekt in Reichweite ist

### 7.3 Spielfortschritt

- Kein festes Endziel (Sandbox)
- Fortschritt = groessere Farm, mehr Tiere, mehr Geld
- Optional spaeter: Achievements / Meilensteine

---

## 8. Technische Architektur (Godot 4)

### 8.1 Szenen-Struktur

```
Main (Node2D)
+-- World (Node2D)
|   +-- TileMapLayer          # Boden, Gras, Wege
|   +-- FarmTiles (Node2D)    # Dynamisch erstellte Acker-Tiles
|   +-- Buildings (Node2D)    # Farmhaus, Zaun, Gatter
|   +-- Animals (Node2D)      # Alle Tier-Instanzen
|   +-- Player (CharacterBody2D)
+-- Camera2D                  # Folgt dem Spieler, Limit an Map-Raendern
|                             # position_smoothing_enabled = true
|                             # limit_left=0, limit_top=0, limit_right=8192, limit_bottom=8192
+-- UI (CanvasLayer)
	+-- HUD
	+-- InventoryPanel
	+-- ShopPanel
	+-- DialogBox
```

### 8.2 Wichtige Scripts

| Script | Verantwortung |
|--------|--------------|
| `player.gd` | Bewegung, Werkzeug-Wechsel, Interaktion |
| `farm_tile.gd` | Zustand eines einzelnen Acker-Tiles (leer, bepflanzt, bewaessert, erntereif) |
| `plant.gd` | Wachstums-Timer, Sprite-Wechsel je nach Wachstumsstufe |
| `animal.gd` | Basis-Script fuer alle Tiere (8-Richtungen Random Walk, Hunger, Fuetterung) |
| `production_animal.gd` | Erweitert animal.gd fuer produzierende Tiere (Kuh, Huhn, Schaf) |
| `pet_animal.gd` | Erweitert animal.gd fuer streichelbare Tiere (Katze, Hund) |
| `touch_controls.gd` | Virtueller Joystick + Touch-Interaktion |
| `inventory.gd` | Inventar-Verwaltung (Items hinzufuegen, entfernen, anzeigen) |
| `shop.gd` | Kauf/Verkauf-Logik |
| `game_manager.gd` | Autoload: Spielzeit, Muenzen, globaler Zustand |
| `item_database.gd` | Autoload: Alle Item-Definitionen (Resource-basiert) |

### 8.3 Resources

- **ItemResource:** Custom Resource fuer Items (Name, Icon, Typ, Preis, Beschreibung)
- **AnimalResource:** Custom Resource fuer Tiere (Name, Sprites, Futter-Typen, Intervalle)
- **PlantResource:** Custom Resource fuer Pflanzen (Name, Wachstumsphasen-Sprites, Timer, Ertrag)

### 8.4 Signals (Events)

| Signal | Emitter | Beschreibung |
|--------|---------|-------------|
| `tool_used(tool, position)` | Player | Spieler benutzt Werkzeug an Position |
| `tile_state_changed(tile, new_state)` | FarmTile | Acker-Tile aendert Zustand |
| `plant_grown(plant)` | Plant | Pflanze ist erntereif |
| `animal_hungry(animal)` | Animal | Tier ist hungrig |
| `animal_wants_pet(animal)` | PetAnimal | Hoftier will gestreichelt werden |
| `item_added(item, count)` | Inventory | Item zum Inventar hinzugefuegt |
| `coins_changed(new_amount)` | GameManager | Muenzenstand aendert sich |

---

## 9. Asset-Anforderungen

### 9.1 Sprites (128x128 Pixel - PixelLab Standard)

- **Spieler:** 8 Richtungen (N, NO, O, SO, S, SW, W, NW) x 3 Frames Walk-Animation + Idle + Werkzeug-Animationen
- **Tiles:** Gras, Acker (trocken), Acker (nass), Farmhaus, Zaun, Gatter, Weg
- **Pflanzen:** Je Pflanze 3 Wachstumsstufen-Sprites
- **Tiere:** Je Tier 8 Richtungen (N, NO, O, SO, S, SW, W, NW) x 2 Frames Walk + Idle
- **Items:** Icons fuer alle Samen, Fruechte, Werkzeuge, Tierprodukte
- **UI:** Hotbar, Inventar-Hintergrund, Shop-Fenster, Buttons, Muenz-Icon

### 9.2 Map-Strategie: Tiles vs. Komplette Map

**Empfehlung: Tile-basiert (nicht eine komplette Map als Bild)**

Gruende:
- Dynamisches Farming erfordert Tile-Wechsel zur Laufzeit (Gras -> Acker -> bepflanzt)
- Godots TileMap-System arbeitet nativ mit einzelnen Tiles
- Skalierbar: Farm kann spaeter erweitert werden
- Speicher-effizient

**In PixelLab zu erstellen:**
1. **Tileset** (einzelne Tiles auf einem Spritesheet): Gras-Varianten, Acker-Varianten, Wege, Wasser
2. **Objekt-Sprites** (separat): Farmhaus, Zaun-Stuecke, Gatter-Pfosten, Dekor
3. **Charakter- und Tier-Spritesheets** (separat): Jeweils alle 8 Richtungen auf einem Sheet

Die Map wird dann in Godots TileMap-Editor aus den Tiles zusammengebaut.

---

### 9.3 PixelLab Asset-Liste mit Prompts

Alle Assets in **128x128 Pixel** (PixelLab Standard), Pixel-Art Stil, Top-Down Perspektive (View Angle 90°).
**PixelLab Einstellungen:** Tile type = Top-Down/Isometric bei 90°, Tile size = 128px.

#### A) Tileset - Boden (PixelLab "Create tiles", je ein Durchlauf)

**Einstellungen:** Tile type = Isometric, View angle = 90° (top-down), Tile size = 128px

| # | PixelLab Description |
|---|---------------------|
| 1 | `1) green grass 2) grass with small flowers 3) tilled dry brown farmland soil with rows 4) wet dark brown moist farmland soil 5) dirt path light brown 6) wooden fence horizontal` |
| 2 | `1) wooden fence vertical 2) wooden fence corner piece 3) wooden farm gate open 4) grass with small stones 5) water pond tile 6) grass with tree stump` |

#### B) Gebaeude (PixelLab "Create tiles" oder einzeln)

| # | PixelLab Description |
|---|---------------------|
| 3 | `1) cozy red roof farmhouse front view 2) farmhouse side wall 3) farmhouse roof top 4) barn wooden door 5) hay bale decoration 6) wooden barrel` |

#### C) Pflanzen - Wachstumsstufen (PixelLab "Create tiles")

| # | PixelLab Description |
|---|---------------------|
| 4 | `1) tiny carrot seedling sprout 2) medium carrot plant green leaves 3) fully grown carrot orange top harvest ready 4) tiny tomato seedling sprout 5) medium tomato plant green fruits 6) fully grown tomato plant red ripe` |
| 5 | `1) tiny wheat seedling sprout 2) medium green wheat stalks 3) fully grown golden wheat harvest ready 4) tiny cabbage seedling sprout 5) medium cabbage forming head 6) fully grown large green cabbage` |
| 6 | `1) tiny strawberry seedling sprout 2) medium strawberry plant white flowers 3) fully grown strawberry plant red berries 4) tiny corn seedling sprout 5) medium green corn stalk tall 6) fully grown corn yellow ear` |

#### D) Spieler-Character (PixelLab Charakter-Tool, separate Generierungen)

**Hinweis:** Fuer animierte Spritesheets ggf. PixelLab "Create sprite" oder manuell je Richtung erstellen.

| # | Richtung | PixelLab Description |
|---|----------|---------------------|
| 7 | Idle S | `farmer character facing south, straw hat, blue overalls, standing idle` |
| 8 | Walk S (3 Frames) | `farmer character walking south, straw hat, blue overalls, walk cycle` |
| 9 | Walk N (3 Frames) | `farmer character walking north, straw hat, blue overalls, walk cycle` |
| 10 | Walk O (3 Frames) | `farmer character walking east, straw hat, blue overalls, walk cycle` |
| 11 | Walk W (3 Frames) | `farmer character walking west, straw hat, blue overalls, walk cycle` |
| 12 | Walk NO (3 Frames) | `farmer character walking north-east, straw hat, blue overalls, walk cycle` |
| 13 | Walk NW (3 Frames) | `farmer character walking north-west, straw hat, blue overalls, walk cycle` |
| 14 | Walk SO (3 Frames) | `farmer character walking south-east, straw hat, blue overalls, walk cycle` |
| 15 | Walk SW (3 Frames) | `farmer character walking south-west, straw hat, blue overalls, walk cycle` |
| 16 | Hacke Aktion | `farmer character using hoe on ground, straw hat, blue overalls` |
| 17 | Giesskanne Aktion | `farmer character watering with watering can, straw hat, blue overalls` |

#### E) Tiere (PixelLab Charakter-Tool, je Tier separate Generierungen)

**Hinweis:** Jedes Tier braucht 8 Richtungen x 2 Walk-Frames + 1 Idle.

| # | Tier | PixelLab Description |
|---|------|---------------------|
| 18 | Kuh | `black and white dairy cow, top-down view, farm animal` |
| 19 | Huhn | `brown hen chicken, top-down view, farm animal` |
| 20 | Schaf | `fluffy white wool sheep, top-down view, farm animal` |
| 21 | Katze | `orange tabby farm cat, top-down view, cute` |
| 22 | Hund | `brown farm dog, top-down view, friendly` |

#### F) Item-Icons (PixelLab "Create tiles")

| # | PixelLab Description |
|---|---------------------|
| 23 | `1) orange carrot icon clean background 2) red tomato icon 3) golden wheat bundle icon 4) green cabbage icon 5) red strawberry icon 6) yellow corn ear icon` |
| 24 | `1) white milk bottle icon 2) brown egg icon 3) white fluffy wool ball icon 4) brown seed packet with plant symbol 5) shiny gold coin icon 6) red heart icon` |

#### G) UI-Elemente (PixelLab "Create tiles")

| # | PixelLab Description |
|---|---------------------|
| 25 | `1) brown leather bag pouch icon 2) farming hoe tool icon wooden handle 3) blue watering can icon 4) open hand icon 5) wooden feed bucket with grain 6) speech bubble exclamation mark` |
| 26 | `1) speech bubble pink heart 2) dark wood toolbar slot background 3) light parchment tooltip box 4) green checkmark icon 5) red X close button 6) arrow pointer icon` |

---

**Zusammenfassung: 26 PixelLab-Generierungen** (je max 6 Tiles)
- 2x Boden-Tiles
- 1x Gebaeude
- 3x Pflanzen (18 Wachstumsstufen)
- 11x Spieler (Idle + 8 Richtungen Walk + 2 Aktionen)
- 5x Tiere (je Tier dann 8 Richtungen separat)
- 2x Item-Icons
- 2x UI-Elemente

---

### 9.4 Audio (optional fuer spaeter)

- Hintergrundmusik (loopend, entspannt)
- SFX: Hacken, Giessen, Ernten, Tier-Laute, Kauf-Sound, UI-Klicks

---

## 10. Umsetzungsreihenfolge (Vorschlag)

| Phase | Aufgabe | Abhaengigkeit |
|-------|---------|---------------|
| **1** | Spieler-Bewegung + Kamera | - |
| **2** | TileMap + Welt-Layout | - |
| **3** | Hacke-Werkzeug: Gras -> Acker | Phase 1+2 |
| **4** | Samen pflanzen + Wachstums-System | Phase 3 |
| **5** | Giesskanne + Ernte | Phase 4 |
| **6** | Inventar-System | Phase 1 |
| **7** | Item-Database + Resources | Phase 6 |
| **8** | Shop (Farmhaus) | Phase 6+7 |
| **9** | Tier-System (Bewegung, Hunger) | Phase 2 |
| **10** | Fuetterung + Streicheln | Phase 6+9 |
| **11** | Tier-Produktion (Milch, Eier) | Phase 9+10 |
| **12** | HUD + UI Polish | Phase 6+8 |
| **13** | Balancing + Polishing | Alle |
