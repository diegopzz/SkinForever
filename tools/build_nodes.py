"""Writes the data files of a gathering add-on: Herb Forever's (herbs) or Ore Forever's (ores).

Usage: python -I build_nodes.py <herbs|ores> <wowhead-objects-dir> <wago-dir> <addon-folder>
          <cmangos full.sql.gz> <pfquest-objects-dir> <pfquest-names-dir> <pfquest units.lua>
          <game locks Lock.csv> <GatherLite forever.lua> <wowhead-trainers-dir>
          [<GatherLite nodes.lua>]

Where every node stands, the skill it takes and what gathering it gives are WoW: Forever's own,
as Wowhead's database for it keeps them from players' counts: the pages of its objects, each
saved to a file of its own out of this repository's way. One herb is several of the game's
objects (Peacebloom is one in the starting zones and another in The Barrens), so a node's spawns
are every object's, not only those of the object with the most. The table the GatherLite add-on
ships (MIT), made from Wowhead's pages as well, holds points a page read here did not show: each
is added where no point of the kind stands within SAME_PLACE, for a point both have is one spawn,
not two. It is the table GatherLite 8.5.5 ships; the one of an older release holds fewer points.
What the client's tables say of the maps (wago.tools, exported for the build) places each spawn
on a map and names the zones in every language, and its table of locks says which skill opens
each object the classic database names. Where the page of a node has not been read
yet, the node's spawns are pfQuest's and what it gives is the classic server database's (cMaNGOS
classic-db, GPL-3.0), as Skinning Forever's data is; the report names each. A node whose page asks
for the profession and shows where it stands is written even where nothing is on record yet of
what gathering gives: the add-on says so. The trainers and the ranks they teach are read from the
classic database, the trainer names in seven languages from pfQuest; and the last path holds
Wowhead's list of the profession's trainers in WoW Forever, saved from the trainers tab of the page
of the profession, with the pages saved of the trainers no table has. The database calls a trainer
only a creature titled "<Profession> Trainer"; Wowhead's list has the "<Herbalists>" too, and the
game's newest, the Junior Trainers of the starting zones among them. Given GatherLite's node list
(scripts/nodes.lua), the report names the objects of the profession that only it knows: without a
page they have no name, skill or loot to write by.

Writes <addon>/data/{Nodes,Loot,Spots,Zones,Trainers}.lua and <addon>/locales/nodes_<locale>.lua,
and prints what it did. Every path is read as text; nothing in those folders is run.
"""
import collections
import csv
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_data
import build_trainers
import lua_literal
import pfquest
import skdata

LOCALES = ('enUS', 'deDE', 'esES', 'esMX', 'frFR', 'itIT', 'koKR', 'ptBR', 'ruRU', 'zhCN', 'zhTW')
NAMED = ('deDE', 'esES', 'esMX', 'frFR', 'koKR', 'ptBR', 'ruRU', 'zhCN', 'zhTW')  # languages besides English that names are written for
# Where a language has no source of names of its own, the language whose names it takes: Wowhead
# has no Mexican Spanish, and the game's Mexican Spanish calls most things as the Spanish of Spain does.
SAME_NAMES = {'esMX': 'esES'}
BUILD = '1.60.1.70205'
# A patch is the spawn points within this share of its map. Herbs and veins stand still, so a
# patch is far finer than a skinning area: about what one icon covers on a zone's map at the usual
# size, so that two icons never stand for one place. GatherLite draws a point for every spawn
# recorded, where this draws one icon for the spawn points of a place; at a wider patch the map
# looked bare beside it, as if places were missing.
CLUSTER_RADIUS = 0.012
SAME_PLACE = 0.005  # two spawn points of one kind closer than this, as a share of the map, are one recorded twice
# Where nothing is on record yet of what gathering a kind gives, the kind whose item's icon stands
# for it on the map. GatherLite, which gives the game's newest herbs the icon of an older one, says
# which: Dreamroot has Earthroot's, and so on.
STAND_IN = {
    'Dreamroot': 'Earthroot', 'Moonroot': 'Dreamfoil', 'Star Lotus': 'Black Lotus', 'Nightmare Moss': 'Grave Moss',
    'Tomb Weed': 'Grave Moss', 'Hyjal Silphium': 'Peacebloom', 'Cold Iron Deposit': 'Copper Vein',
    'Starsilver Vein': 'Truesilver Deposit', "Fool's Gold Vein": 'Gold Vein', 'Greater Moonstone Formation': 'Silver Vein',
}
LOOT_CHANCE_MINIMUM = 1  # percent below which a result is not named
LOOT_RESULTS = 6
PROFESSIONS = {
    'herbs': {'type': -3, 'listed': 'herb', 'title': 'Herb Forever', 'file': 'HerbForever', 'trainer': 'Herbalism Trainer', 'lock': 2,
              'list': 'herbalism',
              'ranks': ((2366, 'Apprentice', 75, 10, 0, 0), (2368, 'Journeyman', 150, 500, 50, 0),
                        (3570, 'Expert', 225, 5000, 125, 0), (11993, 'Artisan', 300, 50000, 200, 0))},
    'ores': {'type': -4, 'listed': 'ore', 'title': 'Ore Forever', 'file': 'OreForever', 'trainer': 'Mining Trainer', 'lock': 3,
             'list': 'mining',
             'ranks': ((2575, 'Apprentice', 75, 10, 0, 0), (2576, 'Journeyman', 150, 500, 50, 0),
                       (3564, 'Expert', 225, 5000, 125, 0), (10248, 'Artisan', 300, 50000, 200, 0))},
}
# The spells are those the trainers of WoW Forever teach, as the tab of the spells on their pages in
# Wowhead's database has them; the classic database has the same ranks under other numbers, which
# Forever does not teach. The client names each of these as the profession alone, so the ranks are
# named by the strings.
# The faction number of the trainers, and the side each belongs to, as build_trainers has them,
# with the one of the herbalism and mining trainers that are not among Skinning's.
FACTIONS = dict(list(build_trainers.FACTIONS.items()) + [(35, 'H')])


