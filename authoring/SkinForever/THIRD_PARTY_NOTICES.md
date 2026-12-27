# Credits and third-party notices

Skin Forever is distributed under the GNU General Public License, version 3 or later.
See `LICENSE`. It contains and derives from the work of others, as listed here.

## Skinning Forever

This add-on is a rewrite of **Skinning Forever** by **ELcomePiedrasVolador**
(<https://www.curseforge.com/wow/addons/skinning-forever>), GPL-3.0-or-later. Its generated data
tables are the source of the creature and spawn data, and `assets/skinning-marker.tga` is its
icon with an outline added and its colours lightened, that it may stand out at the size of the map
icons. Without that add-on this one would not exist. Its lists were a hunter's, of beasts that can
be tamed: the 168 of them that cannot be skinned in WoW Forever were left out in 2.8.1.

## Data

- **Skin to Win** (<https://github.com/T-ayy-lor/SkinToWin>), MIT License, Copyright (c) 2026
  T-ayy-lor: which beasts players have skinned in WoW Forever, 548 more than Skinning Forever
  lists, and what a skin of 969 creatures gives with how likely each result is. Its tables are
  built from Wowhead's WoW Forever database (<https://www.wowhead.com>), which gathers players'
  own loot counts, read from the item pages' lists. Where the page of a creature in that
  database was read, the list it makes for its Skinning tab is taken instead, as it stands
  today and whole. Nothing of its code is included.
- **Wowhead**'s own list of the skinnable in WoW Forever
  (<https://www.wowhead.com/forever/npcs?filter=10;1;0>), read on 2026-12-15: the 989 creatures
  that can be skinned there, which every creature is checked against, and the level and zones of
  the 21 creatures that no other source has. Wowhead's pages in each language gave the first
  reading of the names of the five leathers, of Skinning and of its four ranks, on 2026-12-16.
- The pages, on Wowhead's database for WoW: Forever (<https://www.wowhead.com/forever>), read
  on 2026-12-18 and 2026-12-19 and again from 2026-12-21 to 2026-12-27: where 205 creatures
  stand, from players' own counts, where no other source has them, among them 70 beasts in
  Mount Hyjal, Zephras Isle, Riverglades and Shen'dralas and in places of the older zones; the
  points a page shows beyond every area the other sources have; and, for 114 creatures,
  the list each page makes for its Skinning tab, which says what a skin gives. Its list of the
  trainers of Skinning in WoW: Forever, read on 2026-12-19, says who teaches and which side
  each serves; the pages of those new in Forever say where they stand and what ranks they
  teach, and a classic trainer's page says which spells the ranks are taught as.
- **cMaNGOS classic-db** (<https://github.com/cmangos/classic-db>), GPL-3.0: creature family,
  level, rank and model; and, from its trainer tables, who teaches Skinning, what each rank asks
  and what it costs, in `data/Trainers.lua`.
- **pfQuest**, Copyright (c) 2017-2021 Eric Mauser / Shagu (<https://github.com/shagu/pfQuest>),
  MIT License: spawn coordinates per zone, where each trainer of Skinning
  that the classic game had stands, and the names
  of 874 creatures in eight languages (German, Spanish, French, Korean, Portuguese, Russian,
  Simplified and Traditional Chinese) and of the 15 trainers in seven of them, read from its
  `units.lua` files at commit `104f35678ca39ab1fb78b655f815cc7016f5e0c8`. The game's own names
  come first; these stand in where the game gives none.
- **World of Warcraft: Forever** client tables, build 1.60.1.70205 (exported with
  <https://wago.tools>): map IDs; the zone names in every client language; and the names of
  Skinning, of its four ranks and of the five leathers in every language, read on 2026-12-16,
  which the add-on's strings follow where Wowhead's pages differ from them.

Where the classic tables and Forever's disagree on a beast, the Forever tables win. A beast the
classic tables do not know has no 3D model, and an icon stands in for it. Whether a beast can be
skinned at all is Forever's own: Wowhead's list says it, and the skins on record.

## Licence texts

The MIT License, as Skin to Win's and pfQuest's `LICENSE` files have it, with each one's line of
copyright:

```
MIT License

Copyright (c) 2026 T-ayy-lor          (Skin to Win)
Copyright (c) 2017-2021 Eric Mauser (Shagu)   (pfQuest)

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

The add-on's icon, `assets/icon.tga`, and its logo are drawn for this add-on: nothing in them is
taken from the game's art or from another add-on. The name in the logo is set in **Cinzel**, by
Natanael Gama (<https://github.com/NDISCOVER/Cinzel>), under the SIL Open Font License 1.1.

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
