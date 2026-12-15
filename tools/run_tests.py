"""Loads the add-on into a fake client and runs the scenarios.

The fake client is written for Lua 5.1, the version the game embeds. The add-on is loaded file by
file exactly as its .toc lists it, with the real libraries it ships. Nothing here talks to the
game: it proves the add-on's own logic, not how the client draws it.

Usage: python -I run_tests.py <addon-folder>
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '_vendor'))
import lupa.lua51 as lua51  # noqa: E402

ADDON_NAME = 'SkinForever'


def read(path):
    with open(path, encoding='utf-8') as handle:
        return handle.read()


def toc_entries(folder):
    # The .toc names its files with backslashes, as the client wants them; the system here may not.
    return [line.strip().replace('\\', '/') for line in read(os.path.join(folder, ADDON_NAME + '.toc')).splitlines()
            if line.strip() and not line.lstrip().startswith('#')]
STRING_USE = re.compile(r'(?<![\w.])(?:ns\.)?L\.(\w+(?:\.\w+)*)')

# Looks a string up in the add-on's language tables: "absent" when it is not there, and with
# `direct` set also when it is only there through the fallback to English.
LOOKUP = """function(path, direct)
    local node = NS.L
    for key in string.gmatch(path, "[^%.]+") do
        if type(node) ~= "table" then return "absent" end
        local found = rawget(node, key)
        if found == nil then
            if direct then return "absent" end
            found = node[key]
            if found == nil then return "absent" end
        end
        node = found
    end
    return type(node)
end"""


def string_report(addon):
    """Every L.x the code uses must exist in English; lists what Spanish leaves in English.

    Only a missing English string is a failure: the other languages fall back to English.
    """
    uses = {}
    folder = os.path.join(addon, 'src')
    for name in sorted(os.listdir(folder)):
        if name.endswith('.lua'):
            with open(os.path.join(folder, name), encoding='utf-8') as handle:
                code = re.sub(r'--[^\n]*', '', handle.read())
            for path in STRING_USE.findall(code):
                uses.setdefault(path, set()).add(name)
    problems = []
    for locale in ('enUS', 'esES'):
        lookup = session(addon, locale, False, ()).eval(LOOKUP)
        if locale == 'enUS':
            for path in sorted(p for p in uses if lookup(p, False) == 'absent'):
                problems.append('string L.%s is used by %s but does not exist' % (path, ', '.join(sorted(uses[path]))))
        else:
            own = sorted(p for p in uses if lookup(p, True) == 'absent')
            print('strings: %d used by the code; Spanish translates all but %d: %s' % (
                len(uses), len(own), ', '.join(own) or '-'))
    return problems



def session(addon, locale, classic, scenario_files, stack=True):
    """One fresh game session: the fake client, the add-on loaded by its .toc, then scenarios."""
    lua = lua51.LuaRuntime(unpack_returned_tuples=True)
    lua.globals().ADDON = ADDON_NAME
    lua.globals().WOW_STUB_FORCE_CLASSIC = classic
    lua.globals().PY_PRINT = lambda text: print(text)
    compile_chunk = lua.eval('function(source, name) local chunk, err = loadstring(source, "@" .. name); if not chunk then error(err, 0) end; return chunk end')

    def load(path, name):
        compile_chunk(read(path), name)()

    harness = os.path.join(HERE, 'harness')
    for name in ('stub_frames.lua', 'stub_world.lua', 'stub_map.lua', 'run.lua'):
        load(os.path.join(harness, name), name)
    lua.globals().WOW_STUB.locale = locale

    namespace = lua.table()
    lua.globals().NS = namespace
    for entry in toc_entries(addon):
        compile_chunk(read(os.path.join(addon, entry)), entry)(ADDON_NAME, namespace)
    # The library that stacks the round buttons on the map, when this session has it.
    if stack:
        load(os.path.join(harness, 'stub_stack.lua'), 'stub_stack.lua')
    for name in scenario_files:
        load(os.path.join(harness, name), name)
    return lua


def main(addon):
    total = 0
    for title, locale, classic, scenarios, stack in (
            ("standard client, English", "enUS", False, (
                    "scenarios_core.lua",
                    "scenarios_map.lua",
                    "scenarios_features.lua",
                    "scenarios_panel.lua",
                    "scenarios_zoomed.lua",
                    "scenarios_skins.lua",
                    "scenarios_usable.lua",
                    "scenarios_more.lua",
                    "scenarios_errors.lua",
                    ), True),
            ("fresh install next to the original add-on, English", "enUS", False, (
                    "scenarios_fresh.lua",
                    ), True),
            ("client that calls itself Classic, Spanish, a zone renumbered and one missing", "esES", True, (
                    "scenarios_second.lua",
                    ), True),
            ("no library to join the button stack with, English", "enUS", False, (
                    "scenarios_alone.lua",
                    ), False)):
        print('== %s ==' % title)
        try:
            lua = session(addon, locale, classic, scenarios, stack)
            total += lua.globals().RUN_TESTS()
        except lua51.LuaError as error:
            total += 1
            print('  ERROR while loading or running: %s' % error)
    missing = string_report(addon)
    for problem in missing:
        print('  ERROR ' + problem)
    total += len(missing)
    print('TOTAL FAILURES: %d' % total)
    return 0 if total == 0 else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]))