def lua_string(text):
    return '"' + str(text).replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n') + '"'


def number(value, digits=3):
    text = ('%.' + str(digits) + 'f') % value
    return '0' if text.strip('0.') in ('', '-') else text.rstrip('0').rstrip('.')


def share(value):
    return number(value, 3)


def write(path, lines):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8', newline='\n') as handle:
        handle.write('\n'.join(lines) + '\n')
    return os.path.getsize(path)


# ----------------------------------------------------------------------------------------------
# what was read: the client's tables
# ----------------------------------------------------------------------------------------------

def client_areas(wago):
    """{uiMapID: areaID} of the client build, and every area's name in every language."""
    areas = {}
    with open(os.path.join(wago, 'UiMapAssignment.csv'), encoding='utf-8-sig', newline='') as handle:
        for row in csv.DictReader(handle):
            if int(row['AreaID']) > 0:
                areas[int(row['UiMapID'])] = int(row['AreaID'])
    names = {}
    for locale in LOCALES:
        path = os.path.join(wago, 'AreaTable.%s.csv' % locale)
        names[locale] = {}
        if os.path.exists(path):
            with open(path, encoding='utf-8-sig', newline='') as handle:
                for row in csv.DictReader(handle):
                    names[locale][int(row['ID'])] = row['AreaName_lang']
    return areas, names


# ----------------------------------------------------------------------------------------------
# what was read: Wowhead's database for WoW: Forever
# ----------------------------------------------------------------------------------------------

def read_index(wowhead, locale):
    """The first thousand objects of the index in `locale`, by number: the herbs and veins among them."""
    path = os.path.join(wowhead, 'index-%s-1.json' % locale)
    if not os.path.exists(path):
        return {}
    with open(path, encoding='utf-8') as handle:
        return {int(row['id']): row for row in json.load(handle)['nodes']}


def read_page(wowhead, object_id):
    """What the page of one object carries, or nothing where it has not been read."""
    path = os.path.join(wowhead, 'object-enUS-%d.json' % object_id)
    if not os.path.exists(path):
        return None
    with open(path, encoding='utf-8') as handle:
        page = json.load(handle)
    return page if page.get('object') else None


def read_pages(wowhead, locale):
    """The objects whose page in `locale` was saved, by number: what the page says of each, its name in
    that language among it. The index of a language lists its first thousand objects by popularity; a
    page read names one the index leaves out."""
    out = {}
    for name in os.listdir(wowhead):
        found = re.match(r'object-%s-(\d+)\.json$' % locale, name)
        if found:
            with open(os.path.join(wowhead, name), encoding='utf-8') as handle:
                page = json.load(handle)
            if page.get('object'):
                out[int(found.group(1))] = page['object']
    return out


def page_points(page, maps):
    """The spawn points of a page's map data: {uiMapID: [(x, y), ...]}, each as a share of its map.

    The page says for every area which map shows it. An area whose map this client has not is
    left out: there is nowhere to put it.
    """
    points = collections.defaultdict(list)
    for area, entries in sorted((page.get('mapper') or {}).items(), key=lambda item: int(item[0])):
        for entry in entries:
            map_id = entry.get('uiMapId')
            if map_id not in maps:
                continue
            for pair in entry.get('coords') or []:
                if len(pair) >= 2:
                    points[int(map_id)].append((pair[0] / 100.0, pair[1] / 100.0))
    return points


def gatherlite_points(path, objects):
    """The table GatherLite ships, made from Wowhead's pages as well: the spawn points of `objects`,
    {objectID: {uiMapID: [(x, y), ...]}}, each as a share of its map."""
    with open(path, encoding='utf-8') as handle:
        text = handle.read()
    table = lua_literal._value(text, text.index('{', text.index('addon.predefined =')))[0]
    out = {}
    for object_id, zones in table.items():
        if int(object_id) not in objects:
            continue
        points = out[int(object_id)] = {}
        for map_id, flat in zones.items():
            # The reader keeps a Lua array as {1: x, 2: y, 3: x, ...}: the map's points are its pairs.
            values = [flat[i] for i in range(1, len(flat) + 1)]
            points[int(map_id)] = list(zip(values[0::2], values[1::2]))
    return out


def gatherlite_listed(path, kind):
    """The objects GatherLite's node list files under `kind` ("ore" or "herb"): {objectID: the name it files
    each under}, as "copper_vein" or "peacebloom"."""
    with open(path, encoding='utf-8') as handle:
        text = handle.read()
    out = {}
    for found in re.finditer(r'InsertObject\("%s", \{ ([\d, ]+) \}, "(\w+)"' % kind, text):
        for object_id in re.findall(r'\d+', found.group(1)):
            out[int(object_id)] = found.group(2)
    return out


