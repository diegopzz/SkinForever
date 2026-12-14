# What to put on the add-on's CurseForge page

Everything on this page is ready to copy. The file to upload is `dist/SkinForever-2.6.2.zip`.

| Field | What to enter |
|---|---|
| Game | World of Warcraft |
| Project name | Skin Forever |
| URL | `skin-forever` (CurseForge says if that is taken; `skin-forever-wow` would do as well) |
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

- **Every skinnable beast.** 1,138 creatures in 1,745 areas across 41 zones.
- **Coloured rings.** The ring around an icon is the leather you can skin there right now: pale
  for Light, green for Medium, blue for Heavy, orange for Thick, red for Rugged. Grey and dimmed is
  above your skill. The key to the colours is in the settings.
- **What a skin gives.** From players' own loot counts: "Ruined Leather Scraps 60%, Light Leather
  40%".
- **Hover** an icon for every creature there, its level, the skill it needs and what its skin
  gives. **Left-click** for a window with each creature's 3D model. **Right-click** for a waypoint.
- **Routes.** A line through your zone's areas, for raising your skill or for one leather.
- **Where does a leather come from?** `/skinf where rugged` ranks the zones that give it and opens
  the best one's map.
- **Where do I raise my skill?** `/skinf where skill` names the zones whose beasts still teach
  you, the best first.
- **Minimap icons**, and small dots of the same colours on the continent and world maps.
- **English and Spanish.** Every command understands either language's words.

### Getting started

1. Install, then `/reload`. The first time the add-on loads, one line in chat says where to begin.
2. Open the world map. The add-on's round button is in the column at the map's left edge: press it
   for the settings and for the key to the ring colours.
3. Hover an icon for the beasts there, or type `/skinf help` for every command.

No other add-on is needed. It can be installed next to the original Skinning Forever without
conflict, and carries that add-on's saved discoveries over the first time it loads.

### Commands

`/skinf` (also `/skinforever`). English and Spanish words both work in any language.

| Command | Effect |
|---|---|
| `/skinf show` · `/skinf mostrar` | turn the icons on |
| `/skinf hide` · `/skinf ocultar` | turn the icons off |
| `/skinf filter skinnable` · `/skinf filtro disponibles` | show only what you can skin (default) |
| `/skinf filter all` · `/skinf filtro todos` | show every creature |
| `/skinf route skill` · `/skinf ruta nivel` | route for raising your skill |
| `/skinf route leather` · `/skinf ruta cuero` | route for one leather |
| `/skinf route off` | no route |
| `/skinf leather thick` · `/skinf cuero grueso` | which leather; `auto` picks the best you can skin |
| `/skinf minimap` · `/skinf minimapa` | toggle minimap icons |
| `/skinf waypoint` · `/skinf marcador` | waypoint to the nearest area in your zone |
| `/skinf discover` · `/skinf descubrir` | save the targeted beast by hand |
| `/skinf status` · `/skinf estado` | what loaded, your skill, library versions, errors on record |
| `/skinf errors` · `/skinf errores` | the error log; with `clear` (Spanish `borrar`) it is emptied |
| `/skinf help` · `/skinf ayuda` | list the commands |
| `/skinf map` · `/skinf mapa` | switch the world map icons on or off |
| `/skinf where rugged` · `/skinf donde basto` | where skins give a leather or an item |
| `/skinf where skill` · `/skinf donde habilidad` | where to raise your skill now |
| `/skinf refresh` · `/skinf actualizar` | read everything in again |
| `/skinf options` · `/skinf opciones` | open the map and the settings |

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
First release on CurseForge, at version 2.6.2.

Skin Forever shows every skinning area of WoW: Forever on the world map and the minimap: what
each skin gives, where a leather comes from, and where to raise your skill. English and Spanish.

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
