# Changes

## 2.16.0

### Data

- 13 herd areas more, from 209 spawn points more, in five zones: Redridge Mountains has 9 more
  (31 to 40) and Duskwood 4 (52 to 56); Elwynn Forest, Stranglethorn Vale and Stormwind City
  keep their count and are laid out anew around new points. The Rockhide Boar stands in
  Stormwind now, where its page places it.
- Their places come from 28 more creature pages read in Wowhead's database, on 2026-12-27: the
  Black Dragon Whelp of Redridge Mountains, with 267 spawn points; the Nightbane Dark Runner,
  the Nightbane Shadow Weaver and Fenros of Duskwood, with 139, 84 and 141; the Shadowmaw
  Panther of Stranglethorn Vale, with 111; the Mangy Wolf, the Timber Wolf, the Stonetusk Boar
  and the Young Wolf of Elwynn Forest, among others. 205 pages place a creature now.
- What a skin gives comes from its page for 114 creatures (74): among them the Blue Dragonspawn,
  the Nightbane Vile Fang and Princess.
- That makes 1,923 areas across 48 zones, from 26,790 spawn points (2.15.0: 1,910 areas, 48
  zones, 26,581 spawn points).

## 2.15.0

### Icons

- Every icon on the world map and on the minimap wears the game's own icon of Skinning, the one
  the button by the map wears. Before, each wore a pelt of the add-on's own.

### Data

- The capital cities are on the map. The builder left them out, for the old lists put stray points
  inside them; from now on a capital keeps what the pages of Wowhead's database place there, and
  drops the rest. Stormwind has 35 areas (the Royal Guards, the Sewer Beast, Teremus the
  Devourer), Darnassus 14, Undercity 10 and Thunder Bluff 7; Orgrimmar and Ironforge have none.
- Twelve more creature pages read in Wowhead's database, on 2026-12-26 and 2026-12-27: among them
  the Plaguebat, with 61 spawn points more in Eastern Plaguelands, and the Elder Plainstrider,
  with one area more in Mulgore. What a skin gives comes from its page for 74 creatures (62).
- That makes 1,910 areas across 48 zones, from 26,581 spawn points (2.14.0: 1,843 areas, 44
  zones, 26,218 spawn points).

### Texts

- The README said 241 scenarios run the add-on; 281 do. The suite holds that figure to what runs
  from now on, so it cannot fall behind again.

## 2.14.0

### Data

- Seven herd areas more, from 35 spawn points more: two of the Elder Gray Bear in Alterac
  Mountains, three more among the plague beasts of Eastern Plaguelands and two more among the
  bears of Hillsbrad Foothills. The areas of these three zones are laid out anew around them.
- Their places come from the creatures' own pages in Wowhead's database, read on 2026-12-23. The
  tables of 2.12.0 were built without the last two pages read that day, those of the Elder Gray
  Bear and of the Plaguehound Runt; both are in from this version.
- What a skin of the Plaguehound Runt gives is read from its own page: Rugged Leather 50%,
  Thick Leather 41%, Rugged Hide 4%, Thick Hide 3%, Pristine Hide 2%. Before, Skin to Win's
  estimate stood in: 49%, 40%, 5%, 4% and 2%.

## 2.13.0

### Guided routes

- Start a numbered trip with `/skinf guide 5`. The waypoint advances on arrival, including
  with the world map closed. Use `/skinf skip` or `/skinf stop` to control the trip.
- Choose up to 12 stops for one trip without changing your settings. The map and chat keep
  the original stop numbers as you progress.
- Guidance pauses in combat and on flights. Replacing the marker ends the guide.

### Fixes

- Waypoints for a specific resource now name that target at mixed stops.
- Same-zone arrival checks also work when the client cannot project a zone onto a continent.

## 2.12.0

### Added

- Use `/skinf next` or `/skinf siguiente` to mark the next route stop in your current zone.
  With the map closed it plans from your position. With routes off it suggests one skill stop
  and leaves the route setting alone.

### Navigation

