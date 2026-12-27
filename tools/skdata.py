"""Builds the skinning database shipped by the add-on from the original add-on's generated tables.

Inputs (all read-only, passed in by path):
  * the original ``HunterSeed.lua`` / ``HunterSeed_esES.lua`` (creature metadata + spawn points)
  * client tables exported from wago.tools for the target build (UiMapAssignment, AreaTable per locale)

Everything here is deterministic so the emitted Lua only changes when an input changes.

Usage as a module:  from skdata import build ; report = build(...)
"""
import collections
import csv
import json
import math
import os
import re
import statistics

import cmangos
import lua_literal
import luatable
import pfquest

SEED_GLOBALS = 'PelteriaPorZona_HunterSeed'

# The other sources put the odd stray point inside a city, a rabbit in Darnassus. In a capital
# only what the pages of Wowhead's database place there is kept, the Royal Guards of Stormwind
# among them; nothing else stands in one.
CAPITALS = {'Orgrimmar', 'Stormwind City', 'Ironforge', 'Darnassus', 'Thunder Bluff', 'Undercity'}

FLAG_RARE, FLAG_ELITE, FLAG_NEW_IN_FOREVER = 1, 2, 4
LEVEL_TOLERANCE = 10   # a spawn group is implausible if it misses the zone's level band by more than this
# In zone units (0-1). Every spawn point of a spot lies within this of the spot's centre. 0.05 gives
# ~38% fewer icons than the original 16x16 grid while keeping points closer to their icon than it did.
CLUSTER_RADIUS = 0.05

# What one skin gives, from Skin to Win's tables: a result is kept from this chance on, this many at most.
SKIN_CHANCE_MINIMUM = 0.01
SKIN_RESULTS = 6
LEATHERS = {'light': 'Light Leather', 'medium': 'Medium Leather', 'heavy': 'Heavy Leather',
            'thick': 'Thick Leather', 'rugged': 'Rugged Leather'}
# The creature table's ranks: 0 normal, 1 elite, 2 rare elite, 3 boss, 4 rare.
RANK_RARE, RANK_ELITE = (2, 4), (1, 2, 3)
# What Skin to Win's tables give as the level of a boss the game shows as "??": not a level.
NO_LEVEL = 9999


# ----------------------------------------------------------------------------------------------
# client tables: UIMapID <-> names
# ----------------------------------------------------------------------------------------------

def _read_csv(path):
    with open(path, encoding='utf-8-sig', newline='') as handle:
        return list(csv.DictReader(handle))


def load_zone_maps(wago_dir, build_locales):
    """Return {uiMapID: {'areas': {areaID: {locale: name}}, 'legacyMap': int}} from client tables."""
    assignment = os.path.join(wago_dir, 'UiMapAssignment.csv')
    if not os.path.exists(assignment):
        return None
    names = {}
    for locale in build_locales:
        path = os.path.join(wago_dir, 'AreaTable.%s.csv' % locale)
        if os.path.exists(path):
            names[locale] = {int(row['ID']): row['AreaName_lang'] for row in _read_csv(path)}
    maps = {}
    for row in _read_csv(assignment):
        ui_map_id, area_id = row.get('UiMapID'), row.get('AreaID')
        if not ui_map_id or not area_id:
            continue
        entry = maps.setdefault(int(ui_map_id), {'areas': {}, 'legacyMap': int(row.get('MapID') or 0)})
        entry['areas'][int(area_id)] = {locale: table.get(int(area_id)) for locale, table in names.items()}
    return maps


def zone_name_map(zone_maps, locale='enUS'):
    """English zone name -> UIMapID, for zones (one area per map; multi-area maps are skipped)."""
    result = {}
    for ui_map_id, entry in (zone_maps or {}).items():
        area_names = {names.get(locale) for names in entry['areas'].values()}
        if len(area_names) == 1 and None not in area_names:
            result[area_names.pop()] = ui_map_id
    return result


