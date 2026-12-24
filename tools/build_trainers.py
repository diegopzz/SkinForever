"""Writes data/Trainers.lua: who teaches Skinning, what each rank asks, and where each trainer stands.

Usage: python -I build_trainers.py <cmangos full.sql.gz> <pfquest units.lua> <pfquest units-esES.lua>
       <wago-dir> <addon-folder> [<wowhead-trainers-dir>]

The trainers, the ranks and their requirements are read out of a server database's trainer and
creature tables (cMaNGOS classic-db, GPL-3.0), as text. Where each trainer stands is pfQuest's
(MIT), by area, mapped to the client's map IDs with the client tables exported from wago.tools;
the Spanish names are pfQuest's localisation.

Each point is checked against where the same database has the trainer standing, in world
coordinates, which the client's map table turns into a point on a map. A point the database agrees
with is kept; one of several that it does not is dropped; where it agrees with none, pfQuest's is
kept and said so, for it was the right one where the two were checked against the game. The build
stops on a trainer without a point, or whose map is not one the add-on already names.

With the sixth path, the trainers are on Wowhead's list of those of Skinning in WoW Forever as
well, saved from the trainers tab of the page of the profession, each by the side the list says
it serves; and a trainer no table has stands where the page saved for him in that folder has him.
A trainer that does not teach every rank carries the spells of those it teaches. The spells of
the ranks are those the trainers of WoW Forever teach; the classic database has the same ranks
under other numbers, by which what each rank asks is read.
"""
import csv
import gzip
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cmangos  # noqa: E402
import pfquest  # noqa: E402
import skdata  # noqa: E402

# The spell that is learned with each rank of Skinning, and the most skill the rank reaches.
# The caps are the game's rule for every profession; they are in none of the tables read here.
# These spells are the classic database's, whose trainers teach them; what a rank asks is read
# under them.
RANKS = ((8615, 'Apprentice', 75), (8619, 'Journeyman', 150), (8620, 'Expert', 225), (10769, 'Artisan', 300))
# The same ranks by the spells the trainers of WoW Forever teach, as the tab of the spells on their
# pages in Wowhead's database has them (Maris Granger's, for one). The client names each of these
# as the profession alone, and the ones above by their rank; a character in Forever comes to know
# these, so these are what the add-on asks the game about, and the strings name the ranks.
TAUGHT = (8613, 8617, 8618, 10768)
# The faction number of the trainers, and the side each belongs to. Each was told from the other
# creatures that share it: 12 with the people of Elwynn Forest, 68 with the Deathguard of Tirisfal
# Glades, and so on. A number that is not here stops the build.
FACTIONS = {12: 'A', 55: 'A', 80: 'A', 29: 'H', 68: 'H', 104: 'H', 126: 'H'}
LOCALES = ('enUS', 'esES')
AGREES = 0.01  # two points closer than this, as a share of the map, are the same place


def table(path, name, key, wanted):
    """The rows of `table` whose column `key` is in `wanted`, each with its columns by name."""
    columns, out, reading = [], [], False
    with gzip.open(path, 'rt', encoding='utf-8', errors='replace') as handle:
        for raw in handle:
            line = raw.strip()
            if reading:
                match = re.match('`(' + cmangos.B + 'w+)`', line)
                if match:
                    columns.append(match.group(1).lower())  # the dump spells them its own way
                    continue
                reading = False
            if line.startswith('CREATE TABLE `' + name + '` ('):
                reading, columns = True, []
            elif columns and line.startswith('INSERT INTO `' + name + '`'):
                at = columns.index(key)
                for row in cmangos._rows(line):
                    values = cmangos._values(row)
                    if values and values[at] in wanted:
                        out.append(dict(zip(columns, values)))
            elif out and line.startswith('CREATE TABLE'):
                break
    return out