- The nearest waypoint and route planner now account for the width and height of each zone.
  When skill and density tie, nearby stops take priority over distant ones.
- Route planning reads your position once for the whole plan.
- A rejected waypoint gives a single message explaining the failure.
- The waypoint search checks the zone size once and visits each visible spot once.

## 2.11.1

### Fixed

- Reopening the same map resumes the route from the current position. Closing the map releases its
  pins.
- A waypoint that belongs to the player is left alone while the client cannot identify it.
  The add-on checks again before clearing its own marker on arrival.
- Arriving within half a second of setting a waypoint now counts. A marker placed underfoot stays.
- Invalid saved discoveries are skipped without deleting them.
- Skinning ignores off-map positions and malformed legacy entries.
- Invalid saved switches return to their defaults. Valid switches keep their settings.

### Performance

- Repeated skill notifications skip rebuilding the maps when the effective skill is unchanged.

## 2.11.0

### Added

- **What a skin gives, for every creature.** The 22 creatures of which nothing was on record,
  which only Wowhead's list names (the six frenzy fish, Onyxia, and creatures new in Forever
  such as the Deepscar yetis, Moonstrider and the crocolisks of the marsh), say now what
  skinning them gives. So does every creature whose page in Wowhead's database for WoW: Forever
  was read (60 creatures): the page's own Skinning list, whole and as it stands today.
  Skin to Win's table, which the add-on took alone, is read from the item pages' "Skinned from"
  lists, which do not name every creature: it has no Heavy Leather for Highland Tortoise (21%)
  and no Light Leather for Bloodtalon Matriarch (40%). The frenzy fish give Shiny Fish Scales
  and no leather, so they are no longer taken for a source of light leather.
- **More places of the beasts.** The pages of 169 creatures in Wowhead's database for WoW:
  Forever were read: where they stand in the zones new in Forever and beyond the areas the other
  sources had is on the map, 1,836 areas across 44 zones from 26,183 spawn
  points (1,763 from 23,936 before), and 849 of the 991 creatures have spawn points (786
  before).

## 2.10.5

### Fixed

- The route's line, as 2.10.4 tied its ends, would not have been drawn in the game: each end
  was tied to its frame with a list of arguments the client refuses. A line's end takes a point,
  a frame and two offsets (SimpleLine, in the client's API documentation, read after 2.10.4 was
  built); a region's own point takes a point, a frame, the frame's point and two offsets, and
  that was what the line's ends were given. The stand-in client took any list, so no scenario
  saw it; it now refuses what the client refuses, for a region's points and for a line's ends
  (tools/harness/stub_frames.lua).

## 2.10.4

### Fixed

- With the icons switched off, the minimap kept its icons and a route kept its line, although the
  switch's own word is that nothing is drawn then. So it is now: the icons' switch takes the
  minimap's icons and the route off with them. The route command, and the minimap's switched on
  while the icons are off, say why nothing is drawn, and the command that brings the icons back.
- On OpenMap's map the green route stood a good way from the character: where the line went was
  worked out from the scroll of the client's map, which OpenMap moves its own way. Each end of a
  line is now tied to a frame the map library keeps at the line's place, as it keeps the icons, so
  the line runs between the places the icons are at: on the client's map, on OpenMap's, and on the
  view OpenMap draws in a fight. What runs past the window is cut off at its edge.
- Where the client keeps a unit's name to itself, as in a dungeon or against other players,
  mousing over a beast or targeting one put `attempt to index local 'guid' (a secret string
  value ...)` in the error log, again and again. Such a beast is passed over now, without an error.

### Changed

- `/skinf status` says how many of the errors on record come from the version running, so that a
  log carried over from an older version no longer looks like the current one's errors.

## 2.10.3

### Fixed

- With OpenMap installed, its seamless map showed the zones next to the one whose map was open,
  but only that one had its icons: an icon belongs to one zone's map, and OpenMap sets on its map
  only the icons an add-on registers for the zones around the one viewed. Every zone in view is
  registered now, and again when the view has moved on, so the icons follow as the map is panned;
  zoomed out far enough they are dots, where the setting asks for them. Without OpenMap nothing
  changes.