# ----------------------------------------------------------------------------------------------
# original seed tables
# ----------------------------------------------------------------------------------------------

def _levels(text):
    values = [int(n) for n in re.findall(r'\d+', str(text))] if text is not None else []
    return (values[0], values[-1]) if values else None


def load_seed(seed_path, loc_path=None):
    seed = luatable.read_globals(seed_path)
    beasts = next(v for k, v in seed.items() if k.endswith('.BeastList'))
    spots = next(v for k, v in seed.items() if k.endswith('.Spots'))
    loc = {}
    if loc_path and os.path.exists(loc_path):
        table = luatable.read_globals(loc_path)
        for key, value in table.items():
            if key.endswith('.LocData'):
                loc = value
    creatures = {}
    for beast in beasts:
        level = _levels(beast.get('l'))
        flags = 0
        if beast.get('rare'):
            flags |= FLAG_RARE
        if beast.get('elite'):
            flags |= FLAG_ELITE
        if beast.get('new'):
            flags |= FLAG_NEW_IN_FOREVER
        creatures[beast['id']] = {
            'id': beast['id'], 'name': beast['n'], 'family': beast.get('f'), 'zones': list(beast.get('z') or []),
            'level': level, 'model': beast.get('m'), 'flags': flags,
        }
    points = collections.defaultdict(list)   # (zone, creature id) -> [(x, y), ...]
    for name, zones in spots.items():
        creature = next((c for c in creatures.values() if c['name'] == name), None)
        if creature is None:
            continue
        for zone, coords in zones.items():
            points[(zone, creature['id'])].extend((float(p[0]), float(p[1])) for p in coords)
    return creatures, points, loc


# ----------------------------------------------------------------------------------------------
# cleaning
# ----------------------------------------------------------------------------------------------

def required_skill(level):
    """Classic skinning: the minimum skill to skin a creature of `level`."""
    if level <= 10:
        return 1
    return (level - 10) * 10 if level <= 20 else level * 5


def zone_level_bands(points, creatures, strays):
    """{zone: (q1, q3)} over the level range of every creature that legitimately lives there."""
    by_zone = collections.defaultdict(list)
    for (zone, creature_id) in points:
        if (zone, creature_id) in strays:
            continue
        level = creatures[creature_id]['level']
        if level:
            by_zone[zone].extend(level)
    bands = {}
    for zone, levels in by_zone.items():
        if len(levels) >= 4:
            bands[zone] = (statistics.quantiles(levels, n=4)[0], statistics.quantiles(levels, n=4)[2])
    return bands


def find_strays(points, creatures):
    """(zone, creature) pairs whose zone is not among the creature's own zones."""
    return {(zone, creature_id) for (zone, creature_id) in points if creatures[creature_id]['zones'] and zone not in creatures[creature_id]['zones']}


def split_implausible(points, creatures):
    """Separate spawn groups that contradict the source data.

    A group is implausible when its zone is not in the creature's zone list AND its level
    misses the zone's own level band by more than LEVEL_TOLERANCE. Groups that merely have
    an incomplete zone list, but a level that fits the zone, are kept.
    """
    strays = find_strays(points, creatures)
    bands = zone_level_bands(points, creatures, strays)
    dropped, kept = {}, dict(points)
    for key in strays:
        zone, creature_id = key
        level = creatures[creature_id]['level']
        band = bands.get(zone)
        if level and band and (level[1] < band[0] - LEVEL_TOLERANCE or level[0] > band[1] + LEVEL_TOLERANCE):
            dropped[key] = kept.pop(key)
    return kept, dropped, bands


# ----------------------------------------------------------------------------------------------
# clustering
# ----------------------------------------------------------------------------------------------