def joined(tables):
    """The spawn points of several sources of one kind, {uiMapID: [(x, y), ...]}: the first source's
    kept whole, and of each next one the points where none kept stands within SAME_PLACE."""
    out, grids = {}, {}
    for table in tables:
        for map_id, coords in table.items():
            kept = out.setdefault(map_id, [])
            grid = grids.setdefault(map_id, collections.defaultdict(list))
            for x, y in coords:
                cell = (int(x // SAME_PLACE), int(y // SAME_PLACE))
                same = any(abs(px - x) <= SAME_PLACE and abs(py - y) <= SAME_PLACE
                           for dx in (-1, 0, 1) for dy in (-1, 0, 1) for px, py in grid.get((cell[0] + dx, cell[1] + dy), ()))
                if not same:
                    kept.append((x, y))
                    grid[cell].append((x, y))
    return out


# What a page's loot table puts into the cell of an item's name, besides the name: a tag of how
# rare the item is, glued to the name ("ScarceRosecap", "ScarceFrilled Lichen"), and, under some
# items, the classes that can use them ("Purple LotusDruid, Hunter, Mage, ..."). A tag followed by
# a space is part of the name: "Scarce Herb Seeds" is an item of its own.
TAGS = ('Commonplace', 'Legendary', 'Uncommon', 'Unusual', 'Scarce', 'Common', 'Poor', 'Rare', 'Epic')
CLASSES = re.compile(r'(?<=[a-z])[A-Z][a-z]+(?:, [A-Z][a-z]+)+$')


def cell_name(text):
    """An item's name out of what its cell shows, without the glued tag before it and the classes after it."""
    text = CLASSES.sub('', text).strip()
    for tag in TAGS:
        # The name after a glued tag begins with a capital; "Commonplace" is not "Common" and a name.
        if text.startswith(tag) and text[len(tag):len(tag) + 1].isupper():
            return text[len(tag):]
    return text


def page_loot(page, items):
    """What gathering the object gives by its page: [(itemID, percent, least, most)], the likeliest first,
    and the names of the items, as the page shows them in English, into `items`."""
    results = []
    for row in page.get('loot') or []:
        cells = row.get('cells') or []
        links = [link for link in row.get('links') or [] if link]
        if len(cells) < 6 or not links:
            continue
        try:
            item, percent = int(links[0]), float(cells[-1].replace(',', ''))
        except ValueError:
            continue
        if percent < LOOT_CHANCE_MINIMUM:
            continue
        low, _, high = (cells[2] if cells[2] else '1').partition('-')
        try:
            low, high = int(low), int(high or low)
        except ValueError:
            low, high = 1, 1
        results.append((item, percent, low, high))
        # the name as the link itself shows it where the page was read with it, else out of the cell
        linked = [name for name in row.get('names') or [] if name]
        items.setdefault(item, linked[0] if linked else cell_name(cells[3]))
    results.sort(key=lambda row: (-row[1], row[0]))
    return results[:LOOT_RESULTS]


# ----------------------------------------------------------------------------------------------
# what was read where Wowhead has nothing yet: the classic database and pfQuest
# ----------------------------------------------------------------------------------------------

def game_locks(path):
    """The locks of the game's own table: {lock: (index, skill)} for the locks a skill opens."""
    with open(path, encoding='utf-8-sig', newline='') as handle:
        rows = list(csv.reader(handle))
    at = {name: index for index, name in enumerate(rows[0])}
    locks = {}
    for row in rows[1:]:
        for slot in range(8):
            if row[at['Type_%d' % slot]] == '2':
                locks[int(row[0])] = (int(row[at['_Index_%d' % slot]]), int(row[at['Skill_%d' % slot]]))
    return locks


def classic_templates(dump):
    """The classic database's chests, herbs and veins: {entry: row} with the lock each opens by."""
    return {int(row['entry']): row for row in build_trainers.table(dump, 'gameobject_template', 'type', {3})}


def classic_loot(dump, templates, entries, items):
    """What the classic database has each of `entries` give: {entry: [(itemID, percent, least, most)]}.

    A row whose count is negative refers to another loot table: that table's rows stand in its
    place, with the referring row's chance. Quest drops, which the tables write with a negative
    chance, are left out.
    """
    tables = {entry: int(templates[entry].get('data1') or 0) for entry in entries if entry in templates}
    rows, references = collections.defaultdict(list), collections.defaultdict(list)
    wanted = {table for table in tables.values() if table > 0}
    for _round in (1, 2):
        # The first round reads what the nodes' own tables hold; the second, the tables those
        # refer to. A reference to a reference is not followed.
        for row in build_trainers.table(dump, 'gameobject_loot_template', 'entry', wanted):
            entry = int(row['entry'])
            chance, count = float(row['chanceorquestchance'] or 0), float(row['mincountorref'] or 0)
            if chance < LOOT_CHANCE_MINIMUM:
                continue
            if count < 0:
                references[entry].append((int(-count), chance))
            elif count > 0:
                rows[entry].append((int(row['item']), chance, int(count), int(row['maxcount'] or count)))
        wanted = {reference for refs in references.values() for reference, _ in refs} - set(wanted)
    names = {int(row['entry']): row['name'] for row in build_trainers.table(
        dump, 'item_template', 'entry', {item for results in rows.values() for item, _, _, _ in results})}
    for item, name in names.items():
        # the game's own name of an item it has, over what a page's table made of it
        items[item] = name
    # Some of the tables refer to others the dump does not hold. A node named as an item is that
    # item, as every herb is: it is taken to give one to three of it, which is what herbs give.
    def unresolved(entry):
        table = tables[entry]
        return not rows.get(table) and not any(rows.get(reference) for reference, _ in references.get(table, ()))

    by_name = {row['name']: int(row['entry']) for row in build_trainers.table(
        dump, 'item_template', 'name', {templates[entry]['name'] for entry in tables if unresolved(entry)})}
    loot = {}
    for entry, table in tables.items():
        results = list(rows.get(table, ()))
        for reference, chance in references.get(table, ()):
            results += [(item, round(chance * share, 1), low, high) for item, share, low, high in rows.get(reference, ())]
        if not results and templates[entry]['name'] in by_name:
            results = [(by_name[templates[entry]['name']], 100, 1, 3)]
        if results:
            loot[entry] = sorted(results, key=lambda row: (-row[1], row[0]))[:LOOT_RESULTS]
    for name, item in by_name.items():
        items.setdefault(item, name)
    return loot


def pfquest_points(path, areas, parents, zone_names, objects):
    """pfQuest's spawn points of `objects`: {uiMapID: [(x, y), ...]}, each as a share of its zone."""
    with open(path, encoding='utf-8') as handle:
        table = pfquest._table_after(handle.read(), 'pfDB["objects"]["data"] = {')
    points = collections.defaultdict(list)
    for object_id, entry in table.items():
        if int(object_id) not in objects:
            continue
        for point in (entry.get('coords') or {}).values():
            zone = skdata.zone_of(int(point[3]), areas, parents, zone_names)
            if zone in zone_names:
                points[zone_names[zone]].append((point[1] / 100.0, point[2] / 100.0))
    return points


# ----------------------------------------------------------------------------------------------
# the build
# ----------------------------------------------------------------------------------------------

def main(profession, wowhead, wago, addon, dump, pf_objects, pf_names, units, locks, gatherlite, trainers=None,
         node_list=None):
    spec = PROFESSIONS[profession]
    sys.stdout.reconfigure(encoding='utf-8', errors='backslashreplace')
    maps, names = client_areas(wago)
    english = names['enUS']
    zone_maps = skdata.load_zone_maps(wago, LOCALES)
    zone_by_name = skdata.zone_name_map(zone_maps)
    area_names, parents = skdata.area_tables(wago)
    exits = {capital: pair for capital, pair in build_data.CAPITAL_EXITS.items()
             if capital in zone_by_name and pair[0] in zone_by_name}
    capitals = set(exits)
    index = read_index(wowhead, 'enUS')
    # Wowhead's list of the profession's trainers in WoW Forever, and the pages saved of them.
    listed = (skdata.wowhead_trainers(os.path.join(trainers, spec['list'] + '-enUS.json')),
              skdata.wowhead_points(trainers, zone_maps), skdata.wowhead_teaches(trainers)) if trainers else None

    # Every object of the profession: those the index names, and those whose page was read.
    objects = {object_id for object_id, row in index.items() if row['type'] == spec['type']}
    pages = {}
    for name in os.listdir(wowhead):
        found = re.match(r'object-enUS-(\d+)\.json$', name)
        if found:
            page = read_page(wowhead, int(found.group(1)))
            if page and page['object']['type'] == spec['type']:
                pages[int(found.group(1))] = page
                objects.add(int(found.group(1)))

    # The classic database's objects of the profession, by the lock they open by.
    templates = classic_templates(dump) if dump else {}
    skill_of_lock = game_locks(locks) if locks else {}
    for entry, row in sorted(templates.items()):
        lock = skill_of_lock.get(int(row['data0'] or 0))
        if lock and lock[0] == spec['lock'] and lock[1] >= 1:
            objects.add(entry)

    # What only GatherLite's node list knows of the profession has no name, skill or loot to write
    # by: the report names each, for its page can be read on Wowhead.
    only_listed = gatherlite_listed(node_list, spec['listed']) if node_list else {}
    unread = sorted(set(only_listed) - objects)

    others = gatherlite_points(gatherlite, objects) if gatherlite else {}

    # Kinds of node: the objects of one name and one skill.
    by_kind = collections.OrderedDict()
    for object_id in sorted(objects):
        row = index.get(object_id)
        page = pages.get(object_id)
        if row or page:
            name, skill = (row or page['object'])['name'], (row or page['object'])['skill']
        else:
            name, skill = templates[object_id]['name'], skill_of_lock[int(templates[object_id]['data0'] or 0)][1]
        if skill < 1:
            continue  # what asks for no skill is a quest's object, not a node to gather
        by_kind.setdefault((name, skill), []).append(object_id)

    kinds, items, from_classic = {}, {}, []
    for (name, skill), entries in by_kind.items():
        points = {entry: page_points(pages[entry], maps) for entry in entries if entry in pages}
        # The main object is the one with the most spawn points on record, the lowest of those.
        main = max(entries, key=lambda entry: (sum(len(coords) for coords in points.get(entry, {}).values()), -entry))
        # Every object's spawn points, the main object's first; then what GatherLite's table adds.
        ordered = [main] + [entry for entry in entries if entry != main]
        kind = {'id': entries[0], 'name': name, 'skill': skill, 'entries': entries, 'main': main,
                'points': joined([points.get(entry, {}) for entry in ordered]), 'loot': [], 'classic': main not in pages}
        kinds[kind['id']] = kind
        if kind['classic']:
            from_classic.append(kind)
        else:
            kind['loot'] = page_loot(pages[main], items)
    if from_classic:
        loot = classic_loot(dump, templates, {entry for kind in from_classic for entry in kind['entries']}, items)
        for kind in from_classic:
            kind['loot'] = loot.get(kind['main'], [])
            kind['points'] = joined([others.get(entry, {}) for entry in kind['entries']] + [pfquest_points(
                os.path.join(pf_objects, 'objects-spawns.lua'), area_names, parents, zone_by_name, set(kind['entries']))])

    from_pages = sum(len(coords) for kind in kinds.values() for coords in kind['points'].values())
    for kind in kinds.values():
        kind['points'] = joined([kind['points']] + [others.get(entry, {}) for entry in kind['entries']])
    more = sum(len(coords) for kind in kinds.values() for coords in kind['points'].values()) - from_pages

    # A page that shows no table of what gathering gives is not the last word: the classic
    # database may have it, for a node that has always been in the game.
    bare = [kind for kind in kinds.values() if not kind['loot'] and not kind['classic']]
    if bare and dump:
        loot = classic_loot(dump, templates, {entry for kind in bare for entry in kind['entries']}, items)
        for kind in bare:
            kind['loot'] = max((loot.get(entry, []) for entry in kind['entries']), key=len)

    # A kind nothing is on record of what it gives goes, unless its page asks for the profession
    # and shows where it stands: the game's newest nodes have no table of results yet, and are
    # shown as giving nothing on record. What only pfQuest and the classic database know, without
    # a page and without loot, is a quest's object that asks for the skill, not a node to gather.
    def nothing_on_record(kind):
        return not kind['loot'] and not (kind['main'] in pages and kind['points'])

    no_yield = sorted(kind['name'] for kind in kinds.values() if nothing_on_record(kind))
    for kind_id, kind in list(kinds.items()):
        if nothing_on_record(kind):
            del kinds[kind_id]

    # The patches: every zone's spawn points, pooled over its kinds, one patch per cluster. The
    # few points on record inside a capital are strays: nothing is gathered in a city.
    by_zone = collections.defaultdict(lambda: collections.defaultdict(list))
    for kind in kinds.values():
        for map_id, coords in kind['points'].items():
            if map_id in maps and english.get(maps[map_id]) not in capitals:
                by_zone[map_id][kind['id']].extend(coords)
    spots = {map_id: skdata.cluster_zone(groups, CLUSTER_RADIUS) for map_id, groups in by_zone.items()}
    placed = {kind_id for zone in spots.values() for spot in zone for kind_id in spot['creatures']}
    unplaced = []
    for kind_id, kind in list(kinds.items()):
        if kind_id not in placed:
            unplaced.append(kind['name'])
            del kinds[kind_id]

    toc = os.path.join(addon, spec['file'] + '.toc')
    with open(toc, encoding='utf-8') as handle:
        found = re.search(r'^##\s*Version:\s*(\S+)', handle.read(), re.M)
    version = found.group(1) if found else '?'
    head = [
        '-- GENERATED FILE: do not edit by hand. Produced by tools/build_nodes.py for %s %s.' % (spec['title'], version),
        '-- Where each node stands, the skill it takes and what gathering it gives: players\' own counts as',
        '-- Wowhead\'s WoW Forever database keeps them, every object of a node\'s, with what the table the',
        '-- GatherLite add-on ships (MIT) adds; where no page was read, pfQuest (MIT) and the classic',
        '-- database of cMaNGOS (GPL-3.0). Map IDs and names: WoW Forever client tables, build',
        '-- %s. See THIRD_PARTY_NOTICES.md.' % BUILD,
        'local ADDON, ns = ...',
    ]
    data = os.path.join(addon, 'data')

    lines = list(head) + [
        '-- kindID = { "name in English", the skill gathering it takes, { the game\'s objects of the kind } }.',
        '-- The kindID is the lowest of its objects\' numbers.', 'ns.Nodes = {']
    for kind_id in sorted(kinds, key=lambda k: (kinds[k]['skill'], kinds[k]['name'])):
        kind = kinds[kind_id]
        lines.append('\t[%d] = { %s, %d, { %s } },' % (
            kind_id, lua_string(kind['name']), kind['skill'], ', '.join(str(entry) for entry in kind['entries'])))
    lines.append('}')
    sizes = {'Nodes.lua': (write(os.path.join(data, 'Nodes.lua'), lines), len(kinds))}

    lines = list(head) + [
        '-- What gathering one node gives, the likeliest first: kindID = { { itemID, chance in percent, least, most }, ... }',
        '-- A node left out here has nothing on record yet of what gathering gives.',
        'ns.Loot = {']
    for kind_id in sorted(kinds):
        if kinds[kind_id]['loot']:
            lines.append('\t[%d] = { %s },' % (kind_id, ', '.join(
                '{ %d, %s, %d, %d }' % (item, number(chance, 1), low, high) for item, chance, low, high in kinds[kind_id]['loot'])))
    lines += ['}', '', '-- The items above, by the name they were read under in English.', 'ns.Items = {']
    used = {item for kind in kinds.values() for item, _, _, _ in kind['loot']}
    for item in sorted(used):
        lines.append('\t[%d] = %s,' % (item, lua_string(items.get(item, str(item)))))
    lines.append('}')
    # The item whose icon stands for a kind on the map: what gathering it gives first; and where
    # nothing is on record yet, a kind of the like, as GatherLite gives the newest herbs the icon
    # of an older one.
    by_name = {kind['name']: kind for kind in kinds.values()}
    stand_in = {}
    for kind in kinds.values():
        if not kind['loot']:
            alike = by_name.get(STAND_IN.get(kind['name']))
            if alike and alike['loot']:
                stand_in[kind['id']] = alike['loot'][0][0]
    lines += ['', '-- The item whose icon stands for each kind of node: what gathering it gives first, and, where',
              '-- nothing is on record yet, a kind of the like.', 'ns.KindItem = {']
    for kind_id in sorted(kinds):
        kind = kinds[kind_id]
        if kind['loot'] or kind_id in stand_in:
            lines.append('\t[%d] = %d,%s' % (kind_id, kind['loot'][0][0] if kind['loot'] else stand_in[kind_id],
                                             '' if kind['loot'] else ' -- like ' + lua_string(items.get(stand_in[kind_id], str(stand_in[kind_id])))))
    lines.append('}')
    sizes['Loot.lua'] = (write(os.path.join(data, 'Loot.lua'), lines), sum(1 for kind in kinds.values() if kind['loot']))

    lines = list(head) + ['ns.Spots = {', '\t-- uiMapID = { { x, y, spawnPoints, kindID, ... }, ... }']
    count = 0
    for map_id in sorted(spots, key=lambda m: english.get(maps[m], '')):
        lines.append('\t[%d] = { -- %s' % (map_id, english.get(maps[map_id], map_id)))
        for spot in spots[map_id]:
            lines.append('\t\t{ %s, %s, %d, %s },' % (
                number(spot['x']), number(spot['y']), spot['count'], ', '.join(str(k) for k in sorted(spot['creatures']))))
            count += 1
        lines.append('\t},')
    lines.append('}')
    sizes['Spots.lua'] = (write(os.path.join(data, 'Spots.lua'), lines), count)

    wanted = set(spots) | {zone_by_name[zone] for pair in exits.values() for zone in pair[:1]} | {zone_by_name[zone] for zone in exits}
    lines = list(head) + [
        '-- Names straight from the client tables. Used only if a later client renumbers a map:',
        '-- the add-on then re-matches the zone by the name it shows in the current locale.',
        'ns.ZoneNames = {']
    for map_id in sorted(wanted):
        area = maps.get(map_id)
        pairs = ', '.join('%s = %s' % (locale, lua_string(names[locale].get(area) or english.get(area) or map_id)) for locale in LOCALES)
        lines.append('\t[%d] = { %s },' % (map_id, pairs))
    lines += ['}', '', '-- capitalMapID = { outdoorMapID, x, y }: where a route starts when you are in that city.',
              'ns.CapitalExits = {']
    for capital, (target, x, y) in sorted(exits.items()):
        lines.append('\t[%d] = { %d, %s, %s }, -- %s -> %s' % (
            zone_by_name[capital], zone_by_name[target], number(x, 2), number(y, 2), capital, target))
    lines.append('}')
    sizes['Zones.lua'] = (write(os.path.join(data, 'Zones.lua'), lines), len(wanted))

    # The trainers: the lines of Trainers.lua, and who they are, for their names in other languages.
    trainer_lines, trainers, _ = trainer_table(dump, units, wago, spec, set(zone_by_name.values()), version, listed)
    sizes['Trainers.lua'] = (write(os.path.join(data, 'Trainers.lua'), trainer_lines), len(trainers))

    # The names of the nodes and of the trainers in every language but English: Wowhead's index in
    # that language, and where it has none, pfQuest's localisation.
    counts = {}
    for locale in NAMED:
        source = SAME_NAMES.get(locale, locale)
        # pfQuest keeps Spanish in a file of its own beside the English one, in the other folders by language.
        units_of_locale = next((path for path in (os.path.join(pf_names, source, 'units.lua'), os.path.join(os.path.dirname(units), 'units-%s.lua' % source))
                                if pf_names and os.path.exists(path)), None)
        localized = read_index(wowhead, source)
        localized.update(read_pages(wowhead, source))
        node_names = pfquest.names(os.path.join(pf_objects, source, 'objects.lua'), source) if pf_names else {}
        trainer_names = pfquest.names(units_of_locale, source) if units_of_locale else {}
        out = [
            '-- GENERATED FILE: do not edit by hand. Produced by tools/build_nodes.py.',
            '-- The names of the nodes and of the trainers as the game has them in this language: Wowhead\'s',
            '-- database for WoW Forever, and where it has none, the localisation of pfQuest (MIT License,',
            '-- Copyright (c) 2017-2021 Eric Mauser / Shagu). See THIRD_PARTY_NOTICES.md.']
        if source != locale:
            out.append('-- No source has this language of its own: the names are those of %s.' % source)
        out += ['local ADDON, ns = ...', 'ns.NodeNames = ns.NodeNames or {}', 'ns.NodeNames.%s = {' % locale]
        named = 0
        for kind_id in sorted(kinds):
            kind = kinds[kind_id]
            # A name Wowhead shows in brackets is the English one, which it has no translation for.
            name = next((localized[entry]['name'] for entry in kind['entries']
                         if entry in localized and not str(localized[entry]['name']).startswith('[')), None)
            name = name or next((node_names[entry].strip() for entry in kind['entries'] if entry in node_names), None)
            if name and name != kind['name']:
                out.append('\t[%d] = %s,' % (kind_id, lua_string(name)))
                named += 1
        out += ['}', 'ns.TrainerNames = ns.TrainerNames or {}', 'ns.TrainerNames.%s = {' % locale]
        trainer_count = 0
        for npc in sorted(trainers):
            name = trainer_names.get(npc)
            if name:
                out.append('\t[%d] = %s,' % (npc, lua_string(name.strip())))
                trainer_count += 1
        out.append('}')
        write(os.path.join(addon, 'locales', 'nodes_%s.lua' % locale), out)
        counts[locale] = (named, trainer_count)

    classic_names = sorted(kind['name'] for kind in kinds.values() if kind['classic'])
    print('source: Wowhead\'s database for WoW: Forever, %d pages read; client build %s' % (len(pages), BUILD))
    print('kinds: %d (%d from the classic database and pfQuest)' % (len(kinds), len(classic_names)))
    print('patches: %d in %d zones, %d spawn points (%d from the pages of every object, %d more from GatherLite\'s table)' % (
        count, len(spots), sum(spot['count'] for zone in spots.values() for spot in zone), from_pages, more))
    print('what gathering gives: %d kinds, %d items' % (sizes['Loot.lua'][1], len(used)))
    if classic_names:
        print('no page read yet, so from the classic database and pfQuest: %s' % ', '.join(classic_names))
    if unplaced:
        print('no spawn point on a map of this client: %s' % ', '.join(sorted(unplaced)))
    if unread:
        print('only GatherLite\'s node list names, so no page read yet: %s' % ', '.join(
            '%d (%s)' % (object_id, only_listed[object_id]) for object_id in unread))
    if no_yield:
        print('nothing on record of what gathering gives, so left out: %s' % ', '.join(no_yield))
    unrecorded = sorted(kind['name'] for kind in kinds.values() if not kind['loot'])
    if unrecorded:
        print('nothing on record yet of what gathering gives, shown as such: %s' % ', '.join(unrecorded))
    for name in ('Nodes.lua', 'Loot.lua', 'Spots.lua', 'Zones.lua', 'Trainers.lua'):
        print('wrote data/%s (%d bytes, %d entries)' % (name, sizes[name][0], sizes[name][1]))
    print('names in other languages: %s' % ', '.join('%s %d nodes, %d trainers' % ((locale,) + counts[locale]) for locale in NAMED))
    return 0


def trainer_table(dump, units, wago, spec, zones, version, listed=None):
    """The lines of data/Trainers.lua: the ranks of the profession, and who teaches it and where.

    The ranks, their costs and what they ask for are the game's rule for every profession, as the
    classic database has the Artisan's; the others are as Skinning's are there. The trainers are the
    creatures the database calls a trainer of the profession, without the unused and the generic
    ones; where each stands is pfQuest's, each point checked against the database, as Skin Forever's.
    `listed` is Wowhead's list of the profession's trainers in WoW Forever, and the pages saved of
    them: its creatures are trainers as well, each by the side the list says it serves; and a
    trainer no table has, one of the game's newest, stands where the page saved for him has him.
    A trainer that does not teach every rank carries the spells of those it teaches, as the tab
    of the spells on its page in Wowhead's database has them.
    """
    ranks = spec['ranks']
    creatures = {} if not dump else {int(row['entry']): row for row in build_trainers.table(dump, 'creature_template', 'subname', {spec['trainer']})}
    listed, pages, page_spells = listed or ({}, {}, {})
    # What each trainer teaches where it is not every rank: the tab of the spells on the page saved
    # of it. The classic database's trainer table is not asked for it: Forever teaches the ranks
    # under numbers of its own, and that table's agree with these for none of Herbalism's.
    rank_spells = [spell for spell, _, _, _, _, _ in ranks]
    every = set(rank_spells)
    standings = {}
    for row in (build_trainers.table(dump, 'creature', 'id', set(creatures)) if dump else ()):
        standings.setdefault(int(row['id']), []).append((row['position_x'], row['position_y'], row['map']))
    maps = build_trainers.client_maps(wago)
    size_of = {entry['uiMap']: (entry['x'][1] - entry['x'][0]) * (entry['y'][1] - entry['y'][0]) for entry in maps}
    area_maps = {}
    for entry in maps:
        if entry['area']:
            area_maps.setdefault(entry['area'], set()).add(entry['uiMap'])
    with open(os.path.join(wago, 'AreaTable.enUS.csv'), encoding='utf-8') as handle:
        area_name = {int(row['ID']): row['AreaName_lang'] for row in csv.DictReader(handle)}
    zone_by_name = skdata.zone_name_map(skdata.load_zone_maps(wago, LOCALES))
    points_of = pfquest.load(units) if units and os.path.exists(units) else {}

    trainers, problems, unknown, by_page = [], [], [], 0
    for npc in sorted(set(creatures) | set(listed)):
        creature = creatures.get(npc)
        on_list = listed.get(npc) or {}
        name = (creature or {}).get('name') or on_list.get('name') or '?'
        if name.startswith('[UNUSED]') or name.startswith('World '):
            continue
        side = on_list.get('side') or FACTIONS.get((creature or {}).get('faction'))
        if side is None:
            problems.append('%s: whose side it serves is not on record' % name)
            continue
        # What it teaches of the ranks, from the page saved of it; nothing where there is none.
        known = page_spells.get(npc, set()) & every
        if not known and creature is None and npc in pages:
            unknown.append(name)  # taken to teach every rank, as a trainer is without the field
        candidates = []
        for area, x, y in points_of.get(npc, {}).get('points') or []:
            ui_maps = sorted(area_maps.get(area, ()))
            if len(ui_maps) != 1 or ui_maps[0] not in zones:
                continue  # a place on a map the client has not, or on more than one
            entry = next((m for m in maps if m['uiMap'] == ui_maps[0]), None)
            agreed = [place for world in standings.get(npc, ()) for place in [entry and build_trainers.on_map(world, entry)]
                      if place and abs(place[0] - x) <= build_trainers.AGREES and abs(place[1] - y) <= build_trainers.AGREES]
            candidates.append({'mapID': ui_maps[0], 'x': x, 'y': y, 'agrees': bool(agreed), 'area': area})
        if not candidates and npc in pages:
            # A trainer no table has: where the page saved for him has him, one standing place a map.
            seen = set()
            for zone, x, y in pages[npc]:
                if zone_by_name.get(zone) in zones and zone not in seen:
                    seen.add(zone)
                    candidates.append({'mapID': zone_by_name[zone], 'x': x, 'y': y, 'agrees': None, 'area': None, 'zone': zone})
            by_page += 1 if candidates else 0
        # One standing place shows both on a capital's own map and on the map of the land round it:
        # the capital's is kept, being the closer view.
        agreeing = [c for c in candidates if c['agrees']]
        kept = candidates
        if agreeing:
            closest = min(size_of[c['mapID']] for c in agreeing)
            kept = [c for c in agreeing if size_of[c['mapID']] == closest]
        if not kept:
            problems.append('%s: no point %s' % (name, 'on record' if creature is None else 'pfQuest and the client agree on'))
            continue
        trainers.append({'npc': npc, 'name': name, 'side': side, 'points': kept, 'ranks': [spell for spell in rank_spells if spell in known]})

    head = [
        '-- Who teaches the profession: the creature table of cMaNGOS classic-db (GPL-3.0). Where each trainer',
        '-- stands: pfQuest (MIT), each point checked against the database.']
    if listed:
        head += ['-- The trainers are Wowhead\'s list of those of the profession in WoW: Forever as well, each by the',
                 '-- side the list says it serves; a trainer no table has stands where the page saved for him has him.']
    head[-1] += ' See THIRD_PARTY_NOTICES.md.'
    lines = ['-- GENERATED FILE: do not edit by hand. Produced by tools/build_nodes.py for %s %s.' % (spec['title'], version)] + head + [
        'local ADDON, ns = ...',
        '',
        '-- The ranks of the profession, the lowest first: the spell that is learned, what the lesson costs in copper,',
        '-- the skill and the character level a trainer asks for, and the most skill the rank reaches. These are',
        '-- the game\'s rule for every profession; the Artisan\'s is as the classic database has it.',
        'ns.Ranks = {',
    ]
    for spell, label, cap, cost, need, level in ranks:
        lines.append('\t{ spell = %d, cost = %d, need = %d, level = %d, cap = %d }, -- %s' % (spell, cost, need, level, cap, label))
    lines += ['}', '',
              '-- The trainers: npcID = { "name", "A", "H" or "AH" (the side it serves), { { mapID, x, y }, ... },',
              '-- { the spells of the ranks it teaches } }, with x and y as shares of the map from its left edge',
              '-- and from its top; the last field is there for a trainer that does not teach every rank only.',
              'ns.Trainers = {']
    for trainer in trainers:
        points = ', '.join('{ %d, %s, %s }' % (p['mapID'], share(p['x']), share(p['y'])) for p in trainer['points'])
        where = ' / '.join(dict.fromkeys(area_name.get(p['area']) or p.get('zone') or '?' for p in trainer['points']))
        ranks_taught = ', '.join(str(spell) for spell in trainer['ranks'])
        lines.append('\t[%d] = { %s, "%s", { %s }%s }, -- %s' % (
            trainer['npc'], lua_string(trainer['name']), trainer['side'], points,
            (', { %s }' % ranks_taught) if len(trainer['ranks']) not in (0, len(rank_spells)) else '', where))
    lines.append('}')
    print('trainers: %d (%d standing by their page in Wowhead\'s database, the rest by pfQuest; %d teach some of the ranks only)' % (
        len(trainers), by_page,
        sum(1 for trainer in trainers if trainer['ranks'] and len(trainer['ranks']) != len(rank_spells))))
    for name in unknown:
        print('  nothing on record of what %s teaches: taken to teach every rank' % name)
    for problem in problems:
        print('  trainer not placed: ' + problem)
    return lines, [trainer['npc'] for trainer in trainers], by_page


if __name__ == '__main__':
    sys.exit(main(*sys.argv[1:13]) or 0)
