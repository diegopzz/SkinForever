"""Lists and counts spawn points sitting in a zone the beast's own `z` list does not name.

Usage: python -I analyze_strays.py <path-to-addon-folder> [--all]
"""
import collections
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import luatable


def section(table, name):
    for key, value in table.items():
        if key.endswith('.' + name):
            return value
    raise KeyError(name)


def main(folder, show_all=False):
    seed = luatable.read_globals(os.path.join(folder, 'data', 'HunterSeed.lua'))
    beasts = section(seed, 'BeastList')
    spots = section(seed, 'Spots')
    by_name = {b['n']: b for b in beasts}

    strays = []          # (beast, zone, points) where zone not in beast.z
    empty_z = []         # (beast, zone, points) where beast.z is empty
    total = 0
    for name, zones in spots.items():
        beast = by_name[name]
        for zone, pts in zones.items():
            total += len(pts)
            if not beast.get('z'):
                empty_z.append((beast, zone, len(pts)))
            elif zone not in beast['z']:
                strays.append((beast, zone, len(pts)))

    stray_points = sum(n for _, _, n in strays)
    print('total spawn points: %d' % total)
    print('beast/zone pairs in a zone NOT in the beast z list: %d   points: %d (%.1f%%)' % (
        len(strays), stray_points, 100.0 * stray_points / total))
    print('beasts with an empty z list but points: %d   points: %d' % (
        len(empty_z), sum(n for _, _, n in empty_z)))
    for beast, zone, n in empty_z:
        print('   empty z: %s (id %s, l=%s) in %s: %d pts' % (beast['n'], beast['id'], beast.get('l'), zone, n))

    by_zone = collections.Counter()
    by_pair_zone = collections.defaultdict(set)
    for beast, zone, n in strays:
        by_zone[zone] += n
        by_pair_zone[zone].add(beast['n'])
    print('\nstray points per zone where they land:')
    for zone, n in by_zone.most_common():
        print('   %-24s %4d pts  %3d beasts' % (zone, n, len(by_pair_zone[zone])))

    print('\n%s strays:' % ('all' if show_all else 'largest 40'))
    for beast, zone, n in sorted(strays, key=lambda t: -t[2])[: (None if show_all else 40)]:
        print('   %-22s <- %-26s (id %s, l=%s) %3d pts   z=%s' % (
            zone, beast['n'], beast['id'], beast.get('l'), n, beast.get('z')))

    # How far is each stray point from the zone's "legit" points for the same beast family tier?
    # Just report the raw coordinates for the biggest cases so they can be eyeballed on a map.
    print('\ncoordinates of the biggest stray groups:')
    for beast, zone, n in sorted(strays, key=lambda t: -t[2])[:6]:
        pts = spots[beast['n']][zone]
        print('   %s / %s: %s%s' % (zone, beast['n'], ', '.join('%.3f,%.3f' % tuple(p) for p in pts[:14]),
                                   '' if len(pts) <= 14 else ' ...'))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1], '--all' in sys.argv[2:]))