def cluster_zone(coords_by_creature, radius=CLUSTER_RADIUS):
    """One spot per herd area, pooling every creature's spawn points in the zone.

    Points are taken in a fixed order. Each joins the nearest existing spot within `radius`,
    or opens a new one. A spot's centre drifts toward the middle of its spawn points, but only
    while every one of them stays within `radius` of the centre, so no spot ever chains across
    the zone the way unconstrained mean-shift does.
    """
    limit = radius * radius
    points = sorted((x, y, creature_id) for creature_id, coords in coords_by_creature.items() for (x, y) in coords)
    spots = []
    for x, y, creature_id in points:
        nearest, nearest_d2 = None, limit
        for spot in spots:
            d2 = (x - spot['x']) ** 2 + (y - spot['y']) ** 2
            if d2 <= nearest_d2:
                nearest, nearest_d2 = spot, d2
        if nearest is None:
            spots.append({'x': x, 'y': y, 'members': [(x, y)], 'creatures': {creature_id: 1}})
            continue
        members = nearest['members']
        members.append((x, y))
        cx = sum(p[0] for p in members) / len(members)
        cy = sum(p[1] for p in members) / len(members)
        if max((p[0] - cx) ** 2 + (p[1] - cy) ** 2 for p in members) <= limit:
            nearest['x'], nearest['y'] = cx, cy
        nearest['creatures'][creature_id] = nearest['creatures'].get(creature_id, 0) + 1
    result = []
    for spot in spots:
        x, y = round(spot['x'], 3), round(spot['y'], 3)
        members = spot['members']
        result.append({
            'x': x, 'y': y, 'count': len(members), 'creatures': spot['creatures'],
            'spread': max(math.hypot(p[0] - x, p[1] - y) for p in members),
        })
    result.sort(key=lambda s: (s['y'], s['x']))
    return result


# ----------------------------------------------------------------------------------------------
# top level
# ----------------------------------------------------------------------------------------------