- Changing the map was slow with many icons on it, above all with the dots of a whole
  continent: every icon was taken off the map on its own, and the map library walked the pins
  on the map for each. They are taken off all at once now.

## 2.10.2

### Fixed

- The green route line stayed where it had been planned, and jumped at every skinning skill
  point. It follows you now: it starts where you stand and moves with you as you walk, an area
  you reach leaves it and the line goes on to the next ones, and those keep their order, so a
  skill point or a changed setting no longer makes the line jump. `/skinf route skill` and
  `/skinf route leather` plan it anew from where you stand, as does entering another zone, and
  the route no longer leads into the area you are standing in.
- A waypoint put on an area was not followed by the game's arrow: the arrow stayed on a quest
  or went from one quest to another. It follows the marker now, as it does for a marker you
  click on the map.

### Changed

- A marker goes away when you arrive, with one line in chat; one you put where you already are
  stays. After a reload, the marker is still known as this add-on's.
- `/skinf waypoint`, and Control with a click on the map button, go to the nearest area you are
  not standing in already.

## 2.10.1

### Fixed

- The icons could be switched off in the add-on's own settings, and nothing said so: the chat
  said the add-on was ready, the button on the map looked the same, and the map stayed empty. A
  right click on that button now switches the add-on on with the icons, where before it said
  "on" over a map that stayed empty, and `/skinf show` switches the map's icons on with the
  rest, where before it said the same over that empty map.

### Added

- While the icons are switched off, one line in chat says so as the add-on loads, and how to
  switch them back on; the button on the map is dimmed, and under the mouse it says it is off.
- `/skinf status` lists each switch, on or off: the icons on the map, the icons on the minimap,
  and the dots on the continent and world maps.

## 2.10.0

### Added

- The areas of 70 more skinnable beasts are on the map: in Mount Hyjal, Zephras Isle,
  Riverglades and Shen'dralas, and in places of the older zones where no other source had
  them. Their spawn points are read from the page of each creature on Wowhead's database for
  WoW: Forever, where players' own counts are kept. 1,763 areas in 44 zones now, where 2.9.1
  had 1,612 in 41.

### Fixed

- The pages of some beasts had spawn points in zones they were already shown in, beyond every
  area they had there (Black Drake in Burning Steppes had 48 on record and 3). The 272 points
  beyond the areas are on the map now.
- No rank of Skinning was ever seen as learned. The add-on asked the game about the spells the
  classic database's trainers teach, and the trainers of WoW: Forever teach the ranks under
  other numbers. So `/skinf where trainer` always spoke of Apprentice, and the line that a rank
  can be learned was never said.
- Trainers were missing: Wowhead's list of the trainers of Skinning in WoW: Forever has 23, the
  add-on had 15. The 8 new in Forever are in, a Junior Skinning Trainer in six starting zones and
  two Skinners on Zephras Isle, standing where their own pages in Wowhead's database have them.
- Jayla, whose faction Forever changed, and Rand Rhobart serve both sides, and are listed to both;
  each side saw only its own before.
- `/skinf where trainer` lists only the trainers that teach the rank the character learns next: a
  Junior Skinning Trainer teaches Apprentice only.

### Changed

- `/skinf where` with a leather or an item says in its first line how its zones are ordered:
  the ones that give the most first, by how often skinning gives the item taken with how many
  areas lie there.

## 2.9.1

### Fixed

- The names of the profession, of its four ranks and of the five leathers are spelled as the game
  itself spells them in each language, read from the client's own tables, which differ from
  Wowhead's pages in a few: Mexican Spanish has "Desuello" where 2.9.0 said "Desuelle", the
  Spanish skill list says "Desollar", the French and the Russian rank names take another form, the
  Brazilian names are capitalised as the game does, and Italian Rugged Leather is "Cuoio Duro".
  In the game the client's own names came first all along, so what changed for players is the
  words of the tooltips and of the lookups.
