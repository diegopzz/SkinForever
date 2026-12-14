"""Audit of Skinning Forever's shipped data: what it covers and where it loses things.

Usage: python -I analyze_data.py <path-to-addon-folder>
"""
import collections
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import luatable


def levels_of(text):
    return [int(n) for n in re.findall(r'\d+', str(text))]


def section(table, name):
    """Find a `X.Name` entry regardless of the local alias (PD, full name...) the file uses."""
    for key, value in table.items():
        if key.endswith('.' + name):
            return value
    raise KeyError(name)


def main(folder):
    seed = luatable.read_globals(os.path.join(folder, 'data', 'HunterSeed.lua'))
    loc = luatable.read_globals(os.path.join(folder, 'data', 'HunterSeed_esES.lua'))
    beasts = section(seed, 'BeastList')
    spots = section(seed, 'Spots')
    locdata = section(loc, 'LocData')

    # --- independent cross-check of the parser against raw text ---
    raw = open(os.path.join(folder, 'data', 'HunterSeed.lua'), encoding='utf-8').read()
    raw_ids = re.findall(r'\{ id = (\d+),', raw)
    print('== parser cross-check ==')
    print('beasts parsed: %d   "{ id =" occurrences in raw text: %d' % (len(beasts), len(raw_ids)))
    print('spots parsed: %d   spot names in raw text: %d' % (len(spots), len(re.findall(r'^  \["', raw, re.M))))
    spot_pts = sum(len(pts) for zones in spots.values() for pts in zones.values())
    raw_pts = len(re.findall(r'\{\d\.\d{3},\d\.\d{3}\}', raw))
    print('points parsed: %d   coordinate pairs in raw text: %d' % (spot_pts, raw_pts))

    # --- beasts ---
    print('\n== BeastList ==')
    by_family = collections.Counter(b.get('f') for b in beasts)
    for family, count in sorted(by_family.items(), key=lambda kv: -kv[1]):
        print('  %-16s %4d' % (family, count))
    weird = collections.Counter()
    for b in beasts:
        lvl = b.get('l')
        if lvl is None:
            weird['nil'] += 1
        elif not re.fullmatch(r'\d+(-\d+)?', str(lvl)):
            weird[str(lvl)] += 1
    print('level field forms that are not "N" or "N-M":', dict(weird) or 'none')
    no_level = [b for b in beasts if b.get('l') is None]
    no_zone = [b for b in beasts if not b.get('z')]
    print('no level: %d   no zone: %d   no model: %d' % (
        len(no_level), len(no_zone), sum(1 for b in beasts if b.get('m') is None)))
    print('marked new-in-Forever: %d   rare: %d   elite: %d' % (
        sum(1 for b in beasts if b.get('new')), sum(1 for b in beasts if b.get('rare')),
        sum(1 for b in beasts if b.get('elite'))))
    maxlvl = max(n for b in beasts for n in levels_of(b.get('l') or 0))
    print('highest level in data: %d' % maxlvl)

    names = collections.Counter(b['n'] for b in beasts)
    dup_names = {n: c for n, c in names.items() if c > 1}
    ids = collections.Counter(b['id'] for b in beasts)
    print('duplicate creature names: %d %s' % (len(dup_names), dict(list(dup_names.items())[:8])))
    print('duplicate creature ids: %d' % sum(1 for c in ids.values() if c > 1))
    for n in list(dup_names)[:5]:
        print('   e.g.', [(b['id'], b['n'], b.get('l'), b.get('z')) for b in beasts if b['n'] == n])

    # --- name joins between BeastList and Spots ---
    print('\n== BeastList <-> Spots join (the addon joins on creature NAME) ==')
    beast_names = set(names)
    spot_names = set(spots)
    only_spots = sorted(spot_names - beast_names)
    only_beasts = sorted(beast_names - spot_names)
    print('spot names with no beast record (dropped): %d %s' % (len(only_spots), only_spots[:6]))
    print('beasts with no spawn points (never shown): %d' % len(only_beasts))
    shadowed = [n for n in only_beasts if n in names and names[n] == 1]
    print('   of which unique names (truly no data): %d' % len(shadowed))

    # --- zones ---
    print('\n== Zones ==')
    zone_points = collections.Counter()
    zone_beasts = collections.defaultdict(set)
    for name, zones in spots.items():
        for zone, pts in zones.items():
            zone_points[zone] += len(pts)
            zone_beasts[zone].add(name)
    listed_zones = collections.Counter(z for b in beasts for z in (b.get('z') or []))
    print('zones in Spots: %d   zones in LocData.zones: %d' % (len(zone_points), len(locdata.get('zones', {}))))
    unlocalised = sorted(z for z in zone_points if z not in locdata.get('zones', {}))
    print('Spots zones MISSING from esES LocData.zones (whole zone lost on Spanish clients): %d' % len(unlocalised))
    print('   ', unlocalised)
    beast_only_zones = sorted(z for z in listed_zones if z not in zone_points)
    print('zones listed on beasts but with no points: %d %s' % (len(beast_only_zones), beast_only_zones[:12]))

    # replicate the addon: one icon per 16x16 grid cell per zone
    print('\n== Icons the addon would draw per zone (16x16 grid cells, as in Main.lua) ==')
    print('  %-28s %6s %7s %6s  %s' % ('zone', 'points', 'beasts', 'icons', 'level range'))
    total_icons = 0
    rows = []
    for zone in sorted(zone_points, key=lambda z: -len(zone_beasts[z])):
        cells = set()
        for name in zone_beasts[zone]:
            for x, y in spots[name][zone]:
                cells.add((int(x * 16), int(y * 16)))
        lv = [n for name in zone_beasts[zone] for b in beasts if b['n'] == name for n in levels_of(b.get('l') or 0)]
        rows.append((zone, zone_points[zone], len(zone_beasts[zone]), len(cells), '%s-%s' % (min(lv) if lv else '?', max(lv) if lv else '?')))
        total_icons += len(cells)
    for row in rows:
        print('  %-28s %6d %7d %6d  %s' % row)
    print('  total icons across all zones: %d   (zones: %d)' % (total_icons, len(rows)))

    print('\n== LocData sections ==')
    for key, value in locdata.items():
        print('  %-12s %5d entries' % (key, len(value)))
    no_model = [b for b in beasts if b.get('m') is None]
    print('\nbeasts without a 3D model id: %d %s' % (len(no_model), [(b['id'], b['n']) for b in no_model[:6]]))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]))
