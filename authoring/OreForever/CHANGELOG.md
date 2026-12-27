# Changes

## 1.4.0

### Changed

- Every icon on the world map and on the minimap wears the game's own icon of Mining, the one
  the button by the map wears. Before, each wore its vein's own icon; those still stand by each
  vein's line in the details window.
- The README said 202 scenarios run the add-on; 240 do, and the suite holds that figure to what
  runs from now on. The README and the CurseForge page said too that nothing of the add-on had
  been tried in the real game: it has been loaded there, 1.0.7 on 2026-12-21, with no error on
  record, and both say so now.

## 1.3.0

### Added

- **Two veins that were missing are on the map: Fool's Gold Vein and Greater Moonstone
  Formation.** Neither Wowhead's list of the game's objects nor the classic server's database
  names them; GatherLite's node list does, and each has a page in Wowhead's database for WoW:
  Forever, now read. Fool's Gold Vein takes Mining 175 and stands in Ashenvale; Greater
  Moonstone Formation takes Mining 245 and stands in Feralas. Of what mining either gives
  nothing is on record yet: each is on the map with its line saying so, as Cold Iron Deposit and
  Starsilver Vein are, and an ore of the like stands in for its icon, as GatherLite gives it:
  Gold Ore's for one, Silver Ore's for the other. Their names in each language of the game come
  from their pages there. That makes 28 kinds and 5,152 patches in 42 zones, from 11,036 spawn
  points.

### Changed

- The pages of the veins of which nothing is on record yet of what mining gives were read again
  on Wowhead's database for WoW: Forever; none has a table of results yet.

### Fixed

- Seven veins were named in brackets in some languages of the game, as "[Starsilver Vein]" in
  Portuguese and "[Cold Iron Deposit]" in Russian, Korean and Chinese: Wowhead shows a name in
  brackets where it has no translation for it, and that was taken for the name. Where no source
  has the name in that language, the English name stands now, without brackets.

## 1.2.0

### Guided routes

- Start a numbered trip with `/oref guide 5`. The waypoint advances on arrival, including
  with the world map closed. Use `/oref skip` or `/oref stop` to control the trip.
- Choose up to 12 stops for one trip without changing your settings. The map and chat keep
  the original stop numbers as you progress.
- Guidance pauses in combat and on flights. Replacing the marker ends the guide.

### Fixes

- Waypoints for a specific resource now name that target at mixed stops.
- Same-zone arrival checks also work when the client cannot project a zone onto a continent.

## 1.1.0

### Added

- Use `/oref next` or `/oref siguiente` to mark the next route stop in your current zone.
  With the map closed it plans from your position. With routes off it suggests one skill stop
  and leaves the route setting alone.

### Navigation

- The nearest waypoint and route planner now account for the width and height of each zone.
  When skill and density tie, nearby stops take priority over distant ones.
- Route planning reads your position once for the whole plan.
- A rejected waypoint gives a single message explaining the failure.
- The waypoint search checks the zone size once and visits each visible spot once.

## 1.0.8

### Fixed

- Reopening the same map resumes the route from the current position. Closing the map releases its
  pins.
- A waypoint that belongs to the player is left alone while the client cannot identify it.
  The add-on checks again before clearing its own marker on arrival.
- Arriving within half a second of setting a waypoint now counts. A marker placed underfoot stays.
- Invalid saved discoveries are skipped without deleting them.
- Restricted tooltip text is ignored before matching a node name.
- Invalid saved switches return to their defaults. Valid switches keep their settings.

### Performance

- Repeated skill notifications skip rebuilding the maps when the effective skill is unchanged.

## 1.0.7

### Fixed

- The route's line, as 1.0.6 tied its ends, would not have been drawn in the game: each end was
  tied to its frame with a list of arguments the client refuses. A line's end takes a point, a
  frame and two offsets (SimpleLine, in the client's API documentation, read after 1.0.6 was
  built); a region's own point takes a point, a frame, the frame's point and two offsets, and
  that was what the line's ends were given. The stand-in client took any list, so no scenario
  saw it; it now refuses what the client refuses, for a region's points and for a line's ends
  (tools/harness/stub_frames.lua).

## 1.0.6

### Fixed

- With the icons switched off, the minimap kept its icons and a route kept its line, although the
  switch's own word is that nothing is drawn then. So it is now: the icons' switch takes the
  minimap's icons and the route off with them. The route command, and the minimap's switched on
  while the icons are off, say why nothing is drawn, and the command that brings the icons back.
- On OpenMap's map the route stood a good way from the character: where the line went was worked
  out from the scroll of the client's map, which OpenMap moves its own way. Each end of a line is
  now tied to a frame the map library keeps at the line's place, as it keeps the icons, so the
  line runs between the places the icons are at: on the client's map, on OpenMap's, and on the
  view OpenMap draws in a fight. What runs past the window is cut off at its edge.

### Changed

- The status command says how many of the errors on record come from the version running, so that
  a log carried over from an older version no longer looks like the current one's errors.

## 1.0.5

### Fixed

- With OpenMap installed, its seamless map showed the zones next to the one whose map was open,
  but only that one showed the icons of its patches: an icon belongs to one zone's map, and
  OpenMap sets on its map only the icons an add-on registers for the zones around the one viewed.
  Every zone in view is registered now, and again when the view has moved on, so the icons follow
  as the map is panned; zoomed out far enough they are dots, where the setting asks for them.
  Without OpenMap nothing changes.
