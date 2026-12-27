# What to put on the add-on's CurseForge page

Everything on this page is ready to copy. The file is `dist/SkinForever-2.16.0.zip`, which GitHub
uploads by itself once a change is merged to `main` (see "Release" in the root README). (The
first upload was 2.6.2; for a new file only the changelog at the end is needed, and the
description if you want the page to show what is new.)

| Field | What to enter |
|---|---|
| Game | World of Warcraft |
| Project name | SkinForever, as the project was created; the add-on itself is titled Skin Forever |
| URL | `skinforever`: <https://www.curseforge.com/wow/addons/skinforever> (project 1874220, its files under `/files`) |
| Summary | Skinning areas on the world map and minimap: what each skin gives, where a leather comes from and where to raise your skill. |
| Categories | Map & Minimap; Professions or Miscellaneous as a second one if it is offered |
| Licence | GNU General Public License version 3 or later (GPL-3.0-or-later) |
| Logo | `branding/SkinForever-icon.png` |
| Images | `branding/SkinForever-banner.png`, then screenshots of the add-on in game |
| Release type | Beta for the first upload, Release once the README's in-game checklist has been gone through |
| Game version | Forever (the package's interface number is 16001) |
| Changelog type | Markdown |

---

## Description

Shows where skinnable beasts live in **World of Warcraft: Forever**: one icon per herd area on the
world map and the minimap, with each creature's level, the Skinning skill it needs and what its
skin gives.

### What it does

- **Every skinnable beast of WoW: Forever, and only those.** 991 creatures in 1,923 areas across
  48 zones, each checked against what can be skinned in Forever.
- **Coloured rings.** The ring around an icon is the leather you can skin there right now: pale
  for Light, green for Medium, blue for Heavy, orange for Thick, red for Rugged. Grey and dimmed is
  above your skill. The settings say what each colour stands for.
- **What a skin gives.** From players' own loot counts: "Ruined Leather Scraps 60%, Light Leather
  40%".
- **Hover** an icon for every creature there, its level, the skill it needs and what its skin
  gives. **Left-click** for a window with each creature's 3D model; a click on a creature in it
  says where it lives. **Right-click** for a waypoint, which the arrow at the top of the screen
  follows; it goes away when you arrive.
- **Routes.** A line through your zone's areas, for raising your skill or for one leather. It
  starts where you stand and follows you; an area you reach leaves it.
- **Where does a leather come from?** `/skinf where rugged` ranks the zones that give it and opens
  the best one's map.
- **Where does a beast live?** `/skinf where boar` lists the zones that hold beasts with that in
  their name, the ones with the most areas first. `/skinf where Durotar` gives a zone's areas.
- **Where do I raise my skill?** `/skinf where skill` names the zones whose beasts still teach
  you, the best first.
- **Where do I learn the next rank?** `/skinf where trainer` says what the next rank takes and
  lists your side's trainers, each a link to where they stand. The chat tells you by itself when
  a rank can be learned.
- **Settings** are a page of the game's own options (Options, Add-ons): switches, sliders and
  dropdowns of the game's own, each saying what it does under the mouse. `/skinf` opens it.
- **On entering a zone**, one line says how many areas are within your skill and what leather is
  there.
- **Share a place**: Shift-right-click an icon to put it in the chat box as a map link anyone can
  click.
- **Minimap icons**, and small dots of the same colours on the continent and world maps.
- **Every language of the game**: English, German, Spanish, French, Italian, Korean, Portuguese,
  Russian and Chinese, with the names the game itself gives. Every command understands English
  and Spanish words.

### Getting started

1. Install, then `/reload`. The first time the add-on loads, one line in chat says where to begin.
2. Type `/skinf`: the game's options open on the add-on's page. The add-on's round button in the
   column at the map's left edge opens it too.
3. Hover an icon for the beasts there, or type `/skinf where` and a name, or type `/skinf help`
   for every command.

No other add-on is needed. It can be installed next to the original Skinning Forever without
conflict, and carries that add-on's saved discoveries over the first time it loads.

### Commands

`/skinf` on its own opens the add-on's page in the game's options; `/skinforever` is the same
command. English and Spanish words both work, on a client in any language.

| Command | Effect |
|---|---|
| `/skinf show` · `/skinf mostrar` | turn the icons on, on the map and everywhere |
| `/skinf hide` · `/skinf ocultar` | turn them all off |
| `/skinf filter skinnable` · `/skinf filtro disponibles` | show only what you can skin (default) |
| `/skinf filter all` · `/skinf filtro todos` | show every creature |
| `/skinf route skill` · `/skinf ruta nivel` | route for raising your skill |
| `/skinf route leather` · `/skinf ruta cuero` | route for one leather |
| `/skinf route off` | no route |
| `/skinf leather thick` · `/skinf cuero grueso` | which leather; `auto` picks the best you can skin |
| `/skinf minimap` · `/skinf minimapa` | toggle minimap icons |
| `/skinf waypoint` · `/skinf marcador` | waypoint to the nearest area in your zone, one you are not in already |
| `/skinf discover` · `/skinf descubrir` | save the targeted beast by hand |
| `/skinf status` · `/skinf estado` | what loaded, your skill, each switch on or off, library versions, errors on record |
| `/skinf errors` · `/skinf errores` | the error log; with `clear` (Spanish `borrar`) it is emptied |
| `/skinf help` · `/skinf ayuda` | list the commands |
| `/skinf map` · `/skinf mapa` | switch the world map icons off, or on with the add-on |
| `/skinf where rugged` · `/skinf donde basto` | where skins give a leather or an item |
| `/skinf where boar` · `/skinf donde jabalí` | where a beast lives |
| `/skinf where Durotar` | a zone's areas, and how many are within your skill |
| `/skinf where skill` · `/skinf donde habilidad` | where to raise your skill now |
| `/skinf where trainer` · `/skinf donde instructor` | where to learn the next rank of Skinning |
| `/skinf trainer feralas` · `/skinf entrenador feralas` | the same, in a zone |
| `/skinf refresh` · `/skinf actualizar` | read everything in again |
| `/skinf options` · `/skinf opciones` | open the add-on's page in the game's options |

### Credits

An independent rewrite of
[Skinning Forever](https://www.curseforge.com/wow/addons/skinning-forever) by ELcomePiedrasVolador,
built on its data. More data from
[Skin to Win](https://github.com/T-ayy-lor/SkinToWin),
[cMaNGOS classic-db](https://github.com/cmangos/classic-db) and
[pfQuest](https://github.com/shagu/pfQuest). Licensed under GPL-3.0-or-later; the full notices
are in the package, in `THIRD_PARTY_NOTICES.md`.

---

## Changelog for the upload

```markdown
Skin Forever shows every skinning area of WoW: Forever on the world map and the minimap: what
each skin gives, where a leather comes from, where a beast lives, and where to learn the next rank.
In every language of the game.

### 2.16.0

#### Data

- **13 herd areas more, from 209 spawn points more**: Redridge Mountains 9
  areas more, Duskwood 4; the Rockhide Boar stands in Stormwind now. From 28 more
  creature pages read in Wowhead's database.
- That makes **1,923 areas across 48 zones, from 26,790 spawn points**.

### 2.15.0

#### Icons

- Every icon on the world map and on the minimap wears the game's own icon of Skinning, the one
  the button by the map wears. Before, each wore a pelt of the add-on's own.

#### Data

- The capital cities are on the map. Stormwind has 35 areas (the Royal Guards, the Sewer Beast,
  Teremus the Devourer), Darnassus 14, Undercity 10 and Thunder Bluff 7; Orgrimmar and Ironforge
  have none. A route inside a city begins where you stand.
- Twelve more creature pages read in Wowhead's database: among them the Plaguebat, with 61 spawn
  points more in Eastern Plaguelands, and the Elder Plainstrider, with one area more in Mulgore.
  What a skin gives comes from its page for 74 creatures (62).
- That makes **1,910 areas across 48 zones, from 26,581 spawn points** (2.14.0: 1,843 areas, 44
  zones, 26,218 spawn points).

### 2.14.0

#### Data

- Seven herd areas more, from 35 spawn points more: two of the Elder Gray Bear in Alterac
  Mountains, three more among the plague beasts of Eastern Plaguelands and two more among the
  bears of Hillsbrad Foothills. The areas of these three zones are laid out anew around them.
- Their places come from the creatures' own pages in Wowhead's database, read on 2026-12-23; the
  tables of 2.12.0 were built without the last two pages read that day.
- What a skin of the Plaguehound Runt gives is read from its own page: Rugged Leather 50%,
  Thick Leather 41%, Rugged Hide 4%, Thick Hide 3%, Pristine Hide 2% (before, Skin to Win's
  estimate: 49%, 40%, 5%, 4% and 2%).

### 2.13.0

#### Guided routes

- Start a numbered trip with `/skinf guide 5`. The waypoint advances on arrival, including with the
  world map closed. Use `/skinf skip` or `/skinf stop` to control the trip.
- Choose up to 12 stops for one trip without changing your settings. The map and chat keep the
  original stop numbers as you progress.
- Guidance pauses in combat and on flights. Replacing the marker ends the guide.

#### Fixes

- Waypoints for a specific resource now name that target at mixed stops.
- Same-zone arrival checks also work when the client cannot project a zone onto a continent.

### 2.12.0

#### Added

- Use `/skinf next` or `/skinf siguiente` to mark the next route stop in your current zone. With the
  map closed it plans from your position. With routes off it suggests one skill stop and leaves the
  route setting alone.

#### Navigation

- The nearest waypoint and route planner now account for the width and height of each zone. When
  skill and density tie, nearby stops take priority over distant ones.
- Route planning reads your position once for the whole plan.
- A rejected waypoint gives a single message explaining the failure.
- The waypoint search checks the zone size once and visits each visible spot once.

### 2.11.1

#### Fixed

- Reopening the same map resumes the route from the current position. Closing the map releases its
  pins.
- A waypoint that belongs to the player is left alone while the client cannot identify it. The
  add-on checks again before clearing its own marker on arrival.
- Arriving within half a second of setting a waypoint now counts. A marker placed underfoot stays.
- Invalid saved discoveries are skipped without deleting them.
- Skinning ignores off-map positions and malformed legacy entries.
- Invalid saved switches return to their defaults. Valid switches keep their settings.

#### Performance

- Repeated skill notifications skip rebuilding the maps when the effective skill is unchanged.

### 2.11.0

- Added: what a skin gives for every creature. The 22 that had nothing on record say now what
  skinning them gives, and so do the 60 whose page in Wowhead's database was read: the
  page's own Skinning list, whole and as it stands today.
- Added: more places of the beasts, from 169 pages of Wowhead's database: 1,836
  areas across 44 zones, from 26,183 spawn points.

### 2.10.5

- Fixed: the route's line would not have been drawn in 2.10.4: its ends gave the client a list
  of arguments it refuses. It is drawn where its icons are.

### 2.10.4

- Fixed: with the icons switched off, the minimap showed icons and the route its line. Nothing is
  drawn now, and the commands say why.
- Fixed: on OpenMap's map the green route stood away from the character. It now runs between the
  places its icons are at.
- Fixed: mousing over or targeting a beast where the client keeps names to itself filled the
  error log with "secret string value".

### 2.10.3

- Fixed: with OpenMap's seamless map, the zones next to the one viewed show their icons too, and
  they follow as the map is panned.
- Changing the map is quicker with many icons on it.

### 2.10.2

- Fixed: the green route line stayed where it had been planned and jumped at every skinning
  skill point. It follows you now: it starts where you stand, an area you reach leaves it, and
  the rest keep their order.
- Fixed: the arrow at the top of the screen follows a waypoint put on an area.
- A waypoint goes away when you arrive, with one line in chat.

### 2.10.1

- Fixed: with the icons switched off in the add-on's settings, nothing said so and the map
  stayed empty. Now one line in chat says so as the add-on loads, the button on the map is
  dimmed and says so under the mouse, and one right click brings the icons back.
- `/skinf status` lists each switch, on or off.

### 2.10.0

- The areas of 70 more skinnable beasts are on the map: Mount Hyjal, Zephras Isle,
  Riverglades, Shen'dralas, and places of the older zones where no other source had them.
  1,763 areas in 44 zones now.
- Some areas were missing where a beast's page on Wowhead showed it beyond the areas it had.
- `/skinf where` says how its zones are ordered.
- Fixed: no rank of Skinning was ever seen as learned; the add-on asked the game about other
  spells than the trainers of WoW: Forever teach.
- All 23 trainers of Skinning in WoW: Forever, those serving both sides included.
- `/skinf where trainer` lists only the trainers that teach the rank you learn next.

### 2.9.1

- The names of the profession, its ranks and the leathers are spelled as the game itself spells
  them in each language.
- Every translation read again, language by language.

### 2.9.0

- The settings are a page of the game's own options (Options, Add-ons), with the game's own
  switches, sliders and dropdowns. `/skinf` and the map's button open it. The panel on the map,
  its key to the colours and the find box are gone.
- Every language of the game: English, German, Spanish, French, Italian, Korean, Portuguese,
  Russian and Chinese. Names come from the game itself.
- `/skinf where` finds a leather by its name in any language.

### 2.8.1

- Fixed: creatures that cannot be skinned in WoW: Forever are no longer shown as skinnable, spiders
  and vultures among them. 168 are out, 21 that the data lacked are in; 991 creatures now, in
  1,612 areas across 41 zones.

### 2.8.0

- `/skinf where trainer`: where to learn the next rank of Skinning. It says what the next rank
  takes and lists your side's trainers, each a link that opens the map where they stand.
- The chat says by itself, once a session, when a rank can be learned.
- A find box in the settings: type a beast, a zone or a leather, press Enter.
- One line on entering a zone: its areas within your skill, and the leather there. A switch in
  the settings turns it off.
- Shift-right-click an icon: the place goes into the chat box as a map link anyone can click.
- After an update, one line says what is new.
- The sliders have their names beside them; the settings stay clear of the map's bottom edge.

### 2.7.0

- `/skinf where <beast>`: where a beast lives. The zones that hold beasts with that in their name,
  the ones with the most areas first, and the map of the first opened. The name is found as the
  client shows it, with or without its accents, and a plural is tried without its ending.
- `/skinf where <zone>`: a zone's areas, how many are within your skill, and its levels.
- In the window an area opens into, a click on a beast says where it lives.
- With Control held, a click on the map's button puts a waypoint on the nearest area of the zone,
  passing over one you stand in already.
- In the settings, a right click on Route or on Leather takes the choice before.
- `/skinf` on its own opens the map and the settings. `/skinf help` lists the commands.
- The icon size setting reaches the minimap's icons.
- A count of one is said in the singular: "1 creature" in an area's tooltip, "1 area" in a lookup.
- In combat a lookup lists its zones but does not open the map; the chat says why.

### 2.6.2

- The pelt inside each map icon is lighter and its dark rim wider, so that it stands out on dark
  ground and on tan.
- The explanations the settings show to the mouse are a sentence a line.
- A zone's name in chat is given to the client's own link handlers, so that clicking it opens the
  map and nothing else shows for the click.

### 2.6.1

- A character without Skinning learned sees every ring in the colour of the leather its area
  gives, and the tooltips say once that Skinning is not learned.
- `/skinf options` (Spanish `opciones`) opens the map and the settings.
- Escape closes the window a left-click opens on an area.
- The minimap icons are the size of the map's and take the opacity setting too.

### 2.6.0

- Every setting explains itself to the mouse.
- "Where?" beside the leather in the settings.
- `/skinf where skill`: where to raise your skill now.
- `/skinf where <leather or item>`: where skins give it, and the map of the best zone.
- A zone's name in chat is a link.
- The help is in the player's language, and the first time it loads, one line in chat says where
  to begin.

### 2.5.1

- Smaller icons: a 14-pixel marker in a 20-pixel ring, with a size setting from 65% to 230%.

### 2.5.0

- Every skinnable beast is in the data: 1,138 creatures, where there were 590.
- What a skin gives, from players' own loot counts.
- A right-click on the map's button switches the icons off and on.
```