def ranks(dump):
    """The ranks as the trainers ask them; they have to agree."""
    wanted = {spell for spell, _, _ in RANKS}
    asked = {}
    for row in table(dump, 'npc_trainer', 'spell', wanted):
        asked.setdefault(row['spell'], set()).add((row['spellcost'] or 0, row['reqskillvalue'] or 0, row['reqlevel'] or 0))
    out = []
    for index, (spell, name, cap) in enumerate(RANKS):
        if len(asked.get(spell, ())) != 1:
            raise SystemExit('the trainers do not agree on what %s Skinning (spell %d) asks: %s' % (name, spell, sorted(asked.get(spell, ()))))
        cost, need, level = next(iter(asked[spell]))
        out.append({'spell': TAUGHT[index], 'name': name, 'cost': cost, 'need': need, 'level': level, 'cap': cap})
    return out


def client_maps(wago):
    """What each map shows, in world coordinates: its legacy map and the rectangle of the world on it."""
    maps = []
    with open(os.path.join(wago, 'UiMapAssignment.csv'), encoding='utf-8') as handle:
        for row in csv.DictReader(handle):
            region = [float(row['Region_%d' % index]) for index in range(6)]
            maps.append({
                'uiMap': int(row['UiMapID']), 'map': int(row['MapID']), 'area': int(row['AreaID']),
                # [least x, least y, least z, greatest x, greatest y, greatest z] of the world on the map
                'x': (region[0], region[3]), 'y': (region[1], region[4]),
            })
    return maps


def on_map(world, entry):
    """`world` (x, y, legacy map) as a point on `entry`'s map, or None where it is not on that map.

    In the world's coordinates x grows to the north and y to the west; on a map x grows to the east
    and y to the south.
    """
    x, y, legacy = world
    if legacy != entry['map'] or not entry['x'][0] <= x <= entry['x'][1] or not entry['y'][0] <= y <= entry['y'][1]:
        return None
    return (entry['y'][1] - y) / (entry['y'][1] - entry['y'][0]), (entry['x'][1] - x) / (entry['x'][1] - entry['x'][0])


def standing_text(standings, maps):
    """Where the database has a creature standing, as a point on each map that shows that place."""
    places = []
    for world in standings:
        for entry in maps:
            place = entry['area'] and on_map(world, entry)
            if place:
                places.append('map %d (%.3f, %.3f)' % (entry['uiMap'], place[0], place[1]))
    return ' and '.join(places) or 'no point on a named map'