- Every translation read again, language by language: a few wrong terms, slips and clumsy
  sentences corrected, among them a German hint that said "have your skill" for "within your
  skill", Spanish lines that named the beasts of a place in the masculine, and "Refreshed." said
  of the map alone in four languages.

## 2.9.0

### Added

- Every language of the game: English, German, Spanish (of Spain and of Mexico), French, Italian,
  Korean, Portuguese, Russian and Chinese, Simplified and Traditional. All the add-on says is in the
  client's language: the chat, the tooltips, the list of commands, the settings page and the
  add-on's own line in the add-on list.
- The game's names come first. A creature is named as the client names it, a leather as the client
  names the item, the profession and its ranks as the client names their spells. Where the client
  does not answer, the add-on's own names stand in: for eight languages it carries the names of
  874 of its creatures, and in seven of them of its 15 trainers, from pfQuest.
- `/skinf where` finds a leather by its name in every language of the game.

### Changed

- The settings are a page of the game's own options, where every add-on's are: Options, Add-ons,
  Skin Forever. They are checkboxes, sliders and dropdowns of the client's own, each saying what it
  does under the mouse. `/skinf` on its own, and the add-on's button on the map, open that page.
- A name written in Cyrillic, in Hangul or in Chinese letters is looked for as it is written.

### Removed

- The settings that were drawn on the map, the key to the ring colours under them, the box to find
  a beast by name and its "Where?" button. The tooltip of the settings' first switch tells the
  colours of the rings, and `/skinf where` answers what the box did.

## 2.8.1

### Fixed

- Beasts that cannot be skinned in WoW: Forever are no longer shown as skinnable. The add-on grew
  out of a hunter's add-on, whose lists are of beasts that can be tamed: spiders, vultures and
  buzzards, crabs, owls and hawks stood on the map where in Forever they give no leather. What can
  be skinned there is now read creature by creature from Forever's own data: Wowhead's list of the
  skinnable, and the skins players have on record. Of 1,138 creatures, 168 are out, 77 of them
  spiders; 21 that the old lists lacked are in, among them six Frenzy fish and 12 creatures new in
  Forever. 991 creatures now, in 1,612 areas across 41 zones.
- Moonstrider, of Moonglade, has its level: 56 to 57.

## 2.8.0

### Added

- `/skinf where trainer`: where to learn the next rank of Skinning. It says what the character has
  and what the next rank takes, then lists the trainers of the character's own side, a line each,
  every line a link that opens the map where the trainer stands. `/skinf trainer feralas` names a
  zone. The trainers are 15, from the classic database's trainer tables; where each stands is
  checked against a second source.
- The chat says, once a session, the moment a rank of Skinning can be learned.
- A find box in the settings: a beast, a zone or a leather written in it and asked for with Enter
  is looked up as `/skinf where` does.
- One line in chat on entering a zone that has skinning areas: how many of them lie within the
  skill, and what leather is there. A switch in the settings turns it off.
- Shift with a right-click on an icon, or on the minimap's, puts the place into the chat box as a
  link that shows it on the map of whoever clicks it.
- After an update, one line in chat says what the new version brings.

### Changed

- The sliders of the settings have their names beside them, not over them, and the settings are
  no taller than they were with the route button showing: they stay clear of the boxes the map
  keeps along its bottom edge.
- A name typed to `/skinf where` is said again as it was written, "Durotar" and not "durotar".

## 2.7.0

### Added

- `/skinf where <beast>`: where a beast lives. The zones that hold beasts with that in their name,
  the ones with the most areas first, with their levels and how many areas are within your skill,
  and the map of the first opened. The name is found as the client shows it, in English or in
  Spanish, with or without its accents, and a plural is tried without its ending.
- `/skinf where <zone>`: a zone's areas, how many are within your skill, and its levels. A zone is
  found with or without the marks in its name.
- In the window an area opens into, a click on a beast says where it lives.
- With Control held, a click on the map's button puts a waypoint on the nearest area of the zone,
  as `/skinf waypoint` does. The button's tooltip says so.
- In the settings, a right click on Route or on Leather takes the choice before; a left click
  still takes the next.