def build(seed_path, loc_path, zone_maps, radius=CLUSTER_RADIUS, clean=True, seed=None, extra=None):
    """Assemble the database. Returns a dict with everything the emitters and reports need.

    `seed` may be a tuple from load_seed() to avoid re-parsing the source tables. `extra` may be
    what `read_extra` reads from the other sources. With it, every creature gets the spawn points
    pfQuest holds for it today, the skinnable creatures the original add-on did not list are added
    with what the other sources know of them, those on Wowhead's list of what can be skinned in
    WoW Forever among them, and what a skin of each creature gives is kept: Skin to Win's, and
    where the creature's page in Wowhead's database was read, the list it made for its Skinning
    tab. The original's groups are cleaned first and as before, so nothing decided about them changes. A
    creature that neither Wowhead's list nor a skin on record says can be skinned is then left out,
    with its spawn points, and named in `report['unskinnable']`.
    """
    creatures, points, loc = seed or load_seed(seed_path, loc_path)
    joined, refreshed, listed = {}, (0, 0), {}
    dropped, bands, unskinnable = {}, {}, []
    skins, items, leather = {}, {}, {}
    skins_from_pages, skins_only_from_pages = [], 0
    from_pages, beyond_pages = 0, 0
    if extra:
        areas, parents = area_tables(extra['wago'])
        zone_names = zone_name_map(zone_maps)
        refreshed = refresh_points(points, extra['pf'], areas, parents, zone_names)
    if clean:
        points, dropped, bands = split_implausible(points, creatures)
    if extra:
        fill_levels(creatures, extra['skinnable'])
        joined = join_creatures(creatures, extra['beasts'], extra['families'], extra['models'], areas)
        creatures.update(joined)
        points.update(joiner_points(joined, extra['pf'], areas, parents, zone_names))
        listed = join_listed(creatures, extra['skinnable'], extra['families'], extra['models'], areas)
        creatures.update(listed)
        points.update(joiner_points(listed, extra['pf'], areas, parents, zone_names))
        joined.update(listed)
        joiner_dropped, bands = clean_joiners(points, creatures, set(joined))
        dropped.update(joiner_dropped)
        # Last, where Wowhead's own pages for WoW Forever place the creatures whose pages were read:
        # in the zones no other source has a point of theirs, the zones new in Forever among them,
        # and in the zones they were in, where none of their points stands.
        from_pages, beyond_pages = add_wowhead_points(points, extra.get('pages'))
        spanish = loc.setdefault('beasts', {})
        for creature_id, name in extra['pfLoc'].items():
            if creature_id in creatures and creature_id not in spanish:
                spanish[creature_id] = name
        skins, items, leather = skin_tables(creatures, extra['beasts'], extra['items'])
        # Where the page of a creature in Wowhead's database was read, the list it made for its
        # Skinning tab is what a skin gives: the counts Skin to Win's tables are built from, as they
        # stand today, and whole (Highland Tortoise's had no Heavy Leather on record there).
        for creature_id, results in sorted((extra.get('pageSkins') or {}).items()):
            if creature_id not in creatures:
                continue
            kept = [row for row in results if row[1] >= SKIN_CHANCE_MINIMUM][:SKIN_RESULTS]
            if kept:
                if creature_id not in skins:
                    skins_only_from_pages += 1
                skins[creature_id] = [(item, int(round(chance * 100))) for item, chance, _ in kept]
                for item, _, named in kept:
                    items.setdefault(item, named)
                skins_from_pages.append(creature_id)
        # What can be skinned in WoW Forever is what Wowhead's list for it names, and what its
        # players have a skin of on record. The original's lists have beasts of neither kind, spiders
        # and vultures among them: they go, with their spawn points.
        for creature_id in sorted(cid for cid in creatures if cid not in skins and cid not in extra['skinnable']):
            creature = creatures.pop(creature_id)
            gone = [key for key in points if key[1] == creature_id]
            for key in gone:
                del points[key]
            # What was decided about its groups no longer matters: the whole creature is gone.
            for key in [key for key in dropped if key[1] == creature_id]:
                del dropped[key]
            unskinnable.append((creature_id, creature['name'], creature['family'], len(gone)))
    # In a capital only what the pages of Wowhead's database place there stands; the stray points
    # of the other sources inside a city are dropped, and said so in the report.
    placed_by_pages = {(zone, creature_id) for creature_id, coords in ((extra or {}).get('pages') or {}).items()
                       for zone, _, _ in coords}
    capitals_kept, capitals_dropped = [], []
    by_zone = collections.defaultdict(lambda: collections.defaultdict(list))
    for (zone, cid), coords in points.items():
        if zone in CAPITALS and (zone, cid) not in placed_by_pages:
            capitals_dropped.append((zone, cid, len(coords)))
            continue
        if zone in CAPITALS:
            capitals_kept.append((zone, cid))
        by_zone[zone][cid].extend(coords)
    spots_by_zone = {zone: cluster_zone(groups, radius) for zone, groups in by_zone.items()}
    shown = {cid for spots in spots_by_zone.values() for spot in spots for cid in spot['creatures']}
    kept_points = {(zone, cid): coords for (zone, cid), coords in points.items()
                   if zone not in CAPITALS or (zone, cid) in placed_by_pages}
    return {
        'creatures': creatures, 'spots': spots_by_zone, 'dropped': dropped, 'bands': bands,
        'loc': loc, 'zoneMaps': zone_maps, 'shown': shown, 'points': kept_points,
        'capitalKept': capitals_kept, 'capitalDropped': capitals_dropped,
        'joined': sorted(joined), 'listed': sorted(listed), 'refreshed': refreshed,
        'fromPages': from_pages, 'beyondPages': beyond_pages,
        'unskinnable': unskinnable,
        'skins': skins, 'items': items, 'leatherItems': leather,
        'skinsFromPages': skins_from_pages, 'skinsOnlyFromPages': skins_only_from_pages,
    }


