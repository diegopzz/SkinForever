"""Loads the add-on into a fake client and runs the scenarios.

The fake client is written for Lua 5.1, the version the game embeds. The add-on is loaded file by
file exactly as its .toc lists it, with the real libraries it ships. Nothing here talks to the
game: it proves the add-on's own logic, not how the client draws it.

Usage: python -I run_tests.py <addon-folder>

The folder is any add-on of this repository: its own .toc says which it is, and its scenarios
are chosen by the engine it runs on (the .toc's "X-Engine" line).

The README says how many scenarios run the add-on; once nothing else is wrong, that figure is
held to the number that ran.
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '_vendor'))
import lupa.lua51 as lua51  # noqa: E402



def read(path):
    with open(path, encoding='utf-8') as handle:
        return handle.read()


def addon_name(folder):
    return os.path.basename(os.path.normpath(folder))


def toc_entries(folder, name):
    # The .toc names its files with backslashes, as the client wants them; the system here may not.
    return [line.strip().replace('\\', '/') for line in read(os.path.join(folder, name + '.toc')).splitlines()
            if line.strip() and not line.lstrip().startswith('#')]
STRING_USE = re.compile(r'(?<![\w.])(?:ns\.)?L\.(\w+(?:\.\w+)*)')

def toc_version(addon):
    """The version the add-on's .toc names, or nothing where it names none."""
    with open(os.path.join(addon, addon_name(addon) + '.toc'), encoding='utf-8') as handle:
        found = re.search(r'^##\s*Version:\s*(\S+)', handle.read(), re.M)
    return found.group(1) if found else None


# Looks a string up in the add-on's language tables: "absent" when it is not there, and with
# `direct` set also when it is only there through the fallback to English. A language may name
# another in `borrow` whose words it takes as they are, whole: Mexican Spanish takes Spanish's.
LOOKUP = """function(path, direct, borrow)
    local node, spare = NS.L, borrow
    for key in string.gmatch(path, "[^%.]+") do
        if type(node) ~= "table" then return "absent" end
        local found, other = rawget(node, key), type(spare) == "table" and rawget(spare, key) or nil
        if found == nil then
            if direct then
                -- from here on the path is looked for in the borrowed language only
                if other == nil then return "absent" end
                node, spare = other, nil
            else
                found = node[key]
                if found == nil then return "absent" end
                node, spare = found, nil
            end
        else
            node, spare = found, other
        end
    end
    return type(node)
end"""


LOCALE_FILE = re.compile(r'[a-z]{2}[A-Z]{2}\.lua$')
# What a language may leave to English: the add-on's name, and the ranks of the profession, which
# the client names itself.
LEFT_TO_ENGLISH = ('title', 'rank', 'profession.command')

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


def shared_engine(addon):
    """The name of the engine an add-on runs on where it is not its own, as its .toc says; else None."""
    with open(os.path.join(addon, addon_name(addon) + '.toc'), encoding='utf-8') as handle:
        found = re.search(r'^##\s*X-Engine:\s*(\S+)', handle.read(), re.M)
    return found.group(1) if found else None


# The README's figure, "281 scenarios run the add-on against a stand-in for the game client".
README_SCENARIOS = re.compile(r'\b(\d+) scenarios run the add-on')


def readme_scenarios(addon):
    """How many scenarios the add-on's README says run the add-on; None where it says none."""
    with open(os.path.join(addon, 'README.md'), encoding='utf-8') as handle:
        found = README_SCENARIOS.search(handle.read())
    return int(found.group(1)) if found else None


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
    # The ranks of a gathering profession are the add-on's own words: the client gives the spell
    # of every rank the name of the profession itself.
    allowed = ('title', 'profession.command') if shared_engine(addon) == '_gather' else LEFT_TO_ENGLISH
    for locale in locales_of(addon):
        lua = session(addon, locale, False, ())
        lookup = lua.eval(LOOKUP)
        if locale == 'enUS':
            for path in sorted(p for p in uses if lookup(p, False) == 'absent'):
                problems.append('string L.%s is used by %s but does not exist' % (path, ', '.join(sorted(uses[path]))))
        else:
            # The language another takes its words from when it has none of its own.
            borrowed = lua.globals().NS.Locales.esES if locale == 'esMX' else None
            left = sorted(p for p in uses if lookup(p, True, borrowed) == 'absent' and not p.startswith(allowed))
            print('strings: %d used by the code; %s leaves %d in English: %s' % (
                len(uses), locale, len(left), ', '.join(left) or '-'))
            problems += ['%s leaves L.%s in English' % (locale, path) for path in left]
            wrong = lua.eval(PLACEHOLDERS)(lua.globals().NS.L, lua.globals().NS.Locales.enUS)
            if wrong:
                problems.append('%s: placeholders out of order: %s' % (locale, wrong))
    return problems



