# Herb Forever

Shows where herbs stand in **World of Warcraft: Forever**: one icon per patch on the world map and
the minimap, with the Herbalism skill each herb takes and what gathering it gives. It is the
sibling of [Skin Forever](https://www.curseforge.com/wow/addons/skinforever), on the engine
written for it, with data of its own; **Ore Forever** does the same for Mining.

**Status: checked offline, never yet in the game.** Every file is compiled with Lua 5.1, the
version the game uses, and 202 scenarios run the add-on against a stand-in for the game client:
loading, the map icons and where they sit on zone, continent and world maps and on the seamless
map of OpenMap, the tooltips, the window a click opens, routes, the minimap, zoomed-out maps, what
the mouse finds, the settings page and what each setting says to the mouse, the commands, the
lookups of a herb, an item and a
zone, the line said on entering a zone, the trainers and when a rank can be learned, sharing a
place, a client that calls itself Classic and has a zone renumbered and another missing, combat,
and the error log, in English; then a session on a client in each of the ten other languages of
the game, that every word comes from that language and that the lookups, the page and the
commands work in it. None of that is the real game, and the stand-in lays nothing out on screen.
Nothing of this add-on has been tried in the real game yet: the checklist at the end is for the
first time it is.

## Install

1. Install it with the CurseForge app, or by hand: copy the `HerbForever` folder into the Forever
   client's `Interface/AddOns` folder.
2. Check that `AddOns/HerbForever/HerbForever.toc` exists.
3. Restart the game (or type `/reload`) and make sure the add-on is ticked in the add-on list.
   The first time it loads, one line in the chat says where to begin.

No other add-on is needed. It can be installed next to Skin Forever and Ore Forever, or apart.

## What it does

- **Every herb of WoW: Forever.** 45 kinds, from Peacebloom to those of the newest zones, each
  with the Herbalism skill it takes, read from Wowhead's database for WoW: Forever. For eight of
  them, Dreamroot, Star Lotus and Nightmare Moss among them, nothing is on record yet of what
  gathering gives: they are on the map, and their line says "nothing on record" instead of
  guessing.
- **One icon per patch, wearing the herb's own icon.** 9,252 patches across 42 zones, from
  12,913 spawn points, each with every herb found there. A patch is the spawn points within 1.2%
  of its map, about what one icon covers, so an icon stands for one place and the map shows
  about as many places as GatherLite's, which draws every spawn point recorded. Inside each ring
  is the icon the game gives the herb itself, Peacebloom's flower, Dreamfoil's and so on; where
  nothing is on record yet of what gathering gives, a herb of the like stands in. The icons are
  small by default, 14 pixels in a 20-pixel ring, and the settings' size setting scales them
  from 65% to 230%.
- **Coloured rings.** The ring around an icon is the rank of the herb you can pick there right
  now: pale for Apprentice (skill 1–49), green for Journeyman (50–124), blue for Expert
  (125–199), orange for Artisan (200 and more). A grey, dimmed icon sits entirely above your
  skill. The tooltip of the settings' first switch tells these colours.
- **What gathering gives.** From players' own counts: an herb's line names the likeliest results
  with their chances ("Mageroyal 1-3, Swiftthistle 21%"), and a patch's summary says what the
  herbs there give on the whole.
- **Hover for the details.** A tooltip lists each herb with the skill it takes and what gathering
  it gives; herbs you can pick come first.
- **Click for more.** Left-click opens a window with every herb of the patch; a click on a herb
  in it says in chat where it lives, and opens the map of the zone with the most of it.
  Right-click on the icon puts the client's waypoint marker on the patch, and the arrow at the top
  of the screen leads there; on arrival the marker goes away by itself. (One put where you
  already are stays: there was no way to it.) With Shift held, a right-click puts the place
  into the chat box, as a link that shows it on the map of whoever clicks it.
- **Minimap icons** for the patches of the zone you are in. They take the size and the opacity
  settings, as the map's icons do, and go with them when the icons are switched off.
- **Zoomed out.** On a continent's map and on the world map the same patches are small dots in
  the colour of their ring, to take a whole continent in at a glance. They answer the mouse like
  the icons do, and a switch in the settings turns them off.
- **With OpenMap's map.** OpenMap draws one seamless map, with the zones next to the one you look
  at on screen with it. Their patches have their icons on it too, and they follow as the map is
  panned; zoomed out far enough they are dots, where the dots are switched on.
- **Routes.** A skill-up route joins the hardest herbs you can pick; a herb route joins the
  patches of one herb. The line begins where you are standing and follows you as you walk, or
  begins at the city's gate when you are in a capital. A patch you reach leaves the route, which
  goes on to the next ones in their order: a skill point does not make the line jump. Typing
  the route command again plans it anew from where you stand, and it never leads into the
  patch you are standing in. It is drawn as a real line that follows pans and zooms, between the
  places the icons are at, on the client's map and on OpenMap's; switched off with them, since the
  icons' switch says that nothing is drawn then.
- **World tooltips.** Herbs you mouse over show the skill they take, the three likeliest results
  of gathering and whether you can pick them.
- **What the mouse finds.** The game shows a herb's name when the mouse is over it. Where the map
  has no patch there, one is put there and kept; a switch in the settings turns it off, and
  `/herbf save` does the same by hand.
- **Where does an item come from?** `/herbf where swiftthistle` ranks the zones by how much of
  it the herbs there give, and opens the map of the first. The item is named in any of the
  game's languages, as the client shows it.
- **Where does a herb grow?** `/herbf where dreamfoil` lists the zones that hold it, the ones
  with the most patches first, and opens the map of the first. A zone answers to its name too:
  `/herbf where Durotar` says how many patches it has and how many are within your skill.
- **Where do I raise my skill?** `/herbf where skill` names the zones whose herbs still teach
  you something, the best first, and the zone that opens up next.
- **Where do I learn the next rank?** `/herbf where trainer` says what the next rank of
  Herbalism takes and lists the trainers your side can learn that rank from, a line each; every
  line is a link that opens the map where that trainer stands. `/herbf trainer feralas` names a
  zone. The chat says by itself, once a session, when a rank can be learned.
- **On entering a zone**, one line in chat says how many of its patches lie within your skill and
  what grows there. A switch in the settings turns it off.
- **After an update**, one line in chat says what the new version brings.

Everything is judged herb by herb: one herb above your skill never hides the others.

Without Herbalism learned, every ring shows the rank of what grows there, the tooltips say once
that Herbalism is not learned, and the map's button says how many patches the zone has for when
it is.

## The button and the settings

Nothing of the add-on is on the map but a round button in the column at the map's left edge,
among the round buttons of Questie, RareScanner and GatherLite. It wears the client's own icon
for Herbalism, filling its ring as those add-ons' icons fill theirs. Hovering it names the
add-on, says your Herbalism skill and how much of the zone on the map lies within it, and what its
clicks do: a left click opens the settings, a right click switches the icons off and on, and a
click with Control held puts a waypoint on the nearest patch of the zone you are in, passing over
one you stand in already.

The settings are a page of the game's own options, where every other add-on's are: the game
menu, Options, Add-ons, Herb Forever. `/herbf` on its own and `/herbf options` open the options
on that page. Its controls are the client's own, in three parts:

- **Map**: *Icons on the map*, *Only what I can pick*, the sliders *Icon size* and *Icon
  opacity*, *Icons on the minimap*, *Also on continent and world maps*.
- **Route**: a dropdown with *Off*, *To raise your skill* and *To one herb*, and *Herb*,
  *Best available* or one of the herbs, by the name the client gives it and the skill it takes.
- **Messages**: *Say a zone's patches on entering it*, *Remember the nodes the mouse finds*.

The mouse over any of them shows what it does, a sentence a line; the first tells the colours of
the rings. The two dropdowns change what `/herbf route` and `/herbf kind` change, and the chat
says the same as the commands do. Nothing is drawn on the map for the settings: the map opens
with the button alone.

The button joins the stack those add-ons keep their round buttons in when the library that
stacks them is loaded (it comes with Questie and with RareScanner), and stands just under the
map's own pin button when it is not.

## Follow a route with the map closed

Type `/herbf guide 5` to replace your current waypoint with the first stop. The guide uses the
route type you selected. If routes are off, it plans a skill trip without changing your settings.
With map icons enabled, the map numbers the stops and highlights the current number in gold.

Travel to the marker yourself. Within 20 yards, the arrow moves to the next stop. Chat shows
your progress, such as `[2/5]`. The route ends after the last stop. If a location is inaccessible,
use `/herbf skip`. Use `/herbf stop` to end the trip early. Neither command changes a separate
waypoint you placed yourself.

Guidance pauses in combat and on flights. Changing zones or route type, choosing a one-off
waypoint, or replacing the marker ends the trip. Only one waypoint can be active across add-ons.
The itinerary lasts for this session. After a reload, a remaining marker acts as a single waypoint.

## Commands

`/herbf` on its own opens the add-on's page in the game's options. `/herbforever` is the same
command. English and Spanish words both work, on a client in any language.

| Command | Effect |
|---|---|
| `/herbf show` · `/herbf mostrar` | turn the icons on |
| `/herbf hide` · `/herbf ocultar` | turn the icons off |
| `/herbf filter within` · `/herbf filtro disponibles` | show only what you can pick (default) |
| `/herbf filter all` · `/herbf filtro todos` | show every herb |
| `/herbf route skill` · `/herbf ruta nivel` | route for raising your skill |
| `/herbf route kind` · `/herbf ruta tipo` | route for one herb |
| `/herbf route off` · `/herbf ruta no` | no route |
| `/herbf kind dreamfoil` · `/herbf tipo hojasueño` | which herb; `auto` picks the best you can pick |
| `/herbf map` · `/herbf mapa` | switch the world map icons on or off |
| `/herbf minimap` · `/herbf minimapa` | toggle minimap icons |
| `/herbf waypoint` · `/herbf marcador` | waypoint to the nearest patch in your zone that you are not standing in |
| `/herbf next` · `/herbf siguiente` | mark the next stop in your current zone, even with the map closed. With routes off, plan one skill stop without changing settings |
| `/herbf guide 5` · `/herbf guia 5` | start a guided trip with up to five stops. Choose 3–12 or omit the number for your usual route length |
| `/herbf skip` · `/herbf saltar` | move the marker to the next stop |
| `/herbf stop` · `/herbf parar` | end this trip and clear its marker |
| `/herbf save` · `/herbf guardar` | put the herb under the mouse on the map |
| `/herbf where swiftthistle` · `/herbf donde swiftthistle` | where gathering gives an item |
| `/herbf where dreamfoil` · `/herbf donde hojasueño` | where a herb grows |
| `/herbf where Durotar` | a zone's patches, and how many are within your skill |
| `/herbf where skill` · `/herbf donde habilidad` | where to raise your skill now |
| `/herbf where trainer` · `/herbf donde instructor` | where to learn the next rank of Herbalism |
| `/herbf trainer feralas` · `/herbf instructor feralas` | the same, in a zone |
| `/herbf status` · `/herbf estado` | what loaded, your skill, library versions, errors on record |
| `/herbf errors` · `/herbf errores` | the error log; with `clear` (Spanish `borrar`) it is emptied |
| `/herbf refresh` · `/herbf actualizar` | read everything in again |
| `/herbf options` · `/herbf opciones` | open the add-on's page in the game's options |
| `/herbf help` · `/herbf ayuda` | list the commands |

The list the help prints is in the client's language, with the English and the Spanish words.
`find`, `buscar`, `where` and `donde` are the same command. It takes the name of an herb in every
language of the game, as the client shows it, written whole, `Dreamfoil`, `Hojasueño`,
`Traumblatt`, `Снолист`, `夢葉草`, or by part of it. Or it takes part of the name of anything a
herb gives (`swiftthistle`, `seeds`), as the client shows it in the character's language, with or
without accents. It answers with the zones that give the most of it, up to eight, each with how
large a share of the gatherings there give it and in how many patches, and opens the map of the
first: the zones are ordered by the two together, so a zone with a smaller share may come first
when it has many more patches. A zone's name in the chat is a link: click it to open that zone's
map.

A zone answers to its name, with or without its marks: `where ungoro` finds Un'Goro Crater. A
plural that names nothing is tried without its ending. A word is taken in a fixed order: an item;
then a zone, for a place is asked for by its name before the herbs named after it; then a herb.

In combat none of this opens the map. The chat says so, and the zones are still listed.

`where skill` goes by the rule the tooltips use for skill-ups: a herb within 25 of your skill is
the best teacher, one within 75 still teaches. That is the rule of thumb behind the colours of a
herb's skill line, orange for a skill-up every time, yellow often, green seldom and grey never;
the game publishes no number for where one colour ends, so the lines are drawn at 25 and at 75.
What teaches in a patch is the hardest herb there that you can pick. The zones are listed by how
many of their patches hold the best teachers, and the list ends with the lowest herb you cannot
pick yet, the skill it takes and where it lives.

## If something goes wrong

Whatever fails in the add-on is written down: the time, the version, the handler or script it
happened in, and the error. The last thirty are kept in the saved settings, so they survive a
reload, and the game's own error handler is told as well. `/herbf errors` prints them, one to a
line, and `/herbf status` gives the count and the last three. A report of what went wrong is
worth that list.

## Where the data comes from

- **Wowhead's database for WoW: Forever**: the pages of the game's herbs, read on 2026-12-16,
  2026-12-17 and 2026-12-18, which keep players' own counts of where each stands on every map and
  of what gathering it gives, with how likely each result is; and its lists of objects in each
  language, for the names of the herbs. Every object of a herb is read: Peacebloom, for one, is
  one object in the starting zones and another in The Barrens, with spawn points of its own.
  Its list of the trainers of Herbalism in WoW: Forever, read on 2026-12-19, says who teaches and
  which side each serves.
- **GatherLite**, by Wuild (<https://www.curseforge.com/wow/addons/gatherlite>), MIT License: the
  table of spawn points of WoW: Forever that it ships, made from the same pages of Wowhead; a
  point of it is in where the page read here did not show one.
- **pfQuest**: where each trainer of Herbalism that the classic game had stands, and its names
  of herbs and trainers in other languages, where Wowhead has none.
- **cMaNGOS classic-db**: what gathering gives where a page of Wowhead shows nothing of it, for a
  herb that has always been in the game; and, from its trainer tables, who teaches Herbalism, what
  each rank asks in skill and in level, and what it costs.
- **World of Warcraft: Forever** client tables, build 1.60.1.70205: map IDs, the zone names in
  every client language, and the skill each herb takes.

A gathering recorded twice, within half a percent of the map of another of the same herb, counts
once. The spawn points were grouped into patches so that each one sits within 1.2% of its map of
its icon: herbs stand still, so a patch is far finer than a skinning area, about what one icon
covers at the usual size, so that two icons never stand for one place. Where the classic
tables and Forever's disagree on what gathering gives, Forever's own record, Wowhead's, wins. See
`THIRD_PARTY_NOTICES.md`.

Two herbs of Forever's own, Wilting Dreamfoil and Wilting Mountain Silversage, have neither a
spawn point nor a record of what gathering gives yet, and are left out.

The trainers are 31, those on Wowhead's list of the trainers of Herbalism in WoW: Forever. Each
is by the side the list says it serves: the Alliance, the Horde or both. The 22 the classic
database knows stand at pfQuest's point, checked against the standing position the database has
for the same trainer; the 9 new in Forever stand where their own page in Wowhead's database
has them. A trainer that does not teach every rank has the spells of those it teaches: each Junior
Herbalism Trainer of the starting zones teaches Apprentice only, and `/herbf where trainer`
lists those that teach the rank the character learns next. `tools/build_nodes.py` does all this
and says when a trainer lacks a point.

The interface speaks every language of the game: English, German, Spanish (of Spain and of
Mexico), French, Italian, Korean, Portuguese, Russian and Chinese, Simplified and Traditional.
Names come from the game first: an herb is named as the client names it, an item as the client
names it, the profession and its ranks as the client names their spells. Where the client does
not answer, the add-on's own names stand in: for eight languages it carries the names of 34 to 42
of its herbs and of its 22 trainers, from Wowhead's lists and pfQuest; the 9 new in Forever keep
their English name there. Italian takes English names, for no source has the names of the herbs
in Italian; Mexican Spanish takes those of the Spanish of Spain. Where no source has an herb's
name in a language, its English name stands: Wowhead shows a name in brackets where it has no
translation for it.

## Trying it in game

Written for WoW Forever (`Interface: 16001`). This is what to look at first, in this order;
anything that goes wrong is worth a report with `/herbf status` and what the game printed.

1. In the list of add-ons, Herb Forever has its own icon, a leaf in a ring of four colours, and
   its notes in the client's language. After logging in, the chat says
   `Herb Forever: 1.2.1 ready: 9252 herb patches in 42 zones. Type /herbf for options.`, and
   nothing about zones that were not found; on a character that last played an earlier version,
   one line more says what 1.2.1 brings. `/herbf status` begins `Version 1.2.1, client locale
   enUS` (on a Spanish client, `Versión 1.2.1, idioma del cliente esES`), says
   `Zones: 42 loaded with 9252 patches, 0 not found on this client`, lists the switches, four
   libraries, each with a version number, and `Errors on record: 0, 0 of them from this version`.
2. Open the map of the zone you are in. Icons carry coloured rings. Hover for a tooltip, left-click
   for the window with the herbs, right-click for a waypoint on the patch: the arrow at the top of
   the screen leads to it. Zoom and pan: the icons stay on their places. Change zone on the map
   and come back: the icons are back, whole. With OpenMap installed, its seamless map shows the
   icons of the zones next to this one too, and they follow as the map is panned.
3. `/herbf route skill`. A line runs from where you stand through several patches and follows
   pans and zooms. Walk on with the map open: the line's start follows you; come to the
   first patch and it leaves the route, which goes on to the next in their order.
   `/herbf route off` removes it. With OpenMap installed the line lies where its icons are, on its
   map too.
4. The minimap shows icons for the patches near you. `/herbf map` takes the icons off, and with
   them these and the route; `/herbf route skill` then says why nothing is drawn, and
   `/herbf map` brings everything back.
5. Zoom out to the continent, then to the world map: the patches are small dots there, each on
   the part of the world map its continent occupies. If the continents show dots but the world
   map shows none, the chat says so. This rests on how the client answers a question no add-on had
   asked it before Skin Forever did, so it is among the first things to look at.
6. Put the mouse over a herb where the map has no patch: the chat names it as found, and an icon
   appears. Change a setting, then `/reload`: the setting and the find are still there.
7. In a capital city, open the map: it stays on the city. With a route switched on, that of the
   zone outside is drawn when that zone's map opens, from the city's gate.
8. On the map's left edge, in the column of round buttons, there is one more, with the game's
   icon for Herbalism, and nothing else of the add-on. Hovering it names the add-on, your
   Herbalism skill, and the zone as "58 of 58 patches within your skill". Press it: the game's
   options open on the add-on's page, among the other add-ons', with *Herb Forever* chosen at the
   left. The page has three parts, Map, Route and Messages: four switches and two sliders under
   Map, two dropdowns under Route and two switches under Messages, each with its name at its left.
   Keep the mouse a moment over each: a tooltip beside the control says in a sentence what it
   does, and nothing of it is cut off by the edge of the screen. Move *Icon size*: the icons
   behind shrink and grow. Close the options: the map is as it was, with the button alone.
9. Right-click that button: the icons leave the map and the chat says so; the options do not
   open. Right-click again: they are back. Hold Control and click it: a waypoint is set on the
   nearest patch of the zone, and the button's tooltip says so.
10. Hover an icon: the second line of the tooltip says what the herbs there give, and each herb's
    line ends with what gathering it gives, like `Peacebloom 1-3` or `Mageroyal 1-3, Swiftthistle
    21%`. A patch of one of the newest herbs, Dreamroot in Ashenvale for one, says `nothing on
    record`: no table of what it gives exists yet.
11. `/herbf where swiftthistle`: the chat says where gathering gives Swiftthistle, lists up to
    eight zones, the one that gives the most first, each with a share and its patches, and the map
    of the first opens. Click the name of another: its map opens, and nothing else shows for the
    click. On a Spanish client, `/herbf donde loto purpura` finds Purple Lotus by its Spanish
    name, without its accent.
12. `/herbf where dreamfoil`: the chat names the herb, lists the zones with the most patches first,
    and the map of the first opens. `/herbf where Durotar` answers with Durotar's patches. On a
    Spanish client, `/herbf donde hojasueño` finds Dreamfoil by its Spanish name.
13. `/herbf where skill`: the chat names your skill, the zones whose herbs teach you most, and the
    herb that opens next with the skill it takes and where it lives, and opens the map of the
    first. `/herbf where` alone says what a name can be.
14. `/herbf where trainer`: the first line says your skill and what the next rank takes; then
    the trainers your side can learn that rank from, one a line. Click one: the map opens where
    that trainer stands. This rests on the client's own links for places; if a click does nothing,
    that is worth a report.
15. `/herbf help`: thirteen lines, in the client's language, each saying what its command does.
    `/herbf` on its own: the game's options open on the add-on's page, and nothing is printed.
16. Shift-right-click an icon: the chat box opens with a line, "Herbs at Durotar (52, 42):" and
    what the herbs there give. Press Enter to say it, click the link in it: the map opens on the
    place. A right-click without Shift still sets the waypoint.
17. On a client that is not in English or Spanish: the line on loading, the tooltips, `/herbf
    help` and the page in the options are all in the client's language, the names of the herbs in
    the tooltips are the client's own, and `/herbf where` followed by a herb's name in that
    language finds it. If a word of the add-on shows in English where it should not, `/herbf
    status` names the client's locale in its first line, and that is worth a report.
18. Walk into a zone that has herbs: one line in chat, like "Durotar: 58 of 58 patches within
    your skill: Peacebloom, Silverleaf, Earthroot, Mageroyal, …". Nothing is said at login, nor in
    a zone without herbs. Untick *Say a zone's patches on entering it* in the options: no line on
    the next zone.
19. On a character that has the skill for a rank it has not learned, one line at login says a
    trainer teaches it now.

## License

GPL-3.0-or-later. See `LICENSE`.