def summary(report):
    spots = [s for zone in report['spots'].values() for s in zone]
    sizes = sorted(len(s['creatures']) for s in spots)
    return {
        'zones': len(report['spots']), 'spots': len(spots),
        'points': sum(s['count'] for s in spots),
        'creatures_shown': len(report['shown']),
        'no_level_shown': sum(1 for cid in report['shown'] if not report['creatures'][cid]['level']),
        'max_spread': max(s['spread'] for s in spots),
        'mean_spread': statistics.mean(s['spread'] for s in spots),
        'median_creatures': statistics.median(sizes), 'p90_creatures': sizes[int(len(sizes) * .9)],
        'max_creatures': sizes[-1],
        'dropped_groups': len(report['dropped']), 'dropped_points': sum(len(v) for v in report['dropped'].values()),
    }


# ----------------------------------------------------------------------------------------------
# the other sources: what a skin gives, and the creatures the original add-on did not list
# ----------------------------------------------------------------------------------------------
#
# The original add-on listed tameable beasts, being a hunter's tool first: of what can be skinned it
# knew one kind of creature only, and it listed beasts that cannot be skinned in WoW Forever at all,
# spiders and vultures among them. What can be skinned there is what Wowhead's own list for WoW
# Forever names, and what its players have a skin of on record; a beast of neither kind is left out.
# Four more sources fill the rest out, each read as text by its path:
#   * Skin to Win's Data.lua (MIT): every skinnable creature of WoW Forever with what a skin of it
#     gives and how likely each result is (Wowhead's database), and the creature's home zones;
#   * Wowhead's list of the skinnable in WoW Forever (its NPC listing with the filter Skinnable,
#     saved as JSON): which creatures can be skinned there, with their levels and zones;
#   * pfQuest's db/units.lua (MIT): spawn points, as a share of the zone, by area;
#   * the classic creature table in cmangos's full dump (GPL-3.0): model, level and rank.

def read_extra(wago_dir, pf_path, pf_loc_path, skins_path, models_path, skinnable_path=None, pages=None,
               page_skins=None):
    """Everything the other sources hold, or None where a path is not given. `pages` and `page_skins`
    are what `wowhead_points` and `wowhead_skins` read from the pages of Wowhead's database for WoW
    Forever that were saved."""
    if not (pf_path and skins_path):
        return None
    tables = lua_literal.tables(skins_path, ['BEASTS', 'ITEMS', 'FAMILIES'])
    return {
        'wago': wago_dir,
        'pf': pfquest.load(pf_path),
        'pfLoc': pf_loc_path and pfquest.names(pf_loc_path, 'esES') or {},
        'beasts': tables['BEASTS'], 'items': tables['ITEMS'], 'families': tables['FAMILIES'],
        'models': models_path and cmangos.load(models_path) or {},
        'skinnable': skinnable_path and load_skinnable(skinnable_path) or {},
        'pages': pages or {},
        'pageSkins': page_skins or {},
    }


def load_skinnable(path):
    """Wowhead's list of what can be skinned in WoW Forever, by creature: {npc: {name, low, high, ...}}.

    Saved from its NPC listing with the filter Skinnable, wowhead.com/forever/npcs?filter=10;1;0.
    Each row is [npc, name, least level, greatest level, rank, creature type, area ids, popularity,
    first patch, title]. A level of 9999 is the one it gives a boss the game shows as "??".
    """
    with open(path, encoding='utf-8') as handle:
        rows = json.load(handle)['rows']
    return {row[0]: {'name': row[1], 'low': row[2], 'high': row[3], 'rank': row[4], 'areas': row[6]} for row in rows}


def area_tables(wago_dir):
    """The client's own table of areas, in English: {areaID: name} and {areaID: the area it lies in}."""
    rows = _read_csv(os.path.join(wago_dir, 'AreaTable.enUS.csv'))
    return ({int(row['ID']): row['AreaName_lang'] for row in rows},
            {int(row['ID']): int(row['ParentAreaID'] or 0) for row in rows})


def zone_of(area, areas, parents, zone_names):
    """The zone an area lies in, by the name the client gives it: the area itself where that is a
    zone's name, and else the area it is part of, up to three levels up. None where none of them is."""
    seen = 0
    while area and seen < 4:
        if areas.get(area) in zone_names:
            return areas[area]
        area = parents.get(area)
        seen += 1
    return None