def session(addon, locale, classic, scenario_files, stack=True, window=True, existing_only=False, extra=None):
    """One fresh game session: the fake client, the add-on loaded by its .toc, then scenarios.

    `stack` says whether the library that stacks the map's round buttons is there, and `window`
    whether the client has the settings window that add-ons put their pages in. With
    `existing_only`, the files the .toc names that are not there yet are passed over: that is
    for a language's strings while the others are still being written. `extra` is the stand-in
    of another add-on the session is about, loaded after the add-on: it hooks what the add-on
    registered with the map library.
    """
    lua = lua51.LuaRuntime(unpack_returned_tuples=True)
    lua.globals().ADDON = addon_name(addon)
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
    # The client tells the add-on the version its .toc names.
    lua.globals().WOW_STUB.version = toc_version(addon)
    if not window:
        # For a scenario of a client whose window comes after login.
        lua.globals().WOW_STUB_ADD_WINDOW = lambda: load(os.path.join(harness, 'stub_settings.lua'), 'stub_settings.lua')

    namespace = lua.table()
    lua.globals().NS = namespace
    entries = toc_entries(addon, addon_name(addon))
    if existing_only:
        entries = [entry for entry in entries if os.path.exists(os.path.join(addon, entry))]
    for entry in entries:
        compile_chunk(read(os.path.join(addon, entry)), entry)(addon_name(addon), namespace)
    # The library that stacks the round buttons on the map, when this session has it.
    if stack:
        load(os.path.join(harness, 'stub_stack.lua'), 'stub_stack.lua')
    if extra:
        load(os.path.join(harness, extra), extra)
    for name in scenario_files:
        load(os.path.join(harness, name), name)
    return lua


# The scenarios of the add-ons on the shared gathering engine, in the same order of sessions.
# Every session begins with the helpers the scenarios share.
GATHERING = [
    # The first has OpenMap's stand-in too: with its seamless map off, it changes nothing.
    ("standard client, English", "enUS", False, (
            "gather_helpers.lua",
            "gather_core.lua",
            "gather_map.lua",
            "gather_waypoint.lua",
            "gather_openmap.lua",
            "gather_where.lua",
            "gather_route.lua",
            "gather_zoomed.lua",
            "gather_hover.lua",
            "gather_panel.lua",
            "gather_errors.lua",
            ), True, True, "stub_openmap.lua"),
    ("after a reload, with the marker of the add-on's still in the client, English", "enUS", False, (
            "gather_helpers.lua",
            "gather_reload.lua",
            ), True, True),
    ("client that calls itself Classic, Spanish, a zone renumbered and one missing", "esES", True, (
            "gather_helpers.lua",
            "gather_second.lua",
            ), True, True),
    ("no library to join the button stack with, English", "enUS", False, (
            "gather_helpers.lua",
            "gather_alone.lua",
            ), False, True),
    ("no settings window to put a page in, English", "enUS", False, (
            "gather_helpers.lua",
            "gather_nowindow.lua",
            ), True, False),
]


def main(addon):
    # A language's own words reach the console: tell it to take them, whatever its code page.
    sys.stdout.reconfigure(encoding='utf-8', errors='backslashreplace')
    total, ran = 0, 0
    # Of a session: its title, the client's language, whether the client calls itself Classic,
    # the scenario files, the library of the button stack, the settings window, and the stand-in
    # of another add-on the session is about.
    sessions = [
            # The first has OpenMap's stand-in too: with its seamless map off, it changes nothing.
            ("standard client, English", "enUS", False, (
                    "scenarios_core.lua",
                    "scenarios_map.lua",
                    "scenarios_waypoint.lua",
                    "scenarios_openmap.lua",
                    "scenarios_features.lua",
                    "scenarios_panel.lua",
                    "scenarios_zoomed.lua",
                    "scenarios_skins.lua",
                    "scenarios_usable.lua",
                    "scenarios_more.lua",
                    "scenarios_errors.lua",
                    ), True, True, "stub_openmap.lua"),
            # Its own session: a name the client gives is remembered for the whole session.
            ("the client's own names, English", "enUS", False, (
                    "scenarios_names.lua",
                    ), True, True),
            ("fresh install next to the original add-on, English", "enUS", False, (
                    "scenarios_fresh.lua",
                    ), True, True),
            ("after a reload, with the marker of the add-on's still in the client, English", "enUS", False, (
                    "scenarios_reload.lua",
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
    if shared_engine(addon) == '_gather':
        scenarios = 'gather_locales.lua'
        sessions = list(GATHERING)
    else:
        scenarios = 'scenarios_locales.lua'
    sessions.append(("guided route", "enUS", False, ("scenarios_guide.lua",), True, True))
    sessions.append(("navigation and saved data", "enUS", False, ("scenarios_navigation.lua",), True, True))
    for locale in locales_of(addon):
        if locale != 'enUS':
            # The gathering scenarios have their helpers loaded first, as every session has them.
            files = ('gather_helpers.lua', scenarios) if scenarios == 'gather_locales.lua' else (scenarios,)
            sessions.append(("client in " + locale, locale, False, files, True, True))
    for title, locale, classic, scenarios, stack, window, *stand_in in sessions:
        print('== %s ==' % title)
        try:
            lua = session(addon, locale, classic, scenarios, stack, window, False, stand_in[0] if stand_in else None)
            count = lua.globals().RUN_TESTS()
            total += count
            ran += len(lua.globals().TESTS)
        except lua51.LuaError as error:
            total += 1
            print('  ERROR while loading or running: %s' % error)
    missing = string_report(addon)
    for problem in missing:
        print('  ERROR ' + problem)
    total += len(missing)
    print('SCENARIOS: %d ran' % ran)
    # The README's figure is held to what ran once nothing else is wrong: a session that stops
    # early leaves the number short, and that is said already.
    stated = readme_scenarios(addon)
    if stated is not None and total == 0 and stated != ran:
        print('  ERROR the README says %d scenarios run the add-on; %d ran' % (stated, ran))
        total += 1
    print('TOTAL FAILURES: %d' % total)
    return 0 if total == 0 else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]))
