# Skin Forever

An add-on for **World of Warcraft: Forever** that shows where skinnable beasts live: one icon per
skinning area on the world map and the minimap, with each creature's level, the Skinning skill it
needs and what its skin gives. In every language of the game.

- 991 skinnable creatures in 1,612 areas across 41 zones; each is checked against WoW Forever's own
  data, so nothing that cannot be skinned there is shown.
- The ring around an icon is the leather you can skin there: pale Light, green Medium, blue Heavy,
  orange Thick, red Rugged; grey and dimmed when it is above your skill.
- `/skinf where <leather or item>` says which zones give it. `/skinf where skill` says where to
  raise your skill now.
- A round button on the world map opens the add-on's page in the game's own options.

Everything is described in the add-on's own README:
[authoring/SkinForever/README.md](authoring/SkinForever/README.md).

## Install

Copy `authoring/SkinForever` into the Forever client's `Interface/AddOns` folder, so that
`AddOns/SkinForever/SkinForever.toc` exists, then `/reload`. No other add-on is needed.

## Layout

| Path | What it holds |
|---|---|
| `authoring/SkinForever` | The add-on: descriptor, data tables, source, locales, textures, libraries, README, changelog, licence and notices. |
| `tools/harness` | A stand-in for the game client, and the 206 scenarios the add-on is run against. |
| `tools/*.py` | The checks and the packaging; the scripts that built the data tables (`build_data.py`, `build_trainers.py` for the trainers of Skinning and `build_names.py` for the names of creatures and trainers in eight languages); `check_game_names.py`, which holds the strings' names of the profession, its ranks and the leathers against the client's own tables; the makers of the textures, the icon, the logo and the banner. |
| `branding` | Icon, logo, banner, and the text of the CurseForge page. |

## Check and build

The checks need Python 3 (written on 3.11) with `lupa`, the Lua 5.1 runtime the add-on is run in:

    python -m pip install --target tools/_vendor lupa==2.8

Then, from the root of the repository:

    python -I tools/lint_lua.py authoring/SkinForever     # every file compiles as Lua 5.1, and the add-on's own rules hold
    python -I tools/run_tests.py authoring/SkinForever    # 206 scenarios against the stand-in client, in every language of the game
    python -I tools/package.py authoring/SkinForever dist/SkinForever-<version>.zip

The checks need nothing else. The tools that make the textures and the branding need Pillow.

The data tables are built by `tools/build_data.py` from five sources that are not in this
repository: the original Skinning Forever add-on, Skin to Win, a cMaNGOS `classic-db` dump, pfQuest
and Wowhead's list of the skinnable in WoW Forever. They are read from client tables exported from
<https://wago.tools> as well. Each script
says in its first lines what it takes. What the tables are built from is listed in
`authoring/SkinForever/THIRD_PARTY_NOTICES.md`.

## Licence

GNU General Public License, version 3 or later. See `LICENSE`; and see
`authoring/SkinForever/THIRD_PARTY_NOTICES.md` for the work of others that the add-on contains and
derives from.


World of Warcraft and Blizzard Entertainment are trademarks of Blizzard Entertainment. This
project is not affiliated with or endorsed by Blizzard.
