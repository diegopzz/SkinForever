# Skin Forever

Shows where skinnable beasts live in **World of Warcraft: Forever**: one icon per herd area on the
world map and the minimap, with each creature's level, the Skinning skill it needs and what its
skin gives. It is an independent rewrite of
[Skinning Forever](https://www.curseforge.com/wow/addons/skinning-forever) by
ELcomePiedrasVolador, built on its data, added to from three more sources, and kept under the
same licence (GPL-3.0-or-later).

**Status: checked offline.** Every file is compiled with Lua 5.1, the version the game uses, and
108 scenarios run the add-on against a stand-in for the game client: loading, the map icons and
where they sit on zone, continent and world maps, routes, the minimap, discoveries, tooltips, the
settings and what each of them says to the mouse, the commands, what a skin gives, the lookups of
a leather, a beast and a zone, the find box, the line said on entering a zone, the trainers and
when a rank can be learned, sharing a place, the line said after an update, a count of one in the
singular, the links in chat on a client that has link handlers and on one that has not, a
character without Skinning, combat, and the error log, in English and in Spanish.
None of that is the real game, and the stand-in lays nothing out on screen, so it cannot show
where a frame or a piece of text ends up. A checklist for trying it in game is at the end.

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
  among them. 716 of the 991 have spawn points; the others are in instances or where the spawn
  data has nothing, and still answer to a mouse-over.
- **One icon per herd area.** 1,612 areas across 41 zones, from 20,403 spawn points, each with
  every creature found there. The icons are small by default, a 14-pixel marker in a 20-pixel
  ring, and the settings' size setting scales them from 65% to 230%. At 140% they are the size
  they had up to 2.5.0. The pelt inside the ring is the first marker's, lightened and rimmed more
  widely, so that it stands out on dark ground and on tan.
- **Coloured rings.** The ring around an icon is the leather you can skin there right now: pale
  for Light, green Medium, blue Heavy, orange Thick, red Rugged. A grey, dimmed icon sits
  entirely above your skill. The settings, opened from the add-on's button on the map, hold a
  key to what each colour stands for.
- **What a skin gives.** From players' own loot counts: a creature's line names the likeliest
  results with their chances ("Ruined Leather Scraps 60%, Light Leather 40%"), and a place's
  summary says what the skins there give on the whole. For the 22 creatures nothing is on record
  for, which only Wowhead's list names, the leather of their level is said instead.
- **Hover for the details.** A tooltip lists each creature with its level, required skill and
  what its skin gives; creatures you can skin come first.
- **Click for more.** Left-click opens a window with every creature's 3D model; a click on a
  creature in it says in chat where it lives, and opens the map of the zone with the most of it.
  Right-click on the icon puts the client's waypoint marker on the area. With Shift held, a
  right-click puts the place into the chat box, as a link that shows it on the map of whoever
  clicks it, the player or anyone it is said to.
- **Minimap icons** for the areas of the zone you are in. They take the size and the opacity
  settings, as the map's icons do.
- **Zoomed out.** On a continent's map and on the world map the same areas are small dots in the
  colour of their leather, to take a whole continent in at a glance. They answer the mouse like
  the icons do, and a switch on the panel turns them off.

  Two zones are left out of the zoomed-out maps: Alterac Valley and Zephras Isle. The client keeps
  each of them in a space of its own, which the world map has no part for. Their areas are on
  their own zone maps as usual.
- **Routes.** A skill-up route joins the hardest creatures you can skin; a leather route joins the
  areas of one leather. A route begins where you are standing, or at the city's gate when you are
  in a capital. It is drawn as a real line that follows pans and zooms.
- **World tooltips.** Beasts you mouse over show level, required skill, the three likeliest
  results of skinning it and whether you can skin them.
- **Where does it come from?** `/skinf where` ranks the zones by how much of a leather, or of
  anything a skin gives, the beasts there give, and opens the map of the first. The settings have
  a "Where?" button for it, beside the leather.
- **Where does a beast live?** `/skinf where boar` lists the zones that hold beasts with that in
  their name, the ones with the most areas first, and opens the map of the first. A zone answers
  to its name too: `/skinf where Durotar` says how many areas it has and how many are within your
  skill.
- **Where do I raise my skill?** `/skinf where skill` names the zones whose beasts still teach
  you something, the best first, and the zone that opens up next.
- **Where do I learn the next rank?** `/skinf where trainer` says what the next rank of Skinning
  takes and lists the trainers of your own side, a line each; every line is a link that opens the
  map where that trainer stands. `/skinf trainer feralas` names a zone. The chat says by itself,
  once a session, when a rank can be learned.
- **Find by name.** The settings have a box: type a beast, a zone or a leather in it and press
  Enter, and it answers as `/skinf where` does.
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
for Skinning, filling its ring as those add-ons' icons fill theirs, and stays lit while the
settings are open. Hovering it names the add-on, says your Skinning skill and how much of the
zone on the map lies within it, and what its clicks do: a left click opens the settings, a right
click switches the icons off and on, and a click with Control held puts a waypoint on the nearest
area of the zone you are in.

Press it and the settings open at the top of the map, right of that column: map icons, "only
what I can skin", the route, the leather, icon size and opacity with their names at the left of
their sliders, minimap icons, the dots on continent and world maps, the switch for the line said
on entering a zone, a box to find a beast, a zone or a leather by name, and at the bottom the key
to the ring colours. The mouse over any of them shows what it does, a sentence a line; a switch
takes the mouse over its label as well. On Route and on Leather a right click takes the choice
before, and a left click the next.

Beside the leather is "Where?". It lists the zones that give the leather chosen and opens the best
one's map; with "Best available" it says where to raise your skill now.

The settings are tied to the map's corner, not to the button itself, which stands low in the
column: opened level with it, they reached the boxes the map keeps along its bottom edge. They
are kept clear of those as well: measured in the client, they begin 389 pixels under the top of
the column, and the settings are never more than 385 tall. That is why the sliders have their
names beside them, and why, in a capital with a route switched on, the row of the find box is
given to the button that opens the zone outside.

They close when the button is pressed again, by the cross at their top right, with the Escape
key, or when the map is closed; the map always comes back with the button alone. `/skinf options`
opens them. A right-click on the button does not open them: it switches the icons off the map and
on again, and says so in chat. Escape closes the window a left-click opens on an area as well.

The button joins the stack those add-ons keep their round buttons in when the library that
stacks them is loaded (it comes with Questie and with RareScanner), and stands just under the
map's own pin button when it is not.

## Commands

`/skinf` on its own opens the map and the settings. `/skinforever` is the same command. English
and Spanish words both work in any language.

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
| `/skinf where boar` · `/skinf donde jabalí` | where a beast lives |
| `/skinf where Durotar` | a zone's areas, and how many are within your skill |
| `/skinf where skill` · `/skinf donde habilidad` | where to raise your skill now |
| `/skinf where trainer` · `/skinf donde instructor` | where to learn the next rank of Skinning |
| `/skinf trainer feralas` · `/skinf entrenador feralas` | the same, in a zone |
| `/skinf refresh` · `/skinf actualizar` | read everything in again |
| `/skinf options` · `/skinf opciones` | open the map and the settings |

The list the help prints is in the client's language. The other language's words work all the
same.

`where` takes the name of a leather (`light`, `medium`, `heavy`, `thick`, `rugged`, and their
Spanish words) or part of the name of anything a skin gives (`devilsaur`, `turtle`, `scale`), as
the client shows it in the character's language, with or without accents. `find` and `buscar` are
the same command. It answers with the zones that give the most of it, up to eight, each with how
large a share of the skins there give it, the levels of the beasts that give it and in how many
areas, and opens the map of the first. A zone's name in the chat is a link: click it to open that
zone's map.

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

Five sources are joined, creature by creature and point by point:

- **Skinning Forever**, the add-on this one is a rewrite of: the beasts that double as hunter
  pets, 590 of them, with their spawn points. The 168 of them that cannot be skinned in WoW
  Forever are left out.
- **Skin to Win**, from Wowhead's WoW Forever database: every beast players have skinned on
  record, 548 more, and what a skin of 969 creatures gives with how likely each result is.
- **Wowhead's** own list of the skinnable in WoW Forever: what can be skinned there, which every
  creature is checked against, and 21 creatures that no other source has, with their levels and
  zones.
- **pfQuest**: spawn coordinates per zone, the Spanish creature names, and where each trainer of
  Skinning stands.
- **cMaNGOS classic-db** and the Forever client's own tables (build 1.60.1.70205): levels, ranks,
  models, map IDs and zone names; and, from the database's trainer tables, who teaches Skinning,
  what each rank asks in skill and in level, and what it costs.

The source tables were tidied before use. 77 spawn groups that contradicted their zone (level 8
bats in the Western Plaguelands, level 39 coyotes in Dun Morogh) were dropped. pfQuest's points
were laid next to Skinning Forever's as a check: the two agree on 649 of the 654 groups they
share, and 386 groups took further points from them. The points were grouped into herd areas so
that each one sits within 5% of the zone width of its icon. See `THIRD_PARTY_NOTICES.md`.

The trainers are 15 in the database, and each teaches all four ranks. Where each stands is
pfQuest's point, checked against the standing position the database has for the same trainer,
which the client's map tables turn into a point on a map. The two agree on 12 of the 15. Where
they do not, pfQuest's is kept: checked against the game, it was the right one. Two more points
of pfQuest's were left out, one the same place seen on a wider map and one the database does not
have. `tools/build_trainers.py` does all this and stops should a trainer lack a point, or stand
on a map the add-on does not name, or belong to a faction number it does not know.

The map library the add-on ships with, HereBeDragons 2.0 r35, carries the right numbers for this
client's world map. The add-on does not rely on them alone. The first time the world map is
opened, it asks the client what each part of that map corresponds to and hands the answer to the
library. Run against the client's real map tables, that reading gives the library's own numbers.
If on some client the answer does not make sense, nothing is drawn on the world map rather than
dots in the wrong places.

Left without an argument, `filter`, `route` and `leather` each switch to their next setting.

Creature names are English or Spanish. Zone names, and everything in the interface, follow the
client's language for English and Spanish; other languages get English text.

## Trying it in game

Written for WoW Forever (`Interface: 16001`). This is what to look at first, in this order;
anything that goes wrong is worth a report with `/skinf status` and what the game printed.

1. In the list of add-ons, Skin Forever has its own icon: a skinning knife in a ring of five
   colours. After logging in, the chat says
   `Skin Forever: 2.8.1 ready: 1612 skinning areas in 41 zones`, and nothing about zones that were
   not found. `/skinf status` lists four libraries, each with a version number, and
   `Errors on record: 0`.
2. Open the map of the zone you are in. Icons carry coloured rings. Hover for a tooltip, left-click
   for the window with the creatures and their models, right-click for a waypoint on the area.
   Zoom and pan: the icons stay on their places.
3. `/skinf route skill`. A line runs from where you stand through several areas and follows pans
   and zooms. `/skinf route off` removes it.
4. The minimap shows icons for the areas near you.
5. Zoom out to the continent, then to the world map: the areas are small dots there, each on the
   part of the world map its continent occupies. If the continents show dots but the world map
   shows none, the chat says so. (Alterac Valley and Zephras Isle are not among them, by the
   client's doing.) This is the one thing here that rests on how the client answers
   a question no add-on had asked it before, so it is the first thing to look at.
6. Skin a beast that is not in the data: the chat names it as discovered, and an icon appears.
   Change a setting, then `/reload`: the setting and the discovery are still there.
7. In a capital city, open the map: it stays on the city, and with a route switched on the panel
   offers `Show route in ...` for the zone outside.
8. On the map's left edge, in the column of round buttons, there is one more, with the game's
   icon for Skinning, and nothing else of the add-on. Hovering it names the add-on, your Skinning
   skill, and the zone as "38 of 42 areas within your skill". Press it: it
   stays lit, and the settings open at the top of the map, right of the column, with their dark
   background and border; each slider has its name at its left and its percentage at its right,
   neither over it; under the switches a box says "A beast, a zone or a leather"; the three
   buttons on the right hold their text, and the key to the ring colours is at the bottom, its
   rings coloured, with every label inside the window. Move the size setting: the icons shrink
   and grow. Press
   the button again, the cross at the settings' top right, or Escape: the settings close and the
   button's light goes out. Keep the mouse a moment over "Route", over "Where?", over a slider:
   each says in a sentence what it does, in a tooltip beside it. Over the label of a switch, the
   same, and a click there toggles it.
9. Right-click that button: the icons leave the map and the chat says so; the settings do not
   open. Right-click again: they are back.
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
    takes, and opens the map of the first. Press "Where?" in the settings with the leather on
    "Best available": the same list. Choose "Rugged Leather" and press it: where rugged leather
    comes from.
13. `/skinf help`: fourteen lines, in the client's language, each saying what its command does.
14. `/skinf opciones` opens the map and the settings. Left-click an area's icon for its window,
    then press Escape: the window closes and the map stays. On a character without Skinning, the
    rings are still in the colours of the leathers, the tooltips say "Skinning not learned", and
    the key's last line reads "Level unknown".
15. A zone map with tan ground, the Barrens or Durotar: the pelt inside each icon is lighter than
    the ground, with a dark rim. The mouse over "Route", over "Where?" and over "Leather": the
    explanation stands beside the control, one sentence a line, and nothing of it is cut off by
    the edge of the screen.
16. `/skinf` on its own: the map opens with the settings, and nothing is printed. `/skinf help`
    still prints the list.
17. `/skinf where boar`: the chat names the beasts found and lists the zones with the most areas
    first, and the map of the first opens. `/skinf where Durotar` answers with Durotar's areas. On
    a Spanish client, `/skinf donde jabalí` finds the boars by their Spanish name.
18. Left-click an area's icon, then click a creature in the window: the window closes, the chat
    says where that creature lives, and the map of the zone with the most of it opens.
19. In the settings, right-click "Route" and "Leather": each takes the choice before. Hold Control
    and left-click the map's button: a waypoint is set on the nearest area of the zone, and the
    button's tooltip says so.
20. Open the settings: nothing of the key lies across the boxes the map keeps along its bottom
    edge, and the sliders' names stand left of their sliders, clear of them. Click in the box
    above the key, type `boar`, press Enter: the chat says where boars live and the map of the
    first zone opens. Press Escape in the box, then `M`: the map closes, so the keyboard is back
    with the game.
21. Walk into a zone that has skinning areas: one line in chat, like "Durotar: 32 of 42 areas
    within your skill: Light Leather, Medium Leather." Nothing is said at login, nor in a zone
    without areas. Untick "Say a zone's areas on entering it": no line on the next zone.
22. `/skinf where trainer`: the first line says your skill and what the next rank takes; then the
    trainers of your side, one a line. Click one: the map opens where that trainer stands. This
    rests on the client's own links for places, the kind RareScanner sends to chat; if a click
    does nothing, that is worth a report.
23. Shift-right-click an icon: the chat box opens with a line, "Skinning area at [Zone 52, 42]:"
    and what the skins there give. Press Enter to say it, click the link in it: the map opens on
    the place. A right-click without Shift still sets the waypoint.
24. On a character that has the skill for a rank it has not learned, one line at login says a
    trainer teaches it now.

## License

GPL-3.0-or-later. See `LICENSE`.
