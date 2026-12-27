"""Emits the add-on's Lua data files from the original add-on's tables and the client map tables.

Usage: python -I build_data.py <original-addon-folder> <wago-dir> <addon-output-folder> <client-build>
       [optional: <pfquest-units.lua> <pfquest-esES-units.lua> <skin-to-win-Data.lua> <cmangos-full.sql.gz>
                  [<wowhead-skinnable.json> [<wowhead-forever-npcs-dir>]]]

With the first four, all or none: the skinnable creatures the original add-on did not list are
added, every creature gets the spawn points pfQuest holds for it today, data/Skins.lua is written
with what a skin of each creature gives, and the creatures of the original's lists that WoW Forever
has no skin of on record are left out. With the fifth as well, what can be skinned in WoW Forever
is Wowhead's own list of it: the creatures on that list that nothing else added are added too. With
the sixth as well, the creatures whose pages of Wowhead's database for WoW Forever are saved there,
one file to a creature, get the spawn points those pages show in the zones nothing else had them in
(the zones new in Forever), and, in a zone they were already in, the page's points that lie beyond
an area's reach of every point there. In the capital cities nothing stands but what those pages
place there: the odd stray point the other sources put inside one is dropped. What a skin gives is
the page's list for its Skinning tab for every creature whose page was read, and Skin to Win's for
the others.

<wago-dir> holds UiMapAssignment.csv and AreaTable.<locale>.csv exported from wago.tools for
<client-build> (for example 1.60.1.70205).

Writes <addon-output-folder>/data/{Creatures,Spots,Zones}.lua and prints what it did,
including every spawn group the cleaning step removed.
"""
import collections
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import skdata

LOCALES = ('enUS', 'esES', 'deDE', 'frFR', 'ptBR', 'itIT', 'ruRU', 'esMX', 'zhCN', 'zhTW', 'koKR')
# Where a route should begin when the character is standing inside a capital city.
CAPITAL_EXITS = {
    'Orgrimmar': ('Durotar', 0.52, 0.14),
    'Stormwind City': ('Elwynn Forest', 0.32, 0.50),
    'Ironforge': ('Dun Morogh', 0.54, 0.35),
    'Darnassus': ('Teldrassil', 0.55, 0.83),
    'Thunder Bluff': ('Mulgore', 0.47, 0.60),
    'Undercity': ('Tirisfal Glades', 0.62, 0.64),
}
HEADER = (
    '-- GENERATED FILE: do not edit by hand. Produced by tools/build_data.py from Skinning Forever %s.\n'
    '-- Creature metadata: cMaNGOS classic-db (GPL-3.0). Spawn coordinates: pfQuest (MIT).\n'
    '-- Map IDs and names: WoW Forever client tables, build %s. See THIRD_PARTY_NOTICES.md.\n'
)
# The lines naming the other sources, set by main() when they were read.
SOURCES = ''


def head(version, build):
    return HEADER % (version, build) + SOURCES


SOURCES_TEXT = chr(10).join((
    '-- Skinnable creatures, and what a skin of each gives with how likely each result is: Skin to Win',
    '-- (MIT License, Copyright (c) 2026 T-ayy-lor), from Wowhead' + chr(39) + 's WoW Forever database.',
    '-- Spawn points: pfQuest' + chr(39) + 's own tables as they stand today. Models and ranks of the',
    '-- added creatures: the classic creature table of cMaNGOS. See THIRD_PARTY_NOTICES.md.',
)) + chr(10)
# Said with the lines above when the pages of Wowhead's database for WoW Forever were read too.
PAGES_TEXT = chr(10).join((
    '-- Spawn points of the creatures whose pages were read in Wowhead' + chr(39) + 's database for WoW Forever:',
    '-- in the zones new in Forever, where else no point of theirs stood, and in the capital cities.',
    '-- What a skin gives where the creature' + chr(39) + 's page was read: the list for its Skinning tab,',
    '-- the counts Skin to Win' + chr(39) + 's tables are built from, as they stand today.',
)) + chr(10)


def emit_skins(path, report, version, build):
    lines = [head(version, build), 'local ADDON, ns = ...',
             '-- What one skin of a creature gives, the likeliest first: creatureID = { { itemID, chance in percent }, ... }',
             'ns.Skins = {']
    for creature_id in sorted(report['skins']):
        results = ', '.join('{ %d, %d }' % (item, chance) for item, chance in report['skins'][creature_id])
        lines.append('\t[%d] = { %s },' % (creature_id, results))
    lines += ['}', '', "-- The items above, by the name the game's tables give them in English.", 'ns.Items = {']
    for item, name in sorted(report['items'].items()):
        lines.append('\t[%d] = %s,' % (item, lua_string(name)))
    lines += ['}', '', '-- tier = the item that leather is', 'ns.LeatherItems = {']
    for tier in ('light', 'medium', 'heavy', 'thick', 'rugged'):
        if tier in report['leatherItems']:
            lines.append('\t%s = %d,' % (tier, report['leatherItems'][tier]))
    lines.append('}')
    return _write(path, lines), len(report['skins'])


