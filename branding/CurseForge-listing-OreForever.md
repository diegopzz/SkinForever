# What to put on Ore Forever's CurseForge page

Everything on this page is ready to copy. The file is `dist/OreForever-1.4.0.zip`, which GitHub
uploads by itself, as a beta, when a change merged to `main` changes the add-on's version (see
"Release" in the root README); the project's number is in `tools/curseforge.json`.

| Field | What to enter |
|---|---|
| Game | World of Warcraft |
| Project name | OreForever, as the project is created; the add-on itself is titled Ore Forever |
| URL | `oreforever` |
| Summary | Ore veins on the world map and minimap: what mining each gives, where an item comes from, where to raise your skill and where to learn the next rank. |
| Categories | Map & Minimap; Professions or Miscellaneous as a second one if it is offered |
| Licence | GNU General Public License version 3 or later (GPL-3.0-or-later) |
| Logo | `branding/OreForever-icon.png` |
| Images | `branding/OreForever-banner.png`, then screenshots of the add-on in game |
| Release type | Beta until the README's in-game checklist has been gone through, Release after that: what each upload is made as is set in `tools/curseforge.json` |
| Game version | Forever (the package's interface number is 16001) |
| Changelog type | Markdown |

---

## Description

Shows where ore veins stand in **World of Warcraft: Forever**: one icon per patch on the world
map and the minimap, with the Mining skill each vein takes and what mining it gives.

### What it does

- **Every vein of WoW: Forever that stands on a map.** 28 kinds in 5,152 patches across 42
  zones, each with the skill it takes. The newest ones, for which no table of results is on
  record yet, say "nothing on record" instead of guessing.
- **The game's own icon of Mining.** Inside its ring, every icon on the map and on the minimap
  wears the icon the game gives Mining. One icon for each place the veins stand.
- **Coloured rings.** The ring around an icon is the rank of the vein you can mine there right
  now: pale for Apprentice, green for Journeyman, blue for Expert, orange for Artisan. Grey and
  dimmed is above your skill. The settings say what each colour stands for.
- **What mining gives.** From players' own counts: "Silver Ore 1, Pyrite 2%, Moss Agate 1.7%".
- **Hover** an icon for every vein there, the skill it takes and what mining it gives.
  **Left-click** for a window with them all; a click on a vein in it says where it lives.
  **Right-click** for a waypoint, which the arrow at the top of the screen follows; it
  goes away when you arrive.
- **Routes.** A line through your zone's patches, for raising your skill or for one vein. It
  starts where you stand and follows you; a patch you reach leaves it.
- **Where does an item come from?** `/oref where tin ore` ranks the zones that give it and opens
  the best one's map.
- **Where does a vein stand?** `/oref where tin vein` lists the zones that hold it, the ones with
  the most patches first. `/oref where Durotar` gives a zone's patches.
- **Where do I raise my skill?** `/oref where skill` names the zones whose veins still teach
  you, the best first.
- **Where do I learn the next rank?** `/oref where trainer` says what the next rank takes and
  lists the trainers your side can learn that rank from, each a link to where they stand. The chat
  tells you by itself when a rank can be learned.
- **Settings** are a page of the game's own options (Options, Add-ons): switches, sliders and
  dropdowns of the game's own, each saying what it does under the mouse. `/oref` opens it.
- **On entering a zone**, one line says how many patches are within your skill and what is found
  there.
- **Share a place**: Shift-right-click an icon to put it in the chat box as a map link anyone can
  click.
- **Minimap icons**, and small dots of the same colours on the continent and world maps.
- **Every language of the game**: English, German, Spanish, French, Italian, Korean, Portuguese,
  Russian and Chinese, with the names the game itself gives. Every command understands English
  and Spanish words.

### Getting started

1. Install, then `/reload`. The first time the add-on loads, one line in chat says where to begin.
2. Type `/oref`: the game's options open on the add-on's page. The add-on's round button in the
   column at the map's left edge opens it too.
3. Hover an icon for the veins there, or type `/oref where` and a name, or type `/oref help`
   for every command.

No other add-on is needed. It is the sibling of
[Skin Forever](https://www.curseforge.com/wow/addons/skinforever), on the engine written for it,
and can be installed next to it.

**Checked offline, and loaded in the real game (1.0.7 on 2026-12-21) with no error on record.**
It is checked against a stand-in for the game client, in every language; its checklist is still
to be gone through in game, and a report of anything that goes wrong there, with `/oref status`,
is welcome.

### Commands

`/oref` on its own opens the add-on's page in the game's options; `/oreforever` is the same
command. English and Spanish words both work, on a client in any language.

| Command | Effect |
|---|---|
| `/oref show` · `/oref mostrar` | turn the icons on |
| `/oref hide` · `/oref ocultar` | turn the icons off |
| `/oref filter within` · `/oref filtro disponibles` | show only what you can mine (default) |
| `/oref filter all` · `/oref filtro todos` | show every vein |
| `/oref route skill` · `/oref ruta nivel` | route for raising your skill |
| `/oref route kind` · `/oref ruta tipo` | route for one vein |
| `/oref route off` · `/oref ruta no` | no route |
| `/oref kind tin vein` · `/oref tipo filón de estaño` | which vein; `auto` picks the best you can mine |
| `/oref map` · `/oref mapa` | switch the world map icons on or off |
| `/oref minimap` · `/oref minimapa` | toggle minimap icons |
| `/oref waypoint` · `/oref marcador` | waypoint to the nearest patch in your zone, one you are not in already |
| `/oref save` · `/oref guardar` | put the vein under the mouse on the map |
| `/oref where tin ore` · `/oref donde mineral de estaño` | where mining gives an item |
| `/oref where tin vein` · `/oref donde filón de estaño` | where a vein stands |
| `/oref where Durotar` | a zone's patches, and how many are within your skill |
| `/oref where skill` · `/oref donde habilidad` | where to raise your skill now |
| `/oref where trainer` · `/oref donde instructor` | where to learn the next rank of Mining |
| `/oref trainer badlands` · `/oref instructor badlands` | the same, in a zone |
| `/oref status` · `/oref estado` | what loaded, your skill, library versions, errors on record |
| `/oref errors` · `/oref errores` | the error log; with `clear` (Spanish `borrar`) it is emptied |
| `/oref refresh` · `/oref actualizar` | read everything in again |
| `/oref options` · `/oref opciones` | open the add-on's page in the game's options |
| `/oref help` · `/oref ayuda` | list the commands |

### Credits

The sibling of
[Skin Forever](https://www.curseforge.com/wow/addons/skinforever), on the engine written for it.
Data from [Wowhead's database for WoW: Forever](https://www.wowhead.com/forever),
[cMaNGOS classic-db](https://github.com/cmangos/classic-db),
[pfQuest](https://github.com/shagu/pfQuest) and the table of spawn points
[GatherLite](https://www.curseforge.com/wow/addons/gatherlite) ships. Licensed under
GPL-3.0-or-later; the full notices are in the package, in `THIRD_PARTY_NOTICES.md`.

---

## Changelog for the upload

```markdown
Ore Forever shows every ore vein of WoW: Forever on the world map and the minimap: what mining
each gives, where an item comes from, where a vein stands, where to raise your skill and where to
learn the next rank. In every language of the game.

### 1.4.0

### 1.4.0

#### Changed

- Every icon on the world map and on the minimap wears the game's own icon of Mining, the one
  the button by the map wears. Before, each wore its vein's own icon; those still stand by each
  vein's line in the details window.


### 1.3.0

- Added: two veins that were missing, Fool's Gold Vein (Mining 175, in Ashenvale) and Greater
  Moonstone Formation (Mining 245, in Feralas). Of what mining either gives, nothing is on record
  yet: their line says so.
- Fixed: seven veins were named in brackets in some languages of the game, as "[Starsilver Vein]"
  in Portuguese. The English name stands now where no translation is on record.

### 1.2.0

#### Guided routes

- Start a numbered trip with `/oref guide 5`. The waypoint advances on arrival, including with the
  world map closed. Use `/oref skip` or `/oref stop` to control the trip.
- Choose up to 12 stops for one trip without changing your settings. The map and chat keep the
  original stop numbers as you progress.
- Guidance pauses in combat and on flights. Replacing the marker ends the guide.

#### Fixes

- Waypoints for a specific resource now name that target at mixed stops.
- Same-zone arrival checks also work when the client cannot project a zone onto a continent.

### 1.1.0

#### Added

- Use `/oref next` or `/oref siguiente` to mark the next route stop in your current zone. With the
  map closed it plans from your position. With routes off it suggests one skill stop and leaves the
  route setting alone.

#### Navigation

- The nearest waypoint and route planner now account for the width and height of each zone. When
  skill and density tie, nearby stops take priority over distant ones.
- Route planning reads your position once for the whole plan.
- A rejected waypoint gives a single message explaining the failure.
- The waypoint search checks the zone size once and visits each visible spot once.

### 1.0.8

#### Fixed

- Reopening the same map resumes the route from the current position. Closing the map releases its
  pins.
- A waypoint that belongs to the player is left alone while the client cannot identify it. The
  add-on checks again before clearing its own marker on arrival.
- Arriving within half a second of setting a waypoint now counts. A marker placed underfoot stays.
- Invalid saved discoveries are skipped without deleting them.
- Restricted tooltip text is ignored before matching a node name.
- Invalid saved switches return to their defaults. Valid switches keep their settings.

#### Performance

- Repeated skill notifications skip rebuilding the maps when the effective skill is unchanged.

### 1.0.7

- Fixed: the route's line would not have been drawn in 1.0.6: its ends gave the client a list of
  arguments it refuses. It is drawn where its icons are.

### 1.0.6

- Fixed: with the icons switched off, the minimap showed icons and the route its line. Nothing is
  drawn now, and the commands say why.
- Fixed: on OpenMap's map the route stood away from the character. It now runs between the places
  its icons are at.

### 1.0.5

- Fixed: with OpenMap's seamless map, the zones next to the one viewed show their icons too, and
  they follow as the map is panned.
- Changing the map is quicker with many icons on it.

### 1.0.4

- Fixed: the green route line stayed where it had been planned and jumped at every skill
  point. It follows you now: it starts where you stand, a patch you reach leaves it, and the
  rest keep their order.
- Fixed: the arrow at the top of the screen follows a waypoint put on a patch.
- A waypoint goes away when you arrive, with one line in chat.

### 1.0.3

- Every icon on the map and on the minimap wears the ore's own icon, the one the game gives it.
- Twice as many places on the map: patches are finer, each the spawn points within 1.2% of its
  map where it was 3.5%. 5,129 patches in 42 zones.
- Fixed: with the icons switched off, nothing said so and the map stayed empty. Now the chat
  says so on loading, the button on the map is dimmed, and one click brings them back.
- `/oref status` lists each switch, on or off.

### 1.0.2

- Fixed: trainers were missing. Wowhead's list has 22 for WoW: Forever and the add-on had
  10. All are in now, each by the side it serves, Alliance, Horde or both: the 13 the
  classic database knows and the 9 new in Forever.
- A trainer that serves both sides is listed to both sides.
- Fixed: `/oref where trainer` lists only the trainers that teach the rank you learn next; the
  Junior Trainers of the starting zones teach Apprentice only.
- Fixed: Artisan Mining is seen as learned now; the add-on asked the game about a spell that
  WoW: Forever does not teach.
### 1.0.1

- Fixed: many patches were missing. Only one object's spawn points were read for each vein that
  is several of the game's objects. Now 2,622 patches in 42 zones (1.0.0 had 1,727 in 41): The
  Barrens has 56 where it had 31, and Felwood, full of veins, had none.
- Patches are finer (3.5% of the map, where it was 5%), so each icon stands closer to its place.

### 1.0.0

- First release. One icon per patch, with the skill it takes and what mining it gives.
- Coloured rings by rank: pale Apprentice, green Journeyman, blue Expert, orange Artisan.
- Routes to raise your skill or for one vein; a minimap; dots on the continent and world maps.
- `/oref where` finds a vein, an item, a zone, the best place to raise your skill and the
  trainers of the next rank.
- A page in the game's own options, with the game's own controls. `/oref` opens it.
- Every language of the game, with the names the game itself gives.
```