### Changed

- `/skinf` on its own opens the map and the settings, as the line on loading says it does.
  `/skinf help` lists the commands.
- The icon size setting reaches the minimap's icons, as the opacity setting did.
- In combat a lookup lists its zones but does not open the map; the client does not let an add-on
  do that, and the chat says so.
- A count of one is said in the singular: an area's tooltip says "1 creature", and the lines of
  a lookup "1 area".

## 2.6.2

### Changed

- The pelt inside each map icon is lighter and its dark rim wider, so that it stands out on dark
  ground and on tan at the icon's 14 pixels. It is the same painting as before.
- The explanations the settings show to the mouse are a sentence a line, so that none of them
  depends on where the client breaks a line.

### Fixed

- A zone's name in chat is given to the client's own link handlers where it has them, as the
  Forever client has and as Questie gives it its quest links. Clicking the name opens the map and
  the client shows nothing more for it; on a client without them a click is caught as before.

## 2.6.1

### Fixed

- Without Skinning learned, every area was ringed in the colour the key gives to a level nobody
  knows, and the map's button counted every area as within the character's skill. The rings now
  show the leather each area gives, the tooltips and the details window say once that Skinning is
  not learned, the button says how many areas the zone has for when it is, and the lookup says
  that nothing is within reach while still listing where to go.

### Added

- `/skinf options` (Spanish `opciones`) opens the map and the settings.
- The Escape key closes the window a left-click opens on an area, as it closes the settings.
- The chat says how a route is ended when one is switched on.

### Changed

- The key's last line reads "Level unknown" where it read "Level not in data".
- The minimap icons are the size of the map's: a 14-pixel marker in a 20-pixel ring. The
  opacity setting reaches them too.
- An unknown command is answered with where the list is.

## 2.6.0

### Added

- Every setting explains itself: the mouse over a control shows, in a sentence, what it does. A
  switch takes the mouse over its label as well.
- "Where?" beside the leather in the settings: it lists the zones that give the leather chosen
  and opens the best one's map. With "Best available" it says where to raise the skill.
- `/skinf where skill` (Spanish `donde habilidad`): where to raise the skill now. The zones whose
  beasts still teach something, the best first, with their levels, and the zone that opens next
  with the skill it takes.
- `/skinf where` as the name of the lookup; `find` and `buscar` still work. A word typed with its
  accent is understood.
- A zone's name in the chat is a link: clicking it opens that zone's map.
- Hovering the map's button says your Skinning skill and how much of the zone on the map lies
  within it.
- The first time the add-on loads, one line in the chat says where to begin.
- In a place's tooltip, a beast above your skill says how much more it takes.

### Changed

- The help is in the client's language only, and every line says what its command does: twenty
  lines of two languages became thirteen of one.
- The leather can be chosen at any time in the settings. Up to 2.5.1 it was greyed out unless a
  route by leather was on.
- In English the places on the map are "areas" everywhere; the chat and the tooltips also called
  them "spots".

## 2.5.1

### Changed

- The icons on the map are smaller: a 14-pixel marker in a 20-pixel ring, where there were 20 in
  29. The size setting now runs from 65% to 230%; at 140% the icons are the size they were, and
  the largest there was is 230%.

## 2.5.0

### Added

- Every skinnable beast is in the data, not only those that double as hunter pets: 1,138
  creatures where there were 590, among them spiders, crabs, crocolisks, carrion birds, turtles,
  the devilsaurs of Un'Goro and the dragons of the Emerald Dream. 848 of them have spawn points
  on the map, 351 more than before; the others answer to a mouse-over.
- What a skin gives, from players' own loot counts. A creature's line in the tooltips and in the
  details window names the likeliest results with their chances, and a place's summary line says
  what the skins there give on the whole. A creature nothing is on record for keeps the leather
  of its level.
- `/skinf find` (Spanish `buscar`) says where skins give a leather or anything a skin gives: the
  zones that give the most of it, with the share of skins that give it, the levels of the beasts
  and the number of areas, and the map of the first opened. An item is found by part of its name
  as the client shows it, with or without accents. Rares and elites are counted only when
  nothing else gives the item, and beasts above the character's skill only when nothing else
  does; the chat says so.
