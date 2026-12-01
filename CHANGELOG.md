# Librarian

## Unreleased

- The world map pins go through HereBeDragons-Pins now, the library Questie, TomTom and the
  gatherers use. With OpenMap's stitched world map the book pins no longer come and go as you
  zoom and pan: the neighbouring zones' books show, they stay when the map underneath switches to
  the continent or the world, and they are there in combat too (OpenMap draws its own map then and
  carries only HereBeDragons' pins over). "Show on continent maps" now covers the world map as
  well. Without a map addon nothing changes on the zone and continent maps.
- With OpenMap the book pins are drawn on its icon layer: on the library's default layer they sat
  under OpenMap's map art and showed only in combat.
- In combat on OpenMap's map the book pins are placed from their zone coordinates, as out of
  combat: placed from world coordinates, some showed in the wrong zone (Eastern Plaguelands).

## 1.3.6

- Eastern Plaguelands: removed three spots that pointed at empty ground. Forever redrew this
  zone's map, and these were the old Classic coordinates of places already listed:
  The Knight and the Lady is only in the burned hut by the lake (47.2, 42.3), Scourge: Undead
  Menace or Misunderstood? only on the table before the Stratholme bridge (26.5, 15.0), and
  A Study of the Light only in the chapel at Light's Hope (71.8, 48.2). Thanks for the report.
- Ataeric: On Arcane Curiosities now shows The Sepulcher as its place, its description, and a
  second hint (the inn's downstairs corner).

## 1.3.5

- New fourth reward goal: Greater Friend of the Library for 36 books (level 50), with a choice of
  Antique Bulwark (shield), Museum Keeper's Chain or Artifact Seeker's Pendant. You turn this one in
  to the mage trainer (Jennea Cannon in Stormwind, Oran Snakewrithe in Undercity), not the
  librarian, and its reward cards say so. Thanks to Kestrana for the report.

## 1.3.4

- Entering Blackrock Mountain now shows its own zone toast for the books inside it ("Magma or
  Lava?" and "Stonewrought Design"). Forever has no Blackrock Mountain map, so their pins stay on
  the Burning Steppes map.
- "Magma or Lava?": the pin moved to the Molten Core entrance inside Blackrock Mountain (26, 22,
  from a player report), and its note now mentions both reported spots.

## 1.3.3

- The zone toast can be moved: untick "Lock the toast" in Options (under Zone toast) and drag
  it anywhere. While unlocked it stays on screen (with a placeholder if no toast is showing);
  tick it again when done. The position is saved. Locked by default, at the same spot as before.

## 1.3.2

- The objective tracker section is now off by default, with a warning under its checkbox:
  Blizzard's tracker does not really allow addon sections, so it can cause Lua errors in combat
  and stop the tracker from updating. Type /reload after turning it off. Existing installs get
  it switched off once too, with a chat message; turn it back on in Options if you want it.

## 1.3.1

- The third reward goal (25 books) now needs level 35, up from 30, as in the current Forever
  data.
- Truthseeker's Bow now shows its level 40 requirement, like the other two rewards of that
  goal.

## 1.3.0

- New option: Show on continent maps (under World map pins, on by default). Turn it off to keep
  the pins on zone maps only.
- New option: Pin size, 50% to 200%, for the world map pins.

## 1.2.2

- Ataeric: On Arcane Curiosities is back: players now find it in The Sepulcher (Silverpine
  Forest), downstairs in the main building beside Sebastian Meloche.
- Updated note for A Luddite's Guide to Caring for Your Demonic Pet: where the Rusted Cage Key
  drops.

## 1.2.1

- The minimap button now goes through LibDBIcon, so minimap button bags (Leatrix Plus and
  others) pick it up. It keeps its position.
- Book data refreshed: flavour text for 11 more books, new player confirmations for
  Undead Potatoes, Scourge (Plaguewood), The Knight and the Lady (second spot), Demons and You
  and Legends of the Tidesages, and updated zone level ranges.

## 1.2.0

- New reward: the third Greater Friend of the Library quest (25 books, level 30) with
  Truthseeker's Bow, Crest of Elucidation and Researcher's Night Light. The goal bar now runs
  to 25.
- Rewards page: shows the level each quest and item needs (red while you are below it), and
  scrolls.
- Field Researcher's Loop is no longer rogue-only.
- Books found in more than one place now list every spot: The Knight and the Lady, Scourge and
  A Study of the Light (Rumi already did). You can still loot each book once. A book with two
  spots in one zone shows once in the toast and the tracker.
- Updated locations and notes from the latest beta reports.

## 1.1.1

- Book order: your own faction's zones that you have the level for now come first; the rest
  follow by zone level as before. The order updates when you level up.

## 1.1.0

- New languages: German, French, Korean, Brazilian Portuguese, Russian, Simplified and
  Traditional Chinese. The whole addon is translated, including the location notes; container
  names and book descriptions use Blizzard's own text.

## 1.0.0

First release for WoW Forever.

- Journal: goal progress, summary cards, every book grouped by state and zone level.
- Book page with an embedded zone map, the zone's other books, manual marks and waypoints.
- Rewards page: every choice, filtered by class and talent spec, with your pick and your
  librarian's location.
- World map pins, zone toast, objective tracker section, TomTom support.
- English and Spanish.
