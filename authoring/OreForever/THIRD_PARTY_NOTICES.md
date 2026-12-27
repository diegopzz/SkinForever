# Credits and third-party notices

Ore Forever is distributed under the GNU General Public License, version 3 or later.
See `LICENSE`. It contains and derives from the work of others, as listed here.

It is the sibling of **Skin Forever** (<https://www.curseforge.com/wow/addons/skinforever>),
GPL-3.0-or-later, and runs on the engine written for it: the map icons, the routes, the
minimap, the discoveries, the settings page, the commands and the error log are the same code.

## Data

- **Wowhead**'s database for WoW: Forever (<https://www.wowhead.com/forever>): the pages of the
  game's veins, read on 2026-12-16, 2026-12-17 and 2026-12-18 and again from 2026-12-23 to
  2026-12-26, which keep players' own counts of where each stands on every map and of what
  mining it gives, with how likely each result is; and its lists of objects in each language for
  the names of the veins and of the trainers; and the pages of Fool's Gold Vein and Greater
  Moonstone Formation in each language of the game, which its lists leave out; and its list of
  the trainers of Mining in WoW: Forever, for who teaches and which side each serves, with the
  pages of those new in Forever for where they stand.
- **GatherLite**, Copyright (c) 2019 Wuild (<https://www.curseforge.com/wow/addons/gatherlite>,
  <https://github.com/wuild/gatherlite>), MIT License: the table of spawn points of WoW: Forever
  that it ships in version 8.5.5, `forever.lua`, made from Wowhead's pages. Its points are in
  `data/Spots.lua` where a page read for this add-on did not show them; and for the veins of
  which nothing is on record yet of what mining gives, the vein whose icon it gives stands
  for each in `data/Loot.lua`. Its node list, `scripts/nodes.lua`, names two veins that no other
  table names, Fool's Gold Vein and Greater Moonstone Formation: their pages in Wowhead's
  database were read for where they stand, and their names in each language come from there.
- **pfQuest**, Copyright (c) 2017-2021 Eric Mauser / Shagu (<https://github.com/shagu/pfQuest>),
  MIT License: where each trainer of Mining that the classic game had stands, and its
  localisation of the names of veins and trainers. The game's own names come first, as the client
  shows them; these stand in where the game gives none.
- **cMaNGOS classic-db** (<https://github.com/cmangos/classic-db>), GPL-3.0: the game's object
  tables and loot tables, for what mining gives where a page of Wowhead shows nothing of it; and,
  from its trainer tables, what each rank asks in skill and in level and what it costs, in
  `data/Trainers.lua`.
- **World of Warcraft: Forever** client tables, build 1.60.1.70205 (exported with
  <https://wago.tools>): map IDs, the zone names in every client language, and the lock each vein
  opens and the skill it takes.

Where the classic tables and Forever's disagree on what gathering gives, Forever's own record,
Wowhead's, wins.

## Licence texts

The MIT License, as pfQuest's `LICENSE` file has it, with its line of copyright:

```
MIT License

Copyright (c) 2017-2021 Eric Mauser (Shagu)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

The MIT License, as GatherLite's `LICENSE` file has it, with its line of copyright:

```
MIT License

Copyright (c) 2019 Wuild

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Art

The add-on's icon, `assets/icon.tga`, the marker of its map icons and its logo are drawn for this
add-on: nothing in them is taken from the game's art or from another add-on. The name in the logo
is set in **Cinzel**, by Natanael Gama (<https://github.com/NDISCOVER/Cinzel>), under the SIL Open
Font License 1.1.

## Libraries

These are included unmodified so the add-on needs no other add-on.

- **LibStub**: placed in the public domain by Kaelten, Cladhaire, ckknight, Mikk, Ammo,
  Nevcairiel and joshborke. Upstream: WoWUIDev/Ace3, commit 1e98fc0.
- **CallbackHandler-1.0**: Copyright (c) 2007, Ace3 Development Team. Its licence is in
  `Libs/CallbackHandler-1.0/LICENSE.txt`. Upstream: WoWUIDev/Ace3, commit 1e98fc0.
- **HereBeDragons 2.0 and HereBeDragons-Pins 2.0**: by Nevcairiel
  (<https://github.com/Nevcairiel/HereBeDragons>), commit 90a7b2d: HereBeDragons 2.0 r35 and
  HereBeDragons-Pins 2.0 r17. The project declares the BSD licence in its table of contents.

## Inspiration

The route line is drawn on an overlay in screen coordinates, above the map's exploration art.
That approach, and the reason for it, were learned from **GatherLite** by Wuild, which draws its
own routes that way on the Forever client. The implementation here is written from scratch.

The round button on the map is made as the round buttons of **GatherLite**, **Questie** and
**RareScanner** are, from the ring, the ground and the shine the client draws for its own
tracking button; it stands with those that Questie's and RareScanner's copies of **Krowi's World
Map Buttons** stack under the map's own pin button. Nothing of any of them is included: the
add-on joins that stack only when the library is already loaded.

World of Warcraft, Warcraft and Blizzard Entertainment are trademarks of Blizzard Entertainment.
This project is not affiliated with or endorsed by Blizzard.
