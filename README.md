# Skin Forever, Herb Forever and Ore Forever

Three add-ons for **World of Warcraft: Forever**, on one engine, each with its own data and its
own command. In every language of the game.

- **[Skin Forever](authoring/SkinForever/README.md)** shows where skinnable beasts live: one icon
  per skinning area on the world map and the minimap, with each creature's level, the Skinning
  skill it needs and what its skin gives. `/skinf`.
- **[Herb Forever](authoring/HerbForever/README.md)** shows where herbs stand: one icon per patch,
  with the Herbalism skill each herb takes and what gathering it gives. `/herbf`.
- **[Ore Forever](authoring/OreForever/README.md)** shows where ore veins stand, for Mining.
  `/oref`.

Herb Forever and Ore Forever have repositories of their own too,
[HerbForever](https://github.com/diegopzz/HerbForever) and
[OreForever](https://github.com/diegopzz/OreForever); this repository holds the three side by
side, as they are worked on together.

In each of them the ring around an icon is the skill its patch takes: pale for Apprentice
(skill 1–49), green for Journeyman (50–124), blue for Expert (125–199), orange for Artisan (200 and
more); grey and dimmed when it is above your skill. `where <name>` says which zones give an item,
hold a herb or a vein, or answer to a zone's name; `where skill` says where to raise your skill
now; `where trainer` says where to learn the next rank. A round button on the world map opens the
add-on's page in the game's own options.

Everything is described in each add-on's own README, listed above.

## Install

Copy the add-on's folder from `authoring` (`SkinForever`, `HerbForever`, `OreForever`) into the
Forever client's `Interface/AddOns` folder, so that `AddOns/<Name>/<Name>.toc` exists, then
`/reload`. No other add-on is needed; the three can be installed together or apart.

## Layout

| Path | What it holds |
|---|---|
| `authoring/SkinForever` | The add-on: descriptor, data tables, source, locales, textures, libraries, README, changelog, licence and notices. |
| `authoring/HerbForever`, `authoring/OreForever` | The gathering add-ons: each has its descriptor, its data tables, the words of its profession in every language, its textures and libraries, and its documents; their common code is copied from `authoring/_gather` by `tools/sync_engine.py`. |
| `authoring/_gather` | The engine the two gathering add-ons share (`src`: map icons, routes, minimap, discoveries, settings page, commands, error log, and the strings in every language) and the libraries they ship. Not an add-on itself: it is copied into each. |
| `tools/harness` | A stand-in for the game client, and the scenarios the add-ons are run against. |
| `tools/*.py` | The checks and the packaging; the scripts that built the data tables (`build_data.py` for Skin Forever, `build_nodes.py` for the herbs and the ores, `build_trainers.py` and `build_names.py` for the trainers and the names); `check_strings.py`, which holds every translation against the English, key by key; `check_apis.py`, which holds every function the add-ons call of the client against the client's own API documentation, says when one may hand back a value the client keeps secret, and holds what each call is given against the arguments that documentation asks for: how many, and a number or a text written out where it asks the other kind; and `check_game_names.py`, which holds Skin Forever's names of Skinning, of its ranks and of the leathers against the client's own tables; the makers of the textures, the icons, the logos and the banners. |
| `branding` | Icons, logos, banners, and the text of the CurseForge pages. |

## Check and build

The checks need Python 3 (written on 3.11) with `lupa`, the Lua 5.1 runtime the add-ons are run in:

    python -m pip install --target tools/_vendor lupa==2.8

Then, from the root of the repository, for each of `authoring/SkinForever`,
`authoring/HerbForever` and `authoring/OreForever`:

    python -I tools/lint_lua.py <addon>            # every file compiles as Lua 5.1, and the add-on's own rules hold
    python -I tools/run_tests.py <addon>           # the scenarios against the stand-in client, in every language of the game; the README's figure for them is held to the number that ran
    python -I tools/check_strings.py <addon>       # every translation is whole, in its own words, with its placeholders in order
    python -I tools/check_apis.py <addon>           # every function of the client the add-on calls is one it has, one that may hand back a secret value is read through a guard, and every call is given the arguments the client's documentation asks for
    python -I tools/package.py <addon> dist/<Name>-<version>.zip

After a change to `authoring/_gather`:

    python -I tools/sync_engine.py                 # copies the engine into both gathering add-ons (--check only says whether they are the same)

The checks need nothing else. The tools that make the textures and the branding need Pillow.

The data tables are built from sources that are not in this repository: the original Skinning
Forever add-on, Skin to Win, a cMaNGOS `classic-db` dump, pfQuest, the table of spawn points the
GatherLite add-on ships, and the pages and lists of
[Wowhead's database for WoW: Forever](https://www.wowhead.com/forever), read from client tables
exported from <https://wago.tools> as well. Each script says in its first lines what it takes.
What the tables are built from is listed in each add-on's `THIRD_PARTY_NOTICES.md`.

## Release

A change is released by a pull request whose merge lands on `main`: GitHub then checks, packages
and uploads each add-on whose `## Version:` line changed to CurseForge, and tags it. The project of
each add-on on CurseForge is in `tools/curseforge.json`, with the type each upload is made as: beta
until the add-on's README has been gone through in the game, release after that. Herb Forever and
Ore Forever are released from their own repositories, where their projects are named: here they
are checked and packaged, and not uploaded. Their token is asked about all the same, on a pull
request, so that whether it works is known before there is a project to upload to. A run started
by hand on the Actions tab uploads the current version as the type chosen there. The upload needs
the repository secret `CF_API_TOKEN`. Every pull request to `main` is checked, whatever it touches,
and `main` takes a change only by a pull request whose check has passed. The actions the workflow
runs on are looked at every week by Dependabot (`.github/dependabot.yml`), which opens a pull
request when one has a new version.

## Licence

GNU General Public License, version 3 or later. See `LICENSE`; and see each add-on's
`THIRD_PARTY_NOTICES.md` for the work of others that it contains and derives from.


World of Warcraft and Blizzard Entertainment are trademarks of Blizzard Entertainment. This
project is not affiliated with or endorsed by Blizzard.