- Changing the map was slow with many icons on it, above all with the dots of a whole
  continent: every icon was taken off the map on its own, and the map library walked the pins
  on the map for each. They are taken off all at once now.

## 1.0.4

### Fixed

- The green route line stayed where it had been planned, and jumped at every skill point
  of Mining. It follows you now: it starts where you stand and moves with you as you walk, a
  patch you reach leaves it and the line goes on to the next ones, and those keep their order,
  so a skill point or a changed setting no longer makes the line jump. `/oref route skill` and
  `/oref route vein` plan it anew from where you stand, as does entering another zone, and the
  route no longer leads into the patch you are standing in.
- A waypoint put on a patch was not followed by the game's arrow: the arrow stayed on a quest
  or went from one quest to another. It follows the marker now, as it does for a marker you
  click on the map.

### Changed

- A marker goes away when you arrive, with one line in chat; one you put where you already
  are stays. After a reload, the marker is still known as this add-on's.
- `/oref waypoint`, and Control with a click on the map button, go to the nearest patch you are
  not standing in already.

## 1.0.3

### Added

- Every icon on the map and on the minimap wears the ore's own icon, the one the game gives it:
  Copper Ore's, Truesilver Ore's. For the ores of the newest zones, of which nothing is on record
  yet of what mining gives, the icon of one of the like, as GatherLite gives them: Cold Iron
  Deposit has Copper Ore's.

### Changed

- Patches are twice finer: each takes the spawn points within 1.2% of its map, where it took
  3.5%. One icon stood for a stretch of the zone, and beside GatherLite, which draws a point
  for every spawn recorded, the map looked as if places were missing. 5,129 patches in 42 zones,
  from 11,012 spawn points, where 1.0.2 had 2,622.
- The dots on the continent and world maps are smaller, as there are many more of them.
- The table of spawn points GatherLite ships is taken from its version 8.5.5, where it was
  8.1.16's: 140 spawn points more.

### Fixed

- With the icons switched off in the add-on's settings, nothing said so and the map stayed
  empty. Now one line in chat says so as the add-on loads, the button on the map is dimmed
  and says so under the mouse, and `/oref status` lists each switch, on or off.
- A right click on the map button said "on" over a map that stayed empty where the add-on
  itself was off, and `/oref show` said "shown" with the map's own switch off. Each switches
  both on.

## 1.0.2

### Fixed

- Trainers were missing. Wowhead's list of the trainers of Mining in WoW: Forever has 22; the
  add-on had 10. All are in now, each by the side it serves, the Alliance, the Horde or both: the
  13 that the classic database knows, and the 9 that are new in Forever, standing where their own
  pages in Wowhead's database have them: a Junior Mining Trainer in six starting zones, and three
  more in Zephras Isle and in Riverglades.
- A trainer that serves both sides is listed to both sides, where each side saw only its own.
- `/oref where trainer` lists the trainers that teach the rank the character learns next: a
  Junior Mining Trainer teaches Apprentice only, and is not listed for the other ranks.
- Artisan Mining was asked of the game under a spell a character in WoW: Forever never
  learns, so it was never seen as learned. The trainers of Forever teach it as another, 10248.

## 1.0.1

### Fixed

- Many patches were missing. A vein is several of the game's objects (Copper Vein is five), and
  only the object with the most spawn points was read. Every object's are read now: The Barrens
  has 56 patches where it had 31, and Felwood, full of veins, has 38 where it had none. 2,622
  patches in 42 zones, where 1.0.0 had 1,727 in 41.
- The spawn points the GatherLite add-on's table adds, made from the same pages of Wowhead, are
  in where a page read here did not show them.

### Changed

- Patches are finer: each takes the spawn points within 3.5% of its map, where it took 5%, so an
  icon stands closer to the veins it marks. Veins stand still; Skin Forever's skinning areas,
  where beasts roam, are as they were.
- A gathering recorded twice, within half a percent of the map of another of the same vein,
  counts as one spawn point.

## 1.0.0

### Added

- First release. Every ore vein of WoW: Forever that stands on a map, on the world map and the
  minimap, one icon per patch, with the Mining skill each takes and what mining it gives. The
  sibling of Skin Forever, on the engine written for it.
- Coloured rings: the ring around an icon is the rank of the vein you can mine there, pale for
  Apprentice, green for Journeyman, blue for Expert, orange for Artisan; grey and dimmed is above
  your skill.
- What mining gives, from players' own counts, in the tooltip, in the window a click opens and in
  a tooltip on the vein in the world. The newest veins, for which no table of results is on
  record yet, are on the map and say "nothing on record".
- Routes through a zone's patches, to raise your skill or for one vein; a minimap; small dots on
  the continent and world maps.
- `/oref where` finds a vein, an item that mining gives, a zone, the best place to raise your
  skill, and the trainers of the next rank.
- What the mouse finds: a vein the map has no patch of is put on the map and kept.
- A page in the game's own options, with the game's own switches, sliders and dropdowns, each
  saying what it does under the mouse. `/oref` and the round button on the map open it.
- Every language of the game: English, German, Spanish (of Spain and of Mexico), French, Italian,
  Korean, Portuguese, Russian and Chinese, Simplified and Traditional. Names come from the game
  itself. Every command understands English and Spanish words.