- A right-click on the map's button switches the map icons off and on.
- The Escape key closes the settings.

### Changed

- 1,745 herd areas in 41 zones, from 23,974 spawn points; there were 1,330 in 40 zones from
  11,550. The points of pfQuest's tables were added where they agree with the first data's, and
  Moonglade is new. Un'Goro Crater went from 11 areas to 63, Silithus from 27 to 73 and Azshara
  from 24 to 57; where the first data was already thick, little moved.

## 2.4.0

### Changed

- The add-on has an icon of its own, drawn for it: a skinning knife inside a ring in the colours
  of the five leathers, on dark leather. It is the one the client shows in its list of add-ons;
  the icons on the map are as they were.

### Removed

- Code that took over settings saved under a name the add-on once had while it was being made,
  and the chat line that went with it. No release had it.

## 2.3.0

### Fixed

- The settings had no background and no border, the key no coloured rings, and the button no
  icon. From 2.1.0 on, every file path in the file that draws them was written with doubled
  separators, and nothing is loaded from such a path: only the text of the settings was drawn,
  straight over the map. The paths are right again, and the checks that run before a release
  now refuse any string with four backslashes in a row.
- The settings open at the top of the map, right of the button column, instead of level with
  this add-on's own button. That button stands low in the column, with less map below it than
  the settings are tall, so the key at their foot lay across the boxes the map keeps along its
  bottom edge.

### Changed

- The button's icon fills its ring, 20 pixels instead of 17, and is the client's own icon for
  Skinning (a wolf pelt only where the client names none). The shine under the mouse is added
  to what is drawn, as on Questie's and RareScanner's buttons, and the button stays lit while
  the settings are open. Hovering it names the add-on over what it does, and says it under the
  button, as Questie's does.

## 2.2.0

### Changed

- The button is one of the round buttons in the column at the left edge of the map, where
  Questie's, RareScanner's and GatherLite's are, with the same ring round it and a wolf pelt for
  an icon. It joins the stack those add-ons keep their buttons in when the library that stacks
  them is loaded, and stands just under the map's own pin button when it is not.

  In 2.1.0 it was a named button just above the settings' old place, which on a map window
  that does not fill the screen came to lie over the top of the screen.
- The settings open to the right of that button, and are no longer dragged about. Nothing is
  remembered of a place for them, and `/skinf panel reset` is gone with that.

## 2.1.0

### Changed

- Nothing of the add-on is on the map but its button, "Skin Forever", where the settings sat for
  good up to 2.0.0. Pressing it opens the settings right under the button: the switches as
  before, and at the bottom of them the key to the ring colours. They close when the button is
  pressed again, by the cross at their top right, or with the map, so that the map always comes
  back with the button alone. Dragging the settings moves the button with them.

  Up to 2.0.0 the settings were always on the map, and from 1.2.0 the key had a button of its
  own that opened it beside them.
- The settings are 264 pixels wide, where the panel was 252. The longest label of the key, the
  Spanish one for what is above the skill, ran up to the panel's edge, as the client showed it
  in 1.1.0.

## 2.0.0

### Changed

- The map library it ships with, HereBeDragons 2.0, is the current release r35 (it was r33). r35
  knows WoW Forever; r33 did not, and on this client it fell back on numbers for another version
  of the game. The add-on still reads the layout of the world map from the client itself the
  first time that map is opened: run against the client's real map tables, that reading gives
  exactly the numbers r35 carries.

### Added

- An error log. When something in the add-on fails, it is written down with the time, the
  version and the handler or script it happened in. The last thirty are kept in the saved
  settings, so they survive a reload; the game's own error handler is told as before. An error
  that keeps happening in the same place is one entry a second, not one a frame.
  `/skinf errors` prints the log, `/skinf errors clear` empties it, and `/skinf status` gives
  the count and the last three.

## 1.2.0

### Changed