def refresh_points(points, pf, areas, parents, zone_names):
    """Gives every creature the spawn points pfQuest holds for it today, in the zones it is shown in.

    The original add-on shipped pfQuest's points as they were some years ago. pfQuest's own tables
    have gained some since, all in the same places: every point of the old copy is among them. A
    group pfQuest knows nothing about, a creature new in Forever for one, is left as it is.
    Returns how many groups grew, and by how many points.
    """
    zones_of = collections.defaultdict(set)
    for zone, creature_id in points:
        zones_of[creature_id].add(zone)
    groups, added = 0, 0
    for creature_id, zones in zones_of.items():
        fresh = collections.defaultdict(list)
        for area, x, y in pf.get(creature_id, {}).get('points', []):
            zone = zone_of(area, areas, parents, zone_names)
            if zone in zones:
                fresh[zone].append((x, y))
        for zone, coords in fresh.items():
            key = (zone, creature_id)
            if len(coords) > len(points[key]):
                groups, added = groups + 1, added + len(coords) - len(points[key])
                points[key] = coords
    return groups, added


def join_creatures(creatures, beasts, families, models, areas):
    """The skinnable creatures the original add-on did not list, as records like the original's.

    Name, level and home zones are Skin to Win's; model and rank are the creature table's where it
    has the creature, and Skin to Win's own classification where it does not. The family is named by
    whichever of the two knows one.
    """
    joined = {}
    for npc, beast in sorted(beasts.items()):
        if npc in creatures:
            continue
        name, low, high, classification, family_id, zone_ids = (beast.get(index) for index in (1, 2, 3, 4, 5, 6))
        model = models.get(npc) or {}
        rank = model['rank'] if model.get('rank') is not None else classification
        family = families.get(family_id) or families.get(model.get('family') or 0)
        flags = 0
        if rank in RANK_RARE:
            flags |= FLAG_RARE
        if rank in RANK_ELITE:
            flags |= FLAG_ELITE
        # A boss's level the tables do not give is the creature table's, where it has the creature.
        level = (low, high) if low and high < NO_LEVEL else None
        if level is None and model.get('low'):
            level = (model['low'], model['high'])
        joined[npc] = {
            'id': npc, 'name': name, 'family': family or None,
            'zones': sorted({areas[area] for area in (zone_ids or {}).values() if area in areas}),
            'level': level, 'model': model.get('model') or 0, 'flags': flags,
        }
    return joined


def fill_levels(creatures, skinnable):
    """Gives the creatures whose level no source gave the one Wowhead's list has for them."""
    for creature_id, creature in creatures.items():
        listed = skinnable.get(creature_id)
        low, high = (listed['low'], listed['high']) if listed else (0, 0)
        if listed and not creature['level'] and 0 < low < NO_LEVEL and 0 < high < NO_LEVEL:
            creature['level'] = (min(low, high), max(low, high))


def join_listed(creatures, skinnable, families, models, areas):
    """The creatures on Wowhead's list of the skinnable in WoW Forever that nothing has added yet,
    as records like the original's: name, level and zones are Wowhead's; model, rank and family are
    the creature table's where it has the creature."""
    joined = {}
    for npc, listed in sorted(skinnable.items()):
        if npc in creatures:
            continue
        model = models.get(npc) or {}
        rank = model['rank'] if model.get('rank') is not None else listed['rank']
        flags = 0
        if rank in RANK_RARE:
            flags |= FLAG_RARE
        if rank in RANK_ELITE:
            flags |= FLAG_ELITE
        # A boss's level the list does not give is the creature table's, where it has the creature.
        # The list gives one creature its levels the wrong way round.
        low, high = listed['low'], listed['high']
        level = (min(low, high), max(low, high)) if 0 < low < NO_LEVEL and 0 < high < NO_LEVEL else None
        if level is None and model.get('low'):
            level = (model['low'], model['high'])
        joined[npc] = {
            'id': npc, 'name': listed['name'], 'family': families.get(model.get('family') or 0) or None,
            'zones': sorted({areas[area] for area in listed['areas'] if area in areas}),
            'level': level, 'model': model.get('model') or 0, 'flags': flags,
        }
    return joined


