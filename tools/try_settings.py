"""Explores settings for the data pipeline before committing to them.

Usage: python -I try_settings.py <original-addon-folder> <wago-dir> [radius radius ...]
"""
import collections
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import skdata

LOCALES = ('enUS', 'esES', 'deDE', 'frFR', 'ptBR', 'itIT', 'ruRU', 'esMX', 'zhCN', 'zhTW', 'koKR')


def grid_zone(coords_by_creature, cells=16):
    """The original add-on's grouping, in the same shape as skdata.cluster_zone."""
    cells_map = collections.OrderedDict()
    for creature_id in sorted(coords_by_creature):
        for x, y in coords_by_creature[creature_id]:
            cells_map.setdefault((int(x * cells), int(y * cells)), []).append((creature_id, x, y))
    spots = []
    for (gx, gy), members in cells_map.items():
        x = sum(p[1] for p in members) / len(members)
        y = sum(p[2] for p in members) / len(members)
        counts = collections.Counter(cid for cid, _, _ in members)
        spread = max(((px - x) ** 2 + (py - y) ** 2) ** 0.5 for _, px, py in members)
        spots.append({'x': round(x, 3), 'y': round(y, 3), 'count': len(members), 'creatures': dict(counts), 'spread': spread})
    return spots


def main(addon, wago_dir, radii):
    seed = os.path.join(addon, 'data', 'HunterSeed.lua')
    loc = os.path.join(addon, 'data', 'HunterSeed_esES.lua')
    zone_maps = skdata.load_zone_maps(wago_dir, LOCALES)
    names = skdata.zone_name_map(zone_maps)

    print('== client map table ==')
    print('uiMaps in client table: %d   single-name zones: %d' % (len(zone_maps), len(names)))
    raw_points = skdata.load_seed(seed, loc)[1]
    seed_zones = sorted({zone for zone, _ in raw_points})
    unresolved = [z for z in seed_zones if z not in names]
    print('seed zones: %d   resolved to a UIMapID by English name: %d   unresolved: %s' % (
        len(seed_zones), len(seed_zones) - len(unresolved), unresolved))
    print('   multi-area maps (cities/layered):',
          sorted('%s=%s' % (uid, sorted(next(iter(e['areas'].values())).keys()[:0] or
                                     {v['enUS'] for v in e['areas'].values()}))
                for uid, e in zone_maps.items() if len(e['areas']) > 1)[:8])
    print('   sample:', ', '.join('%s=%d' % (z, names[z]) for z in seed_zones[:10] if z in names))

    print('\n== spawn groups removed by the level-band rule ==')
    _, points, _ = skdata.load_seed(seed, loc)
    creatures = skdata.load_seed(seed, loc)[0]
    kept, dropped, bands = skdata.split_implausible(points, creatures)
    strays = skdata.find_strays(points, creatures)
    print('stray groups: %d   dropped as implausible: %d   kept (level fits the zone): %d' % (
        len(strays), len(dropped), len(strays) - len(dropped)))
    for (zone, cid), coords in sorted(dropped.items(), key=lambda kv: -len(kv[1]))[:18]:
        band = bands.get(zone)
        print('   DROP %-22s band %s   %-28s level %s  %3d pts' % (
            zone, ('%.0f-%.0f' % band) if band else '?', creatures[cid]['name'], creatures[cid]['level'], len(coords)))
    print('   -- kept strays (level fits) --')
    for key in sorted(strays - set(dropped), key=lambda k: -len(points[k]))[:10]:
        zone, cid = key
        band = bands.get(zone)
        print('   KEEP %-22s band %s   %-28s level %s  %3d pts' % (
            zone, ('%.0f-%.0f' % band) if band else '?', creatures[cid]['name'], creatures[cid]['level'], len(points[key])))
    print('   strays with no band to test (zone too small):',
          sorted({z for (z, _) in strays if z not in bands}))

    print('\n== clustering vs the original 16x16 grid ==')
    print('   %-22s %6s %7s %9s %9s %7s %5s %5s %9s %9s' % (
        'variant', 'icons', 'points', 'max dist', 'mean dist', 'median', 'p90', 'max', 'creatures', 'no-lvl'))
    parsed = skdata.load_seed(seed, loc)
    for label, clean in (('original grid, raw', False), ('original grid, cleaned', True)):
        rep = skdata.build(seed, loc, zone_maps, clean=clean, seed=parsed)
        rep['spots'] = {z: grid_zone({cid: coords for (zone, cid), coords in rep['points'].items() if zone == z})
                        for z in rep['spots']}
        show(label, skdata.summary(rep), rep)
    biggest = None

    for radius in radii:
        rep = skdata.build(seed, loc, zone_maps, radius=radius, seed=parsed)
        show('cluster r=%.3f' % radius, skdata.summary(rep), rep)
        biggest = rep
    if biggest:
        print('\n   icons per zone (largest six, r=%.3f): ' % radii[-1] + ', '.join(
            '%s=%d' % (z, len(spots)) for z, spots in sorted(biggest['spots'].items(), key=lambda kv: -len(kv[1]))[:6]))
    return 0


def show(label, s, rep):
    print('   %-22s %6d %7d %9.3f %9.3f %7.1f %5d %5d %9d %9d   (dropped %d groups / %d pts)' % (
        label, s['spots'], s['points'], s['max_spread'], s['mean_spread'], s['median_creatures'],
        s['p90_creatures'], s['max_creatures'], s['creatures_shown'], s['no_level_shown'],
        s['dropped_groups'], s['dropped_points']))


if __name__ == '__main__':
    args = sys.argv[1:]
    sys.exit(main(args[0], args[1], [float(a) for a in args[2:]] or [0.035, 0.045, 0.055]))