- The map icons are smaller: a 20-pixel marker in a 29-pixel ring, where 1.1.0 drew a 28-pixel
  marker in a 43-pixel ring. The size setting still scales them, from 65% to 160%.
- The key to the ring colours is no longer part of the map panel. A "Ring colours" button at the
  top right of the panel opens it as a small window beside the panel, on whichever side of the
  panel has room for it. It closes when the button is pressed again, when its own close button
  is pressed, or when the map is closed. The panel is 78 pixels shorter than in 1.1.0.

### Fixed

Found by looking at a screenshot of 1.1.0 in the live client, on a Spanish client. The stand-in
the add-on is tested against lays nothing out on screen, so none of this could be seen there:

- The percentages of the two sliders were drawn in the panel's title row, next to the title,
  instead of beside their sliders. Each was anchored at both top corners, which stretches a
  piece of text across the panel.
- "El mejor disponible", the Spanish name of the leather button, ran past both ends of its
  button. The three buttons on the right of the panel are now 128 pixels wide.

## 1.1.0

### Added

- Zoomed out. On a continent's map and on the world map the spots appear as small dots in the
  colour of their leather, each answering the mouse as an icon does. A switch on the map panel
  turns them off.
- A key to the ring colours on the map panel.
- How the client lays out its world map is read from the client itself the first time that map is
  opened. The map library carries numbers for other versions of the game, which on this client
  would have put the dots in the wrong places; when the client's answer makes no sense, nothing
  is drawn on the world map.

### Fixed

Found by running the add-on against a stand-in for the game after 1.0.0 was built:

- Settings and discoveries were never saved on a fresh install.
- Alterac Valley was dropped, because the client files it as an "orphan" map rather than a zone.
- A route could not be drawn, and did not start where the character stood.
- `/skinf waypoint` and saving a discovery did nothing. One mistaken line of Lua, repeated in
  four places, lay behind these and the route's start: two values were read from an expression
  that gives only one.
- The details window could not show more than five creatures.
- The map panel did not follow a route command, and `/skinf status` stopped on a missing text.

## 1.0.0

First release. An independent rewrite of Skinning Forever 2.5.5 (ELcomePiedrasVolador).

### Fixed

- A spot was hidden as a whole when its highest-level creature was above the character's skill.
  Spots are now judged creature by creature. In the original at skill 100 that wrongly hid 68 of
  its 2,187 icons, holding 6.6% of the creatures the character could already skin.
- Discoveries could be saved under the wrong creature: the beast was read from the current target
  after the cast, when the corpse may be gone and the target changed. It is now read when the
  cast starts, and only for the spell that is actually being cast.
- Chat messages and half the commands existed only in Spanish. Everything now exists in English
  and Spanish, and both languages' commands work everywhere.
- Zones were found by their localized name, so the add-on only worked on English and Spanish
  clients. Zones are now keyed by the client's map ID and fall back to name matching.
- Opening the map in a capital city jumped the view to the outside zone. The map is left alone;
  the panel offers a button instead.
- 43 spawn groups contradicted their zone and showed beasts far from where they live. They are
  removed from the data.

### Changed

- No dependency. GatherLite is not required: the map library is included.
- 1,330 icons instead of 2,187, and every spawn point now lies closer to its icon.
- Icons are rebuilt only when the zone on screen or the skill changes, not on every map change,
  and nothing is polled while the map is closed.
- An icon is three textures (a shadow, a ring and a marker with its outline baked in) instead of
  nine.
- Routes are ordered by nearest neighbour and then shortened by reversing sections of the path,
  which also takes out the crossings that shortening removes. They are drawn as one line on an
  overlay instead of a trail of dots.

### Added

- Icons ringed in the colour of the leather.
- Minimap icons, a waypoint command and right-click, and a "only what I can skin" checkbox.
- Icon opacity, and the map panel remembers where it was left.
- A route begins where the character stands, or at the gate of the capital the character is in.
- Discoveries saved by the original add-on are carried over when it is installed next to this one.
- `/skinf status` reports what loaded; zones the client does not have are named in chat.
