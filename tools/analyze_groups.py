"""Replicates Main.lua's grouping and filtering to measure how the addon really behaves.

Usage: python -I analyze_groups.py <path-to-addon-folder>
"""
import collections
import os
import statistics
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import luatable

CAPITALS = {"Orgrimmar", "Stormwind City", "Ironforge", "Darnassus", "Thunder Bluff", "Undercity"}


def levels_of(text):
    import re
    return [int(n) for n in re.findall(r'\d+', str(text))]


def required(level):
    if level <= 10:
        return 1
    return (level - 10) * 10 if level <= 20 else level * 5


def section(table, name):
    for key, value in table.items():
        if key.endswith('.' + name):
            return value
    raise KeyError(name)


def main(folder):
    seed = luatable.read_globals(os.path.join(folder, 'data', 'HunterSeed.lua'))
    beasts = section(seed, 'BeastList')
    spots = section(seed, 'Spots')
    by_name = {b['n']: b for b in beasts}

    # exactly what LoadSeedDatabase builds, minus the client-side map id lookup
    groups = {}
    for name, zones in spots.items():
        beast = by_name[name]
        for zone, points in zones.items():
            if zone in CAPITALS:
                continue
            for x, y in points:
                key = (zone, int(x * 16), int(y * 16))
                g = groups.setdefault(key, {'zone': zone, 'points': 0, 'ids': []})
                g['points'] += 1
                if beast['id'] not in g['ids']:
                    g['ids'].append(beast['id'])
    by_id = {b['id']: b for b in beasts}
    print('groups (icons): %d in %d zones' % (len(groups), len({g["zone"] for g in groups.values()})))

    sizes = sorted(len(g['ids']) for g in groups.values())
    print('\n== mobs per icon ==')
    print('min %d  median %d  mean %.1f  p90 %d  max %d' % (
        sizes[0], statistics.median(sizes), statistics.mean(sizes), sizes[int(len(sizes) * .9)], sizes[-1]))
    print('icons with > 10 mobs: %d   > 20: %d   > 30: %d' % (
        sum(s > 10 for s in sizes), sum(s > 20 for s in sizes), sum(s > 30 for s in sizes)))
    print('hover list height for the biggest icon: %d px (31 + 19 per row)' % (31 + 19 * sizes[-1]))
    biggest = sorted(groups.values(), key=lambda g: -len(g['ids']))[:6]
    for g in biggest:
        print('   %-22s %3d mobs, %3d spawn points' % (g['zone'], len(g['ids']), g['points']))

    def mob_level(b):
        lv = levels_of(b.get('l') or '')
        return lv[-1] if lv else None

    print('\n== default filter "disponibles": whole icon hidden because of its highest-level mob ==')
    print('   %8s %10s %16s %18s' % ('skill', 'hidden', 'wrongly hidden', '% of skinnable mobs lost'))
    for skill in (1, 75, 100, 150, 200, 250, 300):
        hidden = wrong = skinnable_total = skinnable_hidden = 0
        for g in groups.values():
            reqs = [required(l) for l in (mob_level(by_id[i]) for i in g['ids']) if l is not None]
            if not reqs:
                continue
            skin = [r for r in reqs if r <= skill]
            skinnable_total += len(skin)
            if max(reqs) > skill:
                hidden += 1
                skinnable_hidden += len(skin)
                if skin:
                    wrong += 1
        print('   %8d %10d %16d %17.1f%%' % (
            skill, hidden, wrong, 100.0 * skinnable_hidden / max(1, skinnable_total)))

    print('\n== icons by grid size (cells per zone side) ==')
    for cell in (8, 10, 12, 16, 20):
        n = len({(name_z[0], int(p[0] * cell), int(p[1] * cell))
                 for name, zones in spots.items() for name_z in [(z,) for z in zones if z not in CAPITALS]
                 for p in spots[name][name_z[0]]})
        print('   %2dx%-2d -> %d icons' % (cell, cell, n))

    print('\n== coordinate sanity ==')
    bad = [(name, z, p) for name, zones in spots.items() for z, pts in zones.items() for p in pts
           if not (0 <= p[0] <= 1 and 0 <= p[1] <= 1)]
    dup = sum(len(pts) - len({tuple(p) for p in pts}) for zones in spots.values() for pts in zones.values())
    print('out of range: %d   duplicate points: %d' % (len(bad), dup))

    print('\n== level outliers (beast far from the median level of the zone it has points in) ==')
    zone_levels = collections.defaultdict(list)
    for g in groups.values():
        zone_levels[g['zone']].extend(l for l in (mob_level(by_id[i]) for i in g['ids']) if l is not None)
    shown = 0
    for zone in sorted(zone_levels):
        med = statistics.median(zone_levels[zone])
        for b in beasts:
            lv = mob_level(b)
            if lv is None or lv == 0 or zone not in (spots.get(b['n']) or {}):
                continue
            if abs(lv - med) >= 20 and shown < 25:
                shown += 1
                print('   %-22s median %2.0f   %s (id %s, level %s, %d pts)  beast.z=%s' % (
                    zone, med, b['n'], b['id'], b.get('l'), len(spots[b['n']][zone]), b.get('z')))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]))