def lua_string(text):
    return '"' + str(text).replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n') + '"'


def number(value, digits=3):
    text = ('%.' + str(digits) + 'f') % value
    return '0' if text.strip('0.') in ('', '-') else text.rstrip('0').rstrip('.')


def source_version(addon):
    try:
        with open(os.path.join(addon, 'SkinningForeverBeta.toc'), encoding='utf-8') as handle:
            return re.search(r'^##\s*Version:\s*(\S+)', handle.read(), re.M).group(1)
    except (OSError, AttributeError):
        return '?'


def emit_creatures(path, creatures, version, build):
    lines = [head(version, build), 'local ADDON, ns = ...', 'ns.Creatures = {',
             '\t-- creatureID = { name, minLevel, maxLevel, displayID (0 = none), family, flags }',
             '\t-- flags: 1 = rare, 2 = elite, 4 = new in Forever']
    for creature_id in sorted(creatures):
        creature = creatures[creature_id]
        low, high = creature['level'] or (0, 0)
        lines.append('\t[%d] = { %s, %d, %d, %d, %s, %d },' % (
            creature_id, lua_string(creature['name']), low, high, creature['model'] or 0,
            lua_string(creature['family'] or ''), creature['flags']))
    lines.append('}')
    return _write(path, lines), len(creatures)


def emit_spots(path, report, names, version, build):
    lines = [head(version, build), 'local ADDON, ns = ...', 'ns.Spots = {',
             '\t-- uiMapID = { { x, y, spawnPoints, creatureID, ... }, ... }']
    count = 0
    for zone in sorted(report['spots'], key=lambda z: names[z]):
        spots = report['spots'][zone]
        lines.append('\t[%d] = { -- %s' % (names[zone], zone))
        for spot in spots:
            ids = ', '.join(str(cid) for cid in sorted(spot['creatures']))
            lines.append('\t\t{ %s, %s, %d, %s },' % (number(spot['x']), number(spot['y']), spot['count'], ids))
        lines.append('\t},')
        count += len(spots)
    lines.append('}')
    return _write(path, lines), count


def emit_zones(path, zone_maps, report, names, version, build):
    wanted = set(report['spots']) | {target for target, _, _ in CAPITAL_EXITS.values()} | set(CAPITAL_EXITS)
    lines = [head(version, build), 'local ADDON, ns = ...',
             '-- Names straight from the client tables. Used only if a later client renumbers a map:',
             '-- the add-on then re-matches the zone by the name it shows in the current locale.',
             'ns.ZoneNames = {']
    entries = 0
    for zone in sorted(wanted, key=lambda z: names.get(z, -1)):
        ui_map_id = names.get(zone)
        if ui_map_id is None:
            continue
        localized = next(iter(zone_maps[ui_map_id]['areas'].values()))
        pairs = ', '.join('%s = %s' % (locale, lua_string(localized.get(locale) or zone)) for locale in LOCALES)
        lines.append('\t[%d] = { %s },' % (ui_map_id, pairs))
        entries += 1
    lines.append('}')
    lines += ['', '-- capitalMapID = { outdoorMapID, x, y }: where a route starts when you are in that city.',
              'ns.CapitalExits = {']
    skipped = []
    for capital, (target, x, y) in sorted(CAPITAL_EXITS.items()):
        if capital in names and target in names:
            lines.append('\t[%d] = { %d, %s, %s }, -- %s -> %s' % (names[capital], names[target], number(x, 2), number(y, 2), capital, target))
        else:
            skipped.append(capital)
    lines.append('}')
    return _write(path, lines), entries, skipped


def emit_creature_names(path, creatures, localized, version):
    header = [
        '-- GENERATED FILE: do not edit by hand. Produced by tools/build_data.py from Skinning Forever %s.' % version,
        '-- Spanish creature names: pfQuest localisation (MIT License, Copyright (c) 2017-2021 Eric Mauser / Shagu),',
        '-- ' + ('its own tables, and the copy the original add-on shipped.' if SOURCES else 'as the original add-on shipped it.'),
        '-- See THIRD_PARTY_NOTICES.md.',
    ]
    lines = header + [
        'local ADDON, ns = ...',
        'ns.CreatureNames = ns.CreatureNames or {}',
        'ns.CreatureNames.esES = {',
    ]
    count = 0
    for creature_id in sorted(creatures):
        name = localized.get(creature_id)
        if name:
            lines.append('\t[%d] = %s,' % (creature_id, lua_string(name)))
            count += 1
    lines.append('}')
    return _write(path, lines), count


def _write(path, lines):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8', newline='\n') as handle:
        handle.write('\n'.join(lines) + '\n')
    return os.path.getsize(path)