def joiner_points(joined, pf, areas, parents, zone_names):
    """Spawn points of the creatures being added: {(zone, creature id): [(x, y), ...]}, in the zones the client has."""
    points = collections.defaultdict(list)
    for creature_id in joined:
        for area, x, y in pf.get(creature_id, {}).get('points', []):
            zone = zone_of(area, areas, parents, zone_names)
            if zone is not None:
                points[(zone, creature_id)].append((x, y))
    return points


def clean_joiners(points, creatures, joiners):
    """Drops spawn groups of the creatures being added that contradict what is known of them, by the
    rule the original's groups go by: a zone that is not among the creature's, with a level that
    misses the zone's own level band by more than LEVEL_TOLERANCE. The groups the original add-on
    listed are not looked at again: what was decided about them stands."""
    strays = {(zone, creature_id) for zone, creature_id in points
              if creature_id in joiners and creatures[creature_id]['zones'] and zone not in creatures[creature_id]['zones']}
    bands = zone_level_bands(points, creatures, strays)
    dropped = {}
    for key in sorted(strays):
        zone, creature_id = key
        level = creatures[creature_id]['level']
        band = bands.get(zone)
        if level and band and (level[1] < band[0] - LEVEL_TOLERANCE or level[0] > band[1] + LEVEL_TOLERANCE):
            dropped[key] = points.pop(key)
    return dropped, bands


def wowhead_points(folder, zone_maps):
    """Where each creature stands by the pages of Wowhead's database for WoW Forever saved in
    `folder`, one file to a creature (npc-enUS-<npc>.json): {npc: [(zone, x, y), ...]}, each point
    as a share of its map. A page carries, for every area, the map that shows it; a map of several
    areas, or one the client tables do not name, places nothing."""
    names = {ui_map_id: {entry.get('enUS') for entry in map_entry['areas'].values()}
             for ui_map_id, map_entry in (zone_maps or {}).items()}
    out = {}
    if not folder or not os.path.isdir(folder):
        return out
    for name in sorted(os.listdir(folder)):
        match = re.match(r'npc-enUS-(\d+)\.json$', name)
        if not match:
            continue
        with open(os.path.join(folder, name), encoding='utf-8') as handle:
            page = json.load(handle)
        points = []
        for entries in (page.get('mapper') or {}).values():
            for entry in entries or []:
                called = names.get(entry.get('uiMapId')) or set()
                if len(called) != 1 or None in called:
                    continue
                zone = next(iter(called))
                for pair in entry.get('coords') or []:
                    if len(pair) >= 2:
                        points.append((zone, pair[0] / 100.0, pair[1] / 100.0))
        if points:
            out[int(match.group(1))] = points
    return out


def wowhead_teaches(folder):
    """What each trainer teaches by the pages of Wowhead's database for WoW Forever saved in
    `folder` (npc-enUS-<npc>.json): {npc: {spell}}, from the tab of the spells it teaches, where the
    page saved has it. The spells are those of the ranks and any other a trainer teaches."""
    out = {}
    if not folder or not os.path.isdir(folder):
        return out
    for name in sorted(os.listdir(folder)):
        match = re.match(r'npc-enUS-(\d+)\.json$', name)
        if not match:
            continue
        with open(os.path.join(folder, name), encoding='utf-8') as handle:
            page = json.load(handle)
        spells = {int(row['spell']) for rows in (page.get('teaches') or {}).values() for row in rows or []
                  if str(row.get('spell', '')).lstrip('-').isdigit()}
        if spells:
            out[int(match.group(1))] = spells
    return out


