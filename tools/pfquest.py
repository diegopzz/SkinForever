"""pfQuest's creature database, read as text. The paths are arguments.

MIT License, Copyright (c) 2017-2021 Eric Mauser / Shagu. `load(path)` reads `db/units.lua`:
    {npc: {'name', 'level': (low, high) or None, 'points': [(areaID, x, y), ...]}}
with each point as a share of its zone (0-1). `names(path, locale)` reads one of the localised
files, `db/<locale>/units.lua`: {npc: name}.
"""
import re

import lua_literal


def _table_after(text, marker):
    return lua_literal._value(text, text.index(marker) + len(marker) - 1)[0]


def load(path):
    with open(path, encoding="utf-8") as handle:
        text = handle.read()
    out = {}
    for npc, entry in _table_after(text, 'pfDB["units"]["data"] = {').items():
        digits = [int(n) for n in re.findall(r"\d+", str(entry.get("lvl") or ""))]
        out[npc] = {
            "name": entry.get("name"),
            "level": (digits[0], digits[-1]) if digits else None,
            "points": [(point[3], point[1] / 100.0, point[2] / 100.0) for point in (entry.get("coords") or {}).values()],
        }
    return out


def names(path, locale):
    with open(path, encoding="utf-8") as handle:
        text = handle.read()
    start = text.index('["%s"]' % locale)
    return lua_literal._value(text, text.index("{", start))[0]