def main(dump, units, units_es, wago, addon, trainers_dir=None):
    taught = table(dump, 'npc_trainer', 'spell', {spell for spell, _, _ in RANKS})
    # Wowhead's list of the trainers of Skinning in WoW Forever, and the pages saved of them.
    listed = skdata.wowhead_trainers(os.path.join(trainers_dir, 'skinning-enUS.json')) if trainers_dir else {}
    zone_maps = skdata.load_zone_maps(wago, LOCALES)
    zone_by_name = skdata.zone_name_map(zone_maps)
    pages = skdata.wowhead_points(trainers_dir, zone_maps) if trainers_dir else {}
    page_spells = skdata.wowhead_teaches(trainers_dir) if trainers_dir else {}
    taught_ids = {row['entry'] for row in taught}
    trainers = sorted(taught_ids | set(listed))
    creatures = {row['entry']: row for row in table(dump, 'creature_template', 'entry', set(trainers))}
    standings = {}
    for row in table(dump, 'creature', 'id', set(trainers)):
        standings.setdefault(row['id'], []).append((row['position_x'], row['position_y'], row['map']))
    maps = client_maps(wago)
    size_of = {entry['uiMap']: (entry['x'][1] - entry['x'][0]) * (entry['y'][1] - entry['y'][0]) for entry in maps}
    area_maps = {}
    for entry in maps:
        if entry['area']:
            area_maps.setdefault(entry['area'], set()).add(entry['uiMap'])
    zone_names = {}
    with open(os.path.join(wago, 'AreaTable.enUS.csv'), encoding='utf-8') as handle:
        for row in csv.DictReader(handle):
            zone_names[int(row['ID'])] = row['AreaName_lang']
    with open(os.path.join(addon, 'data', 'Zones.lua'), encoding='utf-8') as handle:
        named = {int(value) for value in re.findall(r'^\t\[(\d+)\] = \{', handle.read(), re.M)}
    with open(os.path.join(addon, 'SkinForever.toc'), encoding='utf-8') as handle:
        found = re.search(r'^##\s*Version:\s*(\S+)', handle.read(), re.M)
    version = found.group(1) if found else '?'

    spanish, points_of = pfquest.names(units_es, 'esES'), pfquest.load(units)
    trainers_out, problems, notes, by_page = [], [], [], 0
    for npc in trainers:
        creature = creatures.get(npc)
        on_list = listed.get(npc) or {}
        if not creature and npc not in listed:
            problems.append('trainer %d is in no creature table' % npc)
            continue
        name = (creature or {}).get('name') or on_list.get('name') or '?'
        faction = on_list.get('side') or FACTIONS.get((creature or {}).get('faction'))
        if faction is None:
            problems.append('%s: whose side it serves is not on record' % name)
        # Which ranks it teaches, by their places among them: the database's trainer table has them
        # under its spells, the tab of the spells on its page under those Forever teaches.
        if creature:
            places = {index for index, (spell, _, _) in enumerate(RANKS) if spell in {int(row['spell']) for row in taught if row['entry'] == npc}}
        else:
            places = {index for index, spell in enumerate(TAUGHT) if spell in page_spells.get(npc, set())}
        if creature and len(places) != len(RANKS):
            notes.append('%s teaches %d of the %d ranks' % (name, len(places), len(RANKS)))
        if not creature and not places:
            notes.append('nothing on record of what %s teaches: taken to teach every rank' % name)

        # pfQuest's points, each on its map; then which of them the database agrees with.
        candidates = []
        for area, x, y in points_of.get(npc, {}).get('points') or []:
            ui_maps = sorted(area_maps.get(area, ()))
            if len(ui_maps) != 1 or ui_maps[0] not in named:
                problems.append('%s: area %d is on maps %s, of which the add-on names %s' % (
                    name, area, ui_maps, [m for m in ui_maps if m in named] or 'none'))
                continue
            ui_map = ui_maps[0]
            entry = next((m for m in maps if m['uiMap'] == ui_map), None)
            agreed = []
            for world in standings.get(npc, ()):
                place = entry and on_map(world, entry)
                if place and abs(place[0] - x) <= AGREES and abs(place[1] - y) <= AGREES:
                    agreed.append(place)
            candidates.append({'mapID': ui_map, 'x': x, 'y': y, 'agrees': bool(agreed), 'area': area})
        if not candidates and npc in pages:
            # A trainer no table has: where the page saved for him has him, one standing place a map.
            seen = set()
            for zone, x, y in pages[npc]:
                map_id = zone_by_name.get(zone)
                if map_id in named and map_id not in seen:
                    seen.add(map_id)
                    candidates.append({'mapID': map_id, 'x': x, 'y': y, 'agrees': None, 'area': None, 'zone': zone})
                    by_page += 1
        # One standing place shows both on a capital's own map and on the map of the land round it:
        # the capital's is kept, being the closer view.
        agreeing = [c for c in candidates if c['agrees']]
        if agreeing:
            closest = min(size_of[c['mapID']] for c in agreeing)
            kept = [c for c in agreeing if size_of[c['mapID']] == closest]
        else:
            kept = candidates
        if not candidates:
            problems.append('%s: no point %s' % (name, 'on record' if creature is None else 'pfQuest and the database agree on'))
            continue
        standing = standing_text(standings.get(npc, ()), maps) if creature else ''
        if creature and not kept[0]['agrees']:
            notes.append('%s: pfQuest has it at %s; the database has it standing at %s. pfQuest\'s is kept.' % (
                name, ' and '.join('map %d (%.3f, %.3f)' % (c['mapID'], c['x'], c['y']) for c in candidates), standing))
        # A point left out is spoken of for a trainer the tables know: only they were checked.
        for dropped in ([c for c in candidates if c not in kept] if creature else []):
            notes.append('%s: the point on map %d (%.3f, %.3f) is left out: %s' % (
                name, dropped['mapID'], dropped['x'], dropped['y'],
                'it is the same place, on a wider map' if dropped['agrees'] else 'the database has it standing at ' + standing))
        trainers_out.append({'npc': npc, 'name': name, 'spanish': spanish.get(npc), 'faction': faction, 'points': kept,
                            'ranks': [TAUGHT[index] for index in sorted(places)]})
    if problems:
        raise SystemExit('the trainers could not all be placed:\n  ' + '\n  '.join(problems))

    head = [
        '-- Who teaches Skinning and what each rank asks: the trainer and creature tables of cMaNGOS classic-db',
        '-- (GPL-3.0). Where each trainer stands: pfQuest (MIT), each point checked against the database.']
    if listed:
        head += ['-- The trainers are on Wowhead\'s list of those of Skinning in WoW: Forever as well, each by the',
                 '-- side the list says it serves; a trainer no table has stands where the page saved for him has him, and teaches the',
                 '-- ranks the tab of the spells on that page has him teach.']
    head[-1] += ' Spanish names: pfQuest\'s localisation. See THIRD_PARTY_NOTICES.md.'
    lines = ['-- GENERATED FILE: do not edit by hand. Produced by tools/build_trainers.py for Skin Forever %s.' % version] + head + [
        'local ADDON, ns = ...',
        '',
        '-- The ranks of Skinning, the lowest first: the spell that is learned, what the lesson costs in copper,',
        '-- the skill and the character level a trainer asks for, and the most skill the rank reaches. The last is',
        '-- the game\'s rule for every profession, 75 a rank; it is in none of the tables this was read from.',
        '-- The spells are those the trainers of WoW Forever teach, as the tab of the spells on their pages in',
        '-- Wowhead\'s database has them; the client names each as the profession alone, and the strings name the rank.',
        'ns.Ranks = {',
    ]
    for rank in ranks(dump):
        lines.append('\t{ spell = %d, cost = %d, need = %d, level = %d, cap = %d }, -- %s' % (
            rank['spell'], rank['cost'], rank['need'], rank['level'], rank['cap'], rank['name']))
    lines += ['}', '',
              '-- The trainers: npcID = { "name", "name in Spanish", "A", "H" or "AH" (the side it serves),',
              '-- { { mapID, x, y }, ... }, { the spells of the ranks it teaches } }, with x and y as shares of the map',
              '-- from its left edge and from its top; the last field is there for a trainer that does not teach',
              '-- every rank only.',
              'ns.Trainers = {']
    for trainer in trainers_out:
        points = ', '.join('{ %d, %s, %s }' % (p['mapID'], share(p['x']), share(p['y'])) for p in trainer['points'])
        names = ', '.join(quoted(value) for value in (trainer['name'], trainer['spanish'] or trainer['name']))
        where = ' / '.join(dict.fromkeys(zone_names.get(p['area']) or p.get('zone') or '?' for p in trainer['points']))
        ranks_taught = (', { %s }' % ', '.join(str(spell) for spell in trainer['ranks'])) if trainer['ranks'] and len(trainer['ranks']) != len(RANKS) else ''
        lines.append('\t[%d] = { %s, "%s", { %s }%s }, -- %s' % (trainer['npc'], names, trainer['faction'], points, ranks_taught, where))
    lines.append('}')
    target = os.path.join(addon, 'data', 'Trainers.lua')
    with open(target, 'w', encoding='utf-8', newline='\n') as handle:
        handle.write('\n'.join(lines) + '\n')

    print('trainers: %d, standing in %d places (%d on Wowhead\'s list and in no trainer table, %d standing by their page)' % (
        len(trainers_out), sum(len(t['points']) for t in trainers_out), sum(1 for t in trainers_out if t['npc'] not in taught_ids), by_page))
    for trainer in trainers_out:
        # A point by a page has no zone of the tables: it is named as the page named it, and the
        # database has nothing to say of it.
        place = '; '.join('%s, map %d (%.1f, %.1f)%s' % (
            zone_names.get(p['area']) or p.get('zone'), p['mapID'], p['x'] * 100, p['y'] * 100,
            ', not where the database has it' if p['agrees'] is False else '') for p in trainer['points'])
        print('  %-22s %s  %s' % (trainer['name'], trainer['faction'], place))
    for note in notes:
        print('  note: ' + note)
    print('wrote %s (%d bytes)' % (target, os.path.getsize(target)))
    return 0


def share(value):
    text = '%.3f' % value
    return '0' if text.strip('0.') in ('', '-') else text.rstrip('0').rstrip('.')


def quoted(text):
    return '"' + str(text).replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n') + '"'


if __name__ == '__main__':
    sys.exit(main(*sys.argv[1:7]))
