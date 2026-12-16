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


LOCALE_FILE = re.compile(r'[a-z]{2}[A-Z]{2}\.lua$')
# What a language may leave to English: the add-on's name, and the ranks of the profession, which
# the client names itself.
LEFT_TO_ENGLISH = ('title', 'rank')

# What is wrong with the placeholders of a language's strings against the English ones: the code
# passes its arguments in the English order, so each string must have the same marks in the same
# order. Nothing, when nothing is wrong.
PLACEHOLDERS = """function(translated, english)
    local function marks(text)
        local found = {}
        for mark in text:gmatch("%%[sd%%]") do found[#found + 1] = mark end
        return table.concat(found, " ")
    end
    local wrong = {}
    local function walk(mine, theirs, path)
        for key, value in pairs(theirs) do
            local own, here = rawget(mine, key), path .. "." .. key
            if type(value) == "string" and type(own) == "string" and marks(own) ~= marks(value) then
                wrong[#wrong + 1] = here .. " has " .. marks(own) .. " where English has " .. marks(value)
            elseif type(value) == "table" and type(own) == "table" then
                walk(own, value, here)
            end
        end
    end
    walk(translated, english, "")
    return table.concat(wrong, "; ")
end"""


def locales_of(addon):
    """Every language the add-on has a strings file for, by the client's name for it."""
    folder = os.path.join(addon, 'locales')
    return sorted(name[:-4] for name in os.listdir(folder) if LOCALE_FILE.fullmatch(name))


def string_report(addon):
    """Every L.x the code uses must exist in English, and then in each language's own words.

    A language falls back on English string by string (and Mexican Spanish on Spanish first), so
    a string another language leaves to English is a failure there too, save for what the client
    names itself. And every translated string must have the English string's placeholders, in the
    same order.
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
    for locale in locales_of(addon):
        lua = session(addon, locale, False, ())
        lookup = lua.eval(LOOKUP)
        if locale == 'enUS':
            for path in sorted(p for p in uses if lookup(p, False) == 'absent'):
                problems.append('string L.%s is used by %s but does not exist' % (path, ', '.join(sorted(uses[path]))))
        else:
            left = sorted(p for p in uses if lookup(p, True) == 'absent' and not p.startswith(LEFT_TO_ENGLISH))
            print('strings: %d used by the code; %s leaves %d in English: %s' % (
                len(uses), locale, len(left), ', '.join(left) or '-'))
            problems += ['%s leaves L.%s in English' % (locale, path) for path in left]
            wrong = lua.eval(PLACEHOLDERS)(lua.globals().NS.L, lua.globals().NS.Locales.enUS)
            if wrong:
                problems.append('%s: placeholders out of order: %s' % (locale, wrong))
    return problems



def session(addon, locale, classic, scenario_files, stack=True, window=True):
    """One fresh game session: the fake client, the add-on loaded by its .toc, then scenarios.

    `stack` says whether the library that stacks the map's round buttons is there, and `window`
    whether the client has the settings window that add-ons put their pages in.
    """
    lua = lua51.LuaRuntime(unpack_returned_tuples=True)
    lua.globals().ADDON = ADDON_NAME
    lua.globals().WOW_STUB_FORCE_CLASSIC = classic
    lua.globals().PY_PRINT = lambda text: print(text)
    compile_chunk = lua.eval('function(source, name) local chunk, err = loadstring(source, "@" .. name); if not chunk then error(err, 0) end; return chunk end')

    def load(path, name):
        compile_chunk(read(path), name)()

    harness = os.path.join(HERE, 'harness')
    for name in ('stub_frames.lua', 'stub_world.lua', 'stub_map.lua', 'stub_settings.lua', 'run.lua'):
        if name != 'stub_settings.lua' or window:
            load(os.path.join(harness, name), name)
    lua.globals().WOW_STUB.locale = locale
    if not window:
        # For a scenario of a client whose window comes after login.
        lua.globals().WOW_STUB_ADD_WINDOW = lambda: load(os.path.join(harness, 'stub_settings.lua'), 'stub_settings.lua')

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
    # A language's own words reach the console: tell it to take them, whatever its code page.
    sys.stdout.reconfigure(encoding='utf-8', errors='backslashreplace')
    total = 0
    # Of a session: its title, the client's language, whether the client calls itself Classic,
    # the scenario files, the library of the button stack, the settings window.
    sessions = [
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
                    ), True, True),
            # Its own session: a name the client gives is remembered for the whole session.
            ("the client's own names, English", "enUS", False, (
                    "scenarios_names.lua",
                    ), True, True),
            ("fresh install next to the original add-on, English", "enUS", False, (
                    "scenarios_fresh.lua",
                    ), True, True),
            ("client that calls itself Classic, Spanish, a zone renumbered and one missing", "esES", True, (
                    "scenarios_second.lua",
                    ), True, True),
            ("no library to join the button stack with, English", "enUS", False, (
                    "scenarios_alone.lua",
                    ), False, True),
            ("no settings window to put a page in, English", "enUS", False, (
                    "scenarios_nowindow.lua",
                    ), True, False)]
    # And one to every other language the add-on speaks, on a client in that language.
    for locale in locales_of(addon):
        if locale != 'enUS':
            sessions.append(("client in " + locale, locale, False, ("scenarios_locales.lua",), True, True))
    for title, locale, classic, scenarios, stack, window in sessions:
        print('== %s ==' % title)
        try:
            lua = session(addon, locale, classic, scenarios, stack, window)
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