def wowhead_skins(folder):
    """What a skin of each creature gives by the pages of Wowhead's database for WoW Forever saved
    in `folder` (npc-enUS-<npc>.json): {npc: [(item, chance, name), ...]}, the likeliest first,
    from the list the page made for its Skinning tab, where the page saved has it. The chance is
    how many skins gave the item out of all the skins the page has on record."""
    out = {}
    if not folder or not os.path.isdir(folder):
        return out
    for name in sorted(os.listdir(folder)):
        match = re.match(r'npc-enUS-(\d+)\.json$', name)
        if not match:
            continue
        with open(os.path.join(folder, name), encoding='utf-8') as handle:
            page = json.load(handle)
        rows = ((page.get('lists') or {}).get('skinning') or {}).get('rows') or []
        results = []
        for row in rows:
            try:
                item, count, outof = int(row['id']), int(row['count']), int(row['outof'])
            except (KeyError, TypeError, ValueError):
                continue
            if outof > 0 and count > 0:
                results.append((item, count / float(outof), row.get('name') or str(item)))
        if results:
            out[int(match.group(1))] = sorted(results, key=lambda row: (-row[1], row[0]))
    return out


def wowhead_trainers(path):
    """Wowhead's list of the trainers of a profession in WoW Forever, as saved from the trainers
    tab of its page of the profession: {npc: {'name', 'title', 'side'}}. The side is "A" or "H" by
    the reaction the list names, "AH" where it names both, and None where it names none."""
    if not path or not os.path.exists(path):
        return {}
    with open(path, encoding='utf-8') as handle:
        rows = json.load(handle)['rows']
    out = {}
    for row in rows:
        cells = row.get('cells') or []
        if len(cells) < 5 or not row.get('id'):
            continue
        name, _, title = cells[1].partition(' <')
        out[int(row['id'])] = {'name': name.strip(), 'title': title.rstrip('>'),
                               'side': ''.join(cells[4].split()) or None}
    return out


def add_wowhead_points(points, pages, radius=CLUSTER_RADIUS):
    """Gives the creatures whose Wowhead pages were read their spawn points. In a zone nothing has
    placed them in yet, the page's points stand. In a zone they were already in, the points there
    are kept, and the page's points that lie beyond `radius` of every one of them are added: a
    place the other sources do not have. Returns how many groups were added, and how many points
    were added to groups there already."""
    added, extended = 0, 0
    for creature_id, coords in sorted((pages or {}).items()):
        by_zone = collections.defaultdict(list)
        for zone, x, y in coords:
            by_zone[zone].append((x, y))
        for zone, fresh in by_zone.items():
            key = (zone, creature_id)
            if key not in points:
                points[key] = fresh
                added += 1
                continue
            beyond = [(x, y) for x, y in fresh if all((x - hx) ** 2 + (y - hy) ** 2 > radius * radius for hx, hy in points[key])]
            if beyond:
                points[key] = list(points[key]) + beyond
                extended += len(beyond)
    return added, extended


def skin_tables(creatures, beasts, items):
    """What one skin of each creature gives.

    Returns {creatureID: [(itemID, percent), ...]}, the likeliest first, for the creatures Skin to Win
    has on record; {itemID: English name} for every item named there; and {tier: itemID} for the five
    leathers, by their names in that table.
    """
    skins, used = {}, set()
    for creature_id in creatures:
        results = (beasts.get(creature_id) or {}).get(8) or {}
        kept = sorted(((item, chance) for item, chance in results.items() if chance >= SKIN_CHANCE_MINIMUM),
                      key=lambda pair: (-pair[1], pair[0]))[:SKIN_RESULTS]
        if kept:
            skins[creature_id] = [(item, int(round(chance * 100))) for item, chance in kept]
            used.update(item for item, _ in kept)
    by_name = {record[1]: item for item, record in items.items()}
    leather = {tier: by_name[name] for tier, name in LEATHERS.items() if name in by_name}
    return skins, {item: items[item][1] for item in sorted(used)}, leather