def main(addon, wago_dir, output, build='unknown', *extra_paths):
    global SOURCES
    version = source_version(addon)
    zone_maps = skdata.load_zone_maps(wago_dir, LOCALES)
    names = skdata.zone_name_map(zone_maps)
    # The paths after the first four come all or none, then one at a time.
    pages = skdata.wowhead_points(extra_paths[5], zone_maps) if len(extra_paths) == 6 else {}
    page_skins = skdata.wowhead_skins(extra_paths[5]) if len(extra_paths) == 6 else {}
    extra = skdata.read_extra(wago_dir, *extra_paths[:5], pages=pages, page_skins=page_skins) \
        if len(extra_paths) in (4, 5, 6) else None
    SOURCES = SOURCES_TEXT + (PAGES_TEXT if pages else '') if extra else ''
    report = skdata.build(os.path.join(addon, 'data', 'HunterSeed.lua'),
                          os.path.join(addon, 'data', 'HunterSeed_esES.lua'), zone_maps, extra=extra)
    summary = skdata.summary(report)
    missing = sorted(set(report['spots']) - set(names))
    if missing:
        print('ERROR: no UIMapID in the client table for: %s' % ', '.join(missing))
        return 1
    data_dir = os.path.join(output, 'data')
    sizes = {
        'Creatures.lua': emit_creatures(os.path.join(data_dir, 'Creatures.lua'), report['creatures'], version, build),
        'Spots.lua': emit_spots(os.path.join(data_dir, 'Spots.lua'), report, names, version, build),
        os.path.join('locales', 'creatures_esES.lua'): emit_creature_names(
            os.path.join(output, 'locales', 'creatures_esES.lua'), report['creatures'],
            report['loc'].get('beasts') or {}, version),
    }
    if extra:
        sizes['Skins.lua'] = emit_skins(os.path.join(data_dir, 'Skins.lua'), report, version, build)
    zone_size, zone_entries, skipped_capitals = emit_zones(
        os.path.join(data_dir, 'Zones.lua'), zone_maps, report, names, version, build)
    sizes['Zones.lua'] = (zone_size, zone_entries)
    for (zone, creature_id), coords in sorted(report['dropped'].items(), key=lambda kv: (-len(kv[1]), kv[0])):
        print('removed %-24s %-30s level %-7s %3d pts (zone band %s)' % (
            zone, report['creatures'][creature_id]['name'], report['creatures'][creature_id]['level'], len(coords),
            '%d-%d' % report['bands'][zone]))
    print('\nsource: Skinning Forever %s, client build %s' % (version, build))
    print('creatures: %d (%d placed on the map)' % (sizes['Creatures.lua'][1], summary['creatures_shown']))
    print('spots: %d in %d zones, %d spawn points' % (summary['spots'], summary['zones'], summary['points']))
    print('cleaning: removed %d spawn groups / %d points' % (summary['dropped_groups'], summary['dropped_points']))
    if extra:
        placed = [cid for cid in report['joined'] if cid in report['shown']]
        print('joined: %d more creatures known to be skinnable, %d of them placed on the map' % (len(report['joined']), len(placed)))
        if report.get('listed'):
            print("from Wowhead's list of the skinnable in WoW Forever: %d more creatures, %d of them placed on the map" % (
                len(report['listed']), sum(1 for cid in report['listed'] if cid in report['shown'])))
        print('spawn points refreshed from pfQuest: %d groups grew by %d points' % report['refreshed'])
        if extra['pages']:
            print("spawn points from the pages of %d creatures in Wowhead's database for WoW Forever: %d groups, and %d points where the other sources have none"
                  % (len(extra['pages']), report['fromPages'], report['beyondPages']))
        if report.get('capitalKept') or report.get('capitalDropped'):
            print('in the capital cities: %d creatures stand where their pages place them; %d stray groups of the other sources dropped, %d points'
                  % (len(report['capitalKept']), len(report['capitalDropped']),
                     sum(size for _, _, size in report['capitalDropped'])))
        print('what a skin gives: %d creatures, %d items' % (len(report['skins']), len(report['items'])))
        if report.get('skinsFromPages'):
            print("of them %d by the list for the Skinning tab of their page in Wowhead's database for WoW Forever, "
                  '%d of which Skin to Win has none on record' % (len(report['skinsFromPages']), report['skinsOnlyFromPages']))
        families = collections.Counter(family or 'no family' for _, _, family, _ in report['unskinnable'])
        if families:
            print('left out: %d beasts the original listed, of which WoW Forever has no skin on record: %s' % (
                len(report['unskinnable']), ', '.join('%s %d' % pair for pair in families.most_common())))
    if skipped_capitals:
        print('WARNING: no map ID for capitals: %s' % ', '.join(skipped_capitals))
    for name, (size, count) in sizes.items():
        print('wrote %s (%d bytes, %d entries)' % (name if os.sep in name else os.path.join('data', name), size, count))
    return 0


if __name__ == '__main__':
    sys.exit(main(*sys.argv[1:11]))
