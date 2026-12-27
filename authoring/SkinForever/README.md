# Skin Forever

Shows where skinnable beasts live in **World of Warcraft: Forever**: one icon per herd area on the
world map and the minimap, with each creature's level, the Skinning skill it needs and what its
skin gives. It is an independent rewrite of
[Skinning Forever](https://www.curseforge.com/wow/addons/skinning-forever) by
ELcomePiedrasVolador, built on its data, added to from three more sources, and kept under the
same licence (GPL-3.0-or-later).

**Status: checked offline.** Every file is compiled with Lua 5.1, the version the game uses, and
281 scenarios run the add-on against a stand-in for the game client: loading, the map icons and
where they sit on zone, continent and world maps and on the seamless map of OpenMap, routes, the
minimap, discoveries, tooltips, the settings page and what each setting says to the mouse, the
commands, what a skin gives, the lookups of a leather, a beast and a zone, the line said on
entering a zone, the trainers and when a rank can be learned, sharing a place, the line said after
an update, a count of one in the singular, the links in chat on a client that has link handlers
and on one that has not, a character without Skinning, combat, and the error log, in English; then
a session on a client in each of the ten other languages of the game, that every word comes from
that language, that every line fits in a line of chat, and that the lookups, the page and the
commands work in it. None of that is the real game, and the stand-in lays nothing out on screen,
so it cannot show where a frame or a piece of text ends up. A checklist for trying it in game is
at the end.

## Install

1. Install it with the CurseForge app, or by hand: copy the `SkinForever` folder into the Forever
   client's `Interface/AddOns` folder.
2. Check that `AddOns/SkinForever/SkinForever.toc` exists.
3. Restart the game (or type `/reload`) and make sure the add-on is ticked in the add-on list.
   The first time it loads, one line in the chat says where to begin.

No other add-on is needed. It can be installed next to the original Skinning Forever without
conflict, and the discoveries that one had saved are carried over the first time this add-on loads.

## What it does

- **Every skinnable beast of WoW: Forever, and only those.** 991 creatures, each checked against
  Wowhead's list of the skinnable in Forever and the skins its players have on record. The lists
  the add-on grew from were a hunter's, of beasts that can be tamed: their 77 spiders, 31 vultures
  and buzzards, 25 crabs, 14 owls and hawks and 21 more cannot be skinned in Forever, and are gone.
  21 creatures that the old lists lacked are in, six Frenzy fish and 12 creatures new in Forever
  among them. 851 of the 991 have spawn points; the others are in instances or where the spawn
  data has nothing, and still answer to a mouse-over.
- **One icon per herd area.** 1,923 areas across 48 zones, from 26,790 spawn points, each with
  every creature found there. The icons are small by default, 14 pixels in a 20-pixel ring, and
  the settings' size setting scales them from 65% to 230%. At 140% they are the size they had up
  to 2.5.0. Inside the ring is the game's own icon of Skinning, the one the button by the map
  wears.
- **Coloured rings.** The ring around an icon is the leather you can skin there right now: pale
  for Light, green Medium, blue Heavy, orange Thick, red Rugged. A grey, dimmed icon sits
  entirely above your skill. The tooltip of the settings' first switch tells these colours.
- **What a skin gives.** From players' own loot counts: a creature's line names the likeliest
  results with their chances ("Ruined Leather Scraps 60%, Light Leather 40%"), and a place's
  summary says what the skins there give on the whole. Where the creature's page in Wowhead's
  database for WoW: Forever was read (60 creatures), its own Skinning list is what is
  said, whole and as it stands today; every creature has results on record.
- **Hover for the details.** A tooltip lists each creature with its level, required skill and
  what its skin gives; creatures you can skin come first.
- **Click for more.** Left-click opens a window with every creature's 3D model; a click on a
  creature in it says in chat where it lives, and opens the map of the zone with the most of it.
  Right-click on the icon puts the client's waypoint marker on the area, and the arrow at the top
  of the screen leads there; on arrival the marker goes away by itself. (One put where you
  already are stays: there was no way to it.) With Shift held, a right-click puts the place
  into the chat box, as a link that shows it on the map of whoever clicks it, the player or
  anyone it is said to.
- **Minimap icons** for the areas of the zone you are in. They take the size and the opacity
  settings, as the map's icons do, and go with them when the icons are switched off.
- **Zoomed out.** On a continent's map and on the world map the same areas are small dots in the
  colour of their leather, to take a whole continent in at a glance. They answer the mouse like
  the icons do, and a switch in the settings turns them off.

  Two zones are left out of the zoomed-out maps: Alterac Valley and Zephras Isle. The client keeps
  each of them in a space of its own, which the world map has no part for. Their areas are on
  their own zone maps as usual.
- **With OpenMap's map.** OpenMap draws one seamless map, with the zones next to the one you look
  at on screen with it. Their areas have their icons on it too, and they follow as the map is
  panned; zoomed out far enough they are dots, where the dots are switched on.
- **Routes.** A skill-up route joins the hardest creatures you can skin; a leather route joins the
  areas of one leather. The line begins where you are standing and follows you as you walk, or
  begins at the city's gate when you are in a capital. Stormwind, Darnassus, Undercity and
  Thunder Bluff have areas of their own in Forever, and routes of their own on their maps. An area
  you reach leaves the route, which goes on to the next ones in their order: a skill point does
  not make the line jump. Typing
  the route command again plans it anew from where you stand, and it never leads into the
  area you are standing in. It is drawn as a real line that follows pans and zooms, between the
  places the icons are at, on the client's map and on OpenMap's; switched off with them, since the
  icons' switch says that nothing is drawn then.
- **World tooltips.** Beasts you mouse over show level, required skill, the three likeliest
  results of skinning it and whether you can skin them.
- **Where does it come from?** `/skinf where` ranks the zones by how much of a leather, or of
  anything a skin gives, the beasts there give, and opens the map of the first. The leather is
  named in any of the game's languages. `/skinf where` on its own says what a name can be.
- **Where does a beast live?** `/skinf where boar` lists the zones that hold beasts with that in
  their name, the ones with the most areas first, and opens the map of the first. A zone answers
  to its name too: `/skinf where Durotar` says how many areas it has and how many are within your
  skill.
- **Where do I raise my skill?** `/skinf where skill` names the zones whose beasts still teach
  you something, the best first, and the zone that opens up next.
- **Where do I learn the next rank?** `/skinf where trainer` says what the next rank of Skinning
  takes and lists the trainers your side can learn that rank from, a line each; every line is a
  link that opens the map where that trainer stands. `/skinf trainer feralas` names a zone. The
  chat says by itself, once a session, when a rank can be learned.
- **On entering a zone**, one line in chat says how many of its areas lie within your skill and
  what leather is there. A switch in the settings turns it off.
- **After an update**, one line in chat says what the new version brings.
- **Discoveries.** A beast you skin that is not in the data is saved and appears on the map.

Everything is judged creature by creature: one beast above your skill never hides the others.

Without Skinning learned, every ring shows the leather its area gives, the tooltips say once that
Skinning is not learned, and the map's button says how many areas the zone has for when it is.

## The button and the settings

Nothing of the add-on is on the map but a round button in the column at the map's left edge,
among the round buttons of Questie, RareScanner and GatherLite. It wears the client's own icon
for Skinning, filling its ring as those add-ons' icons fill theirs. Hovering it names the add-on,
says your Skinning skill and how much of the zone on the map lies within it, and what its clicks
do: a left click opens the settings, a right click switches the icons off and on, and a click
with Control held puts a waypoint on the nearest area of the zone you are in, passing over one you
are standing in already. While the icons are switched off the button is dimmed, and under the
mouse it says so: a map without icons is most often that, and one right click brings them back.

The settings are a page of the game's own options, where every other add-on's are: the game
menu, Options, Add-ons, Skin Forever. `/skinf` on its own and `/skinf options` open the options
on that page. Its controls are the client's own, in three parts:

- **Map**: *Icons on the map*, *Only what I can skin*, the sliders *Icon size* and *Icon
  opacity*, *Icons on the minimap*, *Also on continent and world maps*.
- **Route**: a dropdown with *Off*, *To raise your skill* and *To a leather*, and *Leather*,
  *Best available* or one of the five leathers, by the name the client gives them.
- **Messages**: *Say a zone's areas on entering it*.

The mouse over any of them shows what it does, a sentence a line; the first tells the colours of
the rings. The two dropdowns change what `/skinf route` and `/skinf leather` change, and the chat
says the same as the commands do. Nothing is drawn on the map for the settings: the map opens
with the button alone.

The switches are kept in the saved settings, from one session to the next and through an update.
While the icons are off, one line in chat says so as the add-on loads: "The icons are switched
off. Right-click the skinning button on the map, or type /skinf show, and they are back." `/skinf
status` lists each switch, on or off.

The button joins the stack those add-ons keep their round buttons in when the library that
stacks them is loaded (it comes with Questie and with RareScanner), and stands just under the
map's own pin button when it is not.

## Follow a route with the map closed

Type `/skinf guide 5` to replace your current waypoint with the first stop. The guide uses the
route type you selected. If routes are off, it plans a skill trip without changing your settings.
With map icons enabled, the map numbers the stops and highlights the current number in gold.

Travel to the marker yourself. Within 20 yards, the arrow moves to the next stop. Chat shows
your progress, such as `[2/5]`. The route ends after the last stop. If a location is inaccessible,
use `/skinf skip`. Use `/skinf stop` to end the trip early. Neither command changes a separate
waypoint you placed yourself.

Guidance pauses in combat and on flights. Changing zones or route type, choosing a one-off
waypoint, or replacing the marker ends the trip. Only one waypoint can be active across add-ons.
The itinerary lasts for this session. After a reload, a remaining marker acts as a single waypoint.

## Commands

`/skinf` on its own opens the add-on's page in the game's options. `/skinforever` is the same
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
| `/skinf waypoint` · `/skinf marcador` | waypoint to the nearest area in your zone that you are not standing in |
| `/skinf next` · `/skinf siguiente` | mark the next stop in your current zone, even with the map closed. With routes off, plan one skill stop without changing settings |
| `/skinf guide 5` · `/skinf guia 5` | start a guided trip with up to five stops. Choose 3–12 or omit the number for your usual route length |
| `/skinf skip` · `/skinf saltar` | move the marker to the next stop |
| `/skinf stop` · `/skinf parar` | end this trip and clear its marker |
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

The list the help prints is in the client's language, with the English and the Spanish words.
`where` takes the name of a leather in every language of the game: written whole, `Light Leather`,
`Cuero ligero`, `Leichtes Leder`, `Тонкая кожа`, `輕皮`, and where it is written in Latin
letters, by its telling word alone (`light`, `ligero`, `leichtes`). Or it takes part of the name of
anything a skin gives (`devilsaur`, `turtle`, `scale`), as the client shows it in the character's
language, with or without accents. `find` and `buscar` are the same command. It answers with the
zones that give the most of it, up to eight, each with how large a share of
the skins there give it, the levels of the beasts that give it and in how many areas, and opens
the map of the first. The zones are ordered by share and areas together, so a zone with a
smaller share may come first when it has many more areas; the first line of the answer says
so. A zone's name in the chat is a link: click it to open that zone's map.

A beast answers to its name as well, in the client's language, in English or in Spanish, and to
part of it: `where boar` names the beasts found and lists every zone that holds one of them, the
zone with the most areas first, each with its areas, how many of them are within your skill and the
levels of those beasts; the map of the first opens. A zone answers to its name, with or without its
marks: `where ungoro` finds Un'Goro Crater. A plural that names nothing is tried without its
ending: `where crocolisks`. A word is taken in a fixed order: a leather, or anything a skin gives
where any does; then a zone, for a place is asked for by its name before the beasts named after it,
`where durotar` being Durotar and not the Durotar Tiger; then a beast. A thing that no skin on any
map gives is not an answer where a beast is called by the word, so `where tiger` is answered with
tigers and not with the Primal Tiger Leather that is nowhere skinned.

In combat none of this opens the map. The chat says so, and the zones are still listed.

  It goes by what you can skin. Rares and elites are left out unless only they give the item, as
  the devilsaurs do, and beasts above your skill are counted only when nothing else gives it; the
  chat says so when it happens. A few things are given only by beasts no map shows, Core Leather
  among them, and the command says that too.

`where skill` goes by the rule the tooltips use for skill-ups: a beast within 25 of your skill is
the best teacher, one within 75 still teaches. That is the rule of thumb behind the colours of a
corpse's "Skinnable" line, orange for a skill-up every time, yellow often, green seldom and grey
never; the game publishes no number for where one colour ends, so the lines are drawn at 25 and
at 75. What teaches in an area is the hardest beast there
that you can skin. The zones are listed by how many of their areas hold the best teachers, with
their levels and how many areas are at your level, and the list ends with the zone where the
lowest beast you cannot skin yet lives, and the skill it takes.

## If something goes wrong

Whatever fails in the add-on is written down: the time, the version, the handler or script it
happened in, and the error. The last thirty are kept in the saved settings, so they survive a
reload, and the game's own error handler is told as well. `/skinf errors` prints them, one to a
line, and `/skinf status` gives the count and the last three. A report of what went wrong is worth
that list.

## Where the data comes from

Six sources are joined, creature by creature and point by point:

- **Skinning Forever**, the add-on this one is a rewrite of: the beasts that double as hunter
  pets, 590 of them, with their spawn points. The 168 of them that cannot be skinned in WoW
  Forever are left out.
- **Skin to Win**, from Wowhead's WoW Forever database: every beast players have skinned on
  record, 548 more, and what a skin of 969 creatures gives with how likely each result is. Its
  chances are read from the item pages' "Skinned from" lists, which do not name every creature.
- **Wowhead's** own list of the skinnable in WoW Forever: what can be skinned there, which every
  creature is checked against, and 21 creatures that no other source has, with their levels and
  zones.
- **Wowhead's** pages of the creatures in WoW Forever: read on 2026-12-18 and 2026-12-19, and
  again from 2026-12-21 to 2026-12-27, now 205 of them. They say where a beast stands where no
  other source has it: in Mount Hyjal, Zephras Isle, Riverglades and Shen'dralas and in places of
  the older zones, from players' own counts; where a page shows a beast beyond every area the
  other sources have, there too. And the list each page makes for its Skinning tab says what a
  skin gives for the 114 creatures whose page was read, whole and as it stands today.
- **pfQuest**: spawn coordinates per zone, the names of its creatures and trainers in eight
  languages, and where each trainer of Skinning that the classic game had stands.
- **cMaNGOS classic-db** and the Forever client's own tables (build 1.60.1.70205): levels, ranks,
  models, map IDs and zone names, and the names of Skinning and of the leathers in every
  language, which the strings follow; and, from the database's trainer tables, what each rank asks
  in skill and in level, and what it costs.

The source tables were tidied before use. 77 spawn groups that contradicted their zone (level 8
bats in the Western Plaguelands, level 39 coyotes in Dun Morogh) were dropped. pfQuest's points
were laid next to Skinning Forever's as a check: the two agree on 649 of the 654 groups they
share, and 386 groups took further points from them. The points were grouped into herd areas so
that each one sits within 5% of the zone width of its icon. See `THIRD_PARTY_NOTICES.md`.

The trainers are 23, those on Wowhead's list of the trainers of Skinning in WoW: Forever. Each is
by the side the list says it serves: the Alliance, the Horde or both. The 15 the classic database
knows each teach all four ranks, and stand at pfQuest's point, checked against the standing
position the database has for the same trainer, which the client's map tables turn into a point on
a map. The two agree on 12 of the 15. Where they do not, pfQuest's is kept: checked against the
game, it was the right one. Two more points of pfQuest's were left out, one the same place seen on
a wider map and one the database does not have. The 8 new in Forever stand where their own page in
Wowhead's database has them; each Junior Skinning Trainer of the starting zones teaches Apprentice
only, and `where trainer` lists the trainers that teach the rank the character learns next. The
spells of the ranks are those the trainers of Forever teach: the client names each of them just
"Skinning", so the strings name the ranks. `tools/build_trainers.py` does all this and stops
should a trainer lack a point, or stand on a map the add-on does not name.

The map library the add-on ships with, HereBeDragons 2.0 r35, carries the right numbers for this
client's world map. The add-on does not rely on them alone. The first time the world map is
opened, it asks the client what each part of that map corresponds to and hands the answer to the
library. Run against the client's real map tables, that reading gives the library's own numbers.
If on some client the answer does not make sense, nothing is drawn on the world map rather than
dots in the wrong places.

Left without an argument, `filter`, `route` and `leather` each switch to their next setting.

The interface speaks every language of the game: English, German, Spanish (of Spain and of
Mexico), French, Italian, Korean, Portuguese, Russian and Chinese, Simplified and Traditional.
Names come from the game first: a creature is named as the client names it, a leather as the
client names the item, the profession as the client names the skill. Where the client does not
answer, the add-on's own names stand in: for eight languages it carries the names of 874 of its
creatures and of its 15 trainers of the classic game, from pfQuest; Italian and Mexican Spanish
take English there, and the 8 trainers new in Forever are named in English in every language.
Zone names are always the client's. The ranks are named by the strings, each with the word the
game gives it, for the client calls the spell of every rank just "Skinning". The names the strings
give the profession and the leathers in each language are the game's own, read from the client's
tables; `tools/check_game_names.py` holds them against those tables again, and checks that the
client knows each spell of the ranks.

## Trying it in game

Written for WoW Forever (`Interface: 16001`). This is what to look at first, in this order;
anything that goes wrong is worth a report with `/skinf status` and what the game printed.

1. In the list of add-ons, Skin Forever has its own icon, a skinning knife in a ring of five
   colours, and its notes in the client's language. After logging in, the chat says `Skin Forever:
   2.16.0 ready: 1923 skinning areas in 48 zones. Type /skinf for options.`, and nothing about
   zones that were not found; on a character that last played an earlier version, one line more
   says what 2.16.0 brings. `/skinf status` begins `Version 2.16.0, client locale enUS` (on a
   Spanish client, `Versión 2.16.0, idioma del cliente esES`), lists four libraries, each with a
   version number, and `Errors on record: 0, 0 of them from this version`.
2. Open the map of the zone you are in. Icons carry coloured rings. Hover for a tooltip, left-click
   for the window with the creatures and their models, right-click for a waypoint on the area: the
   arrow at the top of the screen leads to it. Zoom and pan: the icons stay on their places.
   With OpenMap installed, its seamless map shows the icons of the zones next to this one too,
   and they follow as the map is panned.
3. `/skinf route skill`. A line runs from where you stand through several areas and follows pans
   and zooms. Walk on with the map open: the line's start follows you; come to the first area
   and it leaves the route, which goes on to the next in their order. `/skinf route off`
   removes it. With OpenMap installed the line lies where its icons are, on its map too.
4. The minimap shows icons for the areas near you. `/skinf map` takes the icons off, and with
   them these and the route; `/skinf route skill` then says why nothing is drawn, and
   `/skinf map` brings everything back.
5. Zoom out to the continent, then to the world map: the areas are small dots there, each on the
   part of the world map its continent occupies. If the continents show dots but the world map
   shows none, the chat says so. (Alterac Valley and Zephras Isle are not among them, by the
   client's doing.) This is the one thing here that rests on how the client answers
   a question no add-on had asked it before, so it is the first thing to look at.
6. Skin a beast that is not in the data: the chat names it as discovered, and an icon appears.
   Change a setting, then `/reload`: the setting and the discovery are still there.
7. In a capital city, open the map: it stays on the city. Stormwind, Darnassus, Undercity and
   Thunder Bluff show their own areas, and a route inside; with a route switched on, that of the
   zone outside is drawn when that zone's map opens, from the city's gate.
8. On the map's left edge, in the column of round buttons, there is one more, with the game's
   icon for Skinning, and nothing else of the add-on. Hovering it names the add-on, your Skinning
   skill, and the zone as "38 of 42 areas within your skill". Press it: the game's options open
   on the add-on's page, among the other add-ons', with *Skin Forever* chosen at the left. The
   page has three parts, Map, Route and Messages: six switches and sliders under Map, two
   dropdowns under Route and one switch under Messages, each with its name at its left. Keep the
   mouse a moment over each: a tooltip beside the control says in a sentence what it does, and
   nothing of it is cut off by the edge of the screen. Move *Icon size*: the icons behind shrink
   and grow. Close the options: the map is as it was, with the button alone.
9. Right-click that button: the icons leave the map, the button is dimmed and the chat says so;
   the options do not open. Under the mouse the button now says it is switched off, and `/skinf
   status` lists each switch as off. Right-click again: the icons are back and the button is lit.
   Hold Control and click it: a waypoint is set on the nearest area of the zone, and the button's
   tooltip says so.
10. Hover an icon: the second line of the tooltip says what the skins there give, with
    percentages, and each creature's line ends with what its skin gives. Level 1 hares are in
    the data: the client's loot tables let them be skinned on Forever, and players have. If they
    cannot be where you play, that is worth a report.
11. `/skinf where devilsaur`: the chat names Devilsaur Leather, says that only elite beasts give
    it, lists Un'Goro Crater with a share, the levels 54–56 and the number of areas, and the map
    opens on it. `/skinf where rugged` lists up to eight zones, the one with the most first; click
    the name of one of them and its map opens, and nothing else shows for the click. On a Spanish
    client, `/skinf donde escorpido` finds
    the Heavy Scorpid Scale by its Spanish name. `/skinf where core` says that no beast on any map
    gives Core Leather.
12. `/skinf where skill` (Spanish `/skinf donde habilidad`): the chat names your skill, the zones
    whose beasts teach you most with their levels, and the zone that opens next with the skill it
    takes, and opens the map of the first. `/skinf where` alone says what a name can be.
13. `/skinf help`: fourteen lines, in the client's language, each saying what its command does.
14. `/skinf opciones` opens the game's options on the add-on's page. Left-click an area's icon for
    its window, then press Escape: the window closes and the map stays. On a character without
    Skinning, the rings are still in the colours of the leathers, the tooltips say "Skinning not
    learned", and the map's button says "N areas, for when you learn Skinning".
15. A zone map with tan ground, the Barrens or Durotar: the game's icon of Skinning stands out
    inside each ring.
16. `/skinf` on its own: the game's options open on the add-on's page, and nothing is printed.
    `/skinf help` still prints the list.
17. `/skinf where boar`: the chat names the beasts found and lists the zones with the most areas
    first, and the map of the first opens. `/skinf where Durotar` answers with Durotar's areas. On
    a Spanish client, `/skinf donde jabalí` finds the boars by their Spanish name.
18. Left-click an area's icon, then click a creature in the window: the window closes, the chat
    says where that creature lives, and the map of the zone with the most of it opens.
19. With the map of a zone open, set *Route* in the options to *To a leather* and *Leather* to
    *Rugged Leather*: the chat says `Leather route on: Rugged Leather. /skinf route off ends it.`,
    and the route is drawn on the map. The leathers in that dropdown are named as the client
    names the items.
20. On a client that is not in English or Spanish: the line on loading, the tooltips, `/skinf help`
    and the page in the options are all in the client's language, the names of the beasts in the
    tooltips are the client's own, and `/skinf where` followed by a leather's name in that
    language finds it. If a word of the add-on shows in English where it should not, `/skinf status`
    names the client's locale in its first line, and that is worth a report.
21. Walk into a zone that has skinning areas: one line in chat, like "Durotar: 32 of 42 areas
    within your skill: Light Leather, Medium Leather." Nothing is said at login, nor in a zone
    without areas. Untick *Say a zone's areas on entering it* in the options: no line on the next
    zone.
22. `/skinf where trainer`: the first line says your skill and what the next rank takes; then
    the trainers your side can learn that rank from, one a line. Click one: the map opens where
    that trainer stands. This rests on the client's own links for places, the kind RareScanner
    sends to chat; if a click does nothing, that is worth a report.
23. Shift-right-click an icon: the chat box opens with a line, "Skinning area at [Zone 52, 42]:"
    and what the skins there give. Press Enter to say it, click the link in it: the map opens on
    the place. A right-click without Shift still sets the waypoint.
24. On a character that has the skill for a rank it has not learned, one line at login says a
    trainer teaches it now.

## License

GPL-3.0-or-later. See `LICENSE`.
