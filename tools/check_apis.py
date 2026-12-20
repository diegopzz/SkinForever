"""Every function of the game client that an add-on calls is one the client has, and one whose
value it knows may be kept secret.

The client ships the documentation of its own API (Blizzard_APIDocumentationGenerated, in the
source of its interface): every C_ table with its functions, the global functions it documents,
its mixins and its Enum tables; and for each function, when it hands back a value it keeps secret
from add-ons, which an add-on that reads is stopped for: 2.5.1 filled its error log with that,
on UnitGUID, in a dungeon.

It is read once, with --read, into tools/client_apis.txt next to this. Then the Lua of an
add-on's own is checked against that list:

  * every "C_Name.Function" it names, every "Enum.Table.Value" it names and every global
    function it calls has to be on the list, or on the lists below of what the client has but
    does not document: each of those was looked up in the source of the client's interface
    by hand, and the lists say what was found;
  * every function it calls that the client marks as possibly secret has to be on the list
    GUARDED below, which says where the add-on looks before it reads the value.

The libraries an add-on ships are not checked: they are others' work. The stand-in client of the
scenarios is written from the same belief about the client as the add-on is, so it cannot tell a
function the client lacks, nor one it keeps secret: this can.

Usage:
  python -I tools/check_apis.py --read <folder Blizzard_APIDocumentationGenerated> --client <version>
  python -I tools/check_apis.py authoring/<Addon> [authoring/<Addon> ...]
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LIST = os.path.join(HERE, 'client_apis.txt')
sys.path.insert(0, HERE)
from lint_lua import strip, toc_files  # noqa: E402

# What the client has and its documentation does not list.
# Of its engine. Each is used by the Lua of its own interface (SecureTypes.lua, Pools.lua,
# Blizzard_WorldMap.lua, for issecretvalue, CreateVector2D, hooksecurefunc, CreateFrame).
ENGINE = {
    'CreateFrame', 'CreateVector2D', 'hooksecurefunc', 'geterrorhandler', 'issecretvalue',
}
# Defined by the Lua of its interface, which add-ons use like the API: ChatFrame_OpenChat in
# Blizzard_DeprecatedChatInfo/Deprecated_ChatFrame.lua; the other used by its own settings.
FRAME_XML = {
    'ChatFrame_OpenChat', 'CreateSettingsListSectionHeaderInitializer',
}
# Not in its documentation. The add-ons ask whether each is there before every use, so where the
# client lacks it nothing is called; what says what they do without it.
ASKED_FIRST = {
    'C_CreatureInfo.GetCreatureInfo': 'not in this client: the name of a creature comes from the add-on\'s tables',
    'C_ChatInfo.OpenChat': 'not in this client: ChatFrame_OpenChat opens the chat box',
    'GetSpellInfo': 'C_Spell.GetSpellName is asked first',
    'GetSpellTexture': 'C_Spell.GetSpellTexture is asked first',
    'GetItemInfo': 'C_Item.GetItemNameByID is asked first',
    'GetItemIcon': 'C_Item.GetItemIconByID is asked first',
    'GetAddOnMetadata': 'C_AddOns.GetAddOnMetadata is asked first',
}
# Not the client's at all: a global of a library the add-ons ship.
LIBRARY = {'LibStub'}
# The Lua itself: its words and its standard functions, as the client has them.
LUA = {
    'and', 'break', 'do', 'else', 'elseif', 'end', 'false', 'for', 'function', 'if', 'in', 'local', 'nil', 'not',
    'or', 'repeat', 'return', 'then', 'true', 'until', 'while',
    'assert', 'collectgarbage', 'dofile', 'error', 'gcinfo', 'getmetatable', 'ipairs', 'load', 'loadfile', 'loadstring',
    'module', 'newproxy', 'next', 'pairs', 'pcall', 'print', 'rawequal', 'rawget', 'rawlen', 'rawset', 'require',
    'select', 'setfenv', 'setmetatable', 'tonumber', 'tostring', 'type', 'unpack', 'xpcall', 'coroutine', 'debug',
    'math', 'os', 'string', 'table', 'bit', 'time', 'date',
}
# Functions the client may hand back secret, and where the add-on looks before it reads one.
# "Secret" here is when the unit is neither the character's own nor in the group, on a map where
# the client restricts add-ons, a dungeon or a battleground.
GUARDED = {
    'UnitGUID': 'ns.CreatureIDFromGUID reads it through ns.Readable; ns.UnitKnown is asked first',
    'UnitName': 'ns.Readable, in Discovery.lua',
}

PAIR = re.compile(r'(\w+)\s*=\s*"((?:[^"\\]|\\.)*)"|(\w+)\s*=\s*(-?\d+)\b')
SECRET_MARK = re.compile(r'\b(Secret\w+)\s*=\s*true\b')
# About what a function is given, not about what it hands back.
NOT_A_RETURN = {'SecretArguments', 'SecretPayloads'}
KEY_ALONE = re.compile(r'^\s*(\w+)\s*=\s*$')
KEY_TABLE = re.compile(r'^\s*(\w+)\s*=\s*\{')
C_FUNCTION = re.compile(r'(?<![\w.])(C_\w+\.\w+)')
ENUM_VALUE = re.compile(r'(?<![\w.])(Enum\.\w+\.\w+)')
CALL = re.compile(r'(?<![\w.:])([A-Za-z_]\w*)\s*\(')
WORD = re.compile(r'(?<![\w.:])[A-Za-z_]\w*')
LOCAL = re.compile(r'\bfunction\s*([\w.:]*)\s*\(([^)]*)\)|\blocal\s+([\w\s,]+?)\s*=|\bfor\s+([\w\s,]+?)\s+(?:=|in)\b')
OWN_GROUPS = ('src', 'locales')


def documented(folder):
    """What the client's documentation lists: { name: (when it may be secret, ...) }, where a
    name is "C_Name.Function", "Mixin.Function", "Enum.Table.Value", or a global function's.

    Each file is one table of entries, each entry a table with a Name and a Type; a function is
    an entry of a Function's type under the table's Functions, and belongs to the table's
    Namespace, or is global where the table has none. An entry's keys that begin with "Secret"
    and are true say when the client keeps its value secret. Braces are counted line by line to
    know which entry, and which table, a line is in.
    """
    names = {}
    for file in sorted(os.listdir(folder)):
        if not file.endswith('.lua'):
            continue
        with open(os.path.join(folder, file), encoding='utf-8') as handle:
            text = handle.read()
        namespace, stack, pending_key = None, [], None
        last_name, last_depth = None, None
        mixin, enumeration, reading = None, None, None
        override = {}

        def keep():
            if reading and reading[0]:
                name, marks, depth, kind, owner = reading
                if kind == 'Functions':
                    # An entry's own Namespace says where the function lives: "" is global.
                    where = override.pop(depth, namespace)
                    name = where + '.' + name if where else name
                else:
                    name = owner + '.' + name
                names[name] = tuple(sorted(marks))

        for line, code in zip(text.split('\n'), strip(text).split('\n')):
            depth = len(stack)
            for match in PAIR.finditer(line):
                key = match.group(1) or match.group(3)
                value = match.group(2) if match.group(2) is not None else match.group(4)
                if key == 'Namespace':
                    if depth == 1:
                        namespace = value
                    else:
                        override[depth] = value
                elif key == 'Name':
                    if reading and depth == reading[2]:
                        keep()
                        reading = None
                    last_name, last_depth = value, depth
                elif key == 'Type' and last_depth == depth:
                    owner = next((label for label in reversed(stack) if label), None)
                    if value == 'Function' and owner == 'Functions':
                        reading = [last_name, set(), depth, 'Functions', None]
                    elif value == 'Function' and owner == 'Methods' and mixin:
                        reading = [last_name, set(), depth, 'Methods', mixin]
                    elif value == 'Mixin':
                        mixin = last_name
                    elif value == 'Enumeration':
                        enumeration = last_name
                elif key == 'EnumValue' and last_depth == depth and enumeration:
                    names['Enum.' + enumeration + '.' + last_name] = ()
                elif reading and key.startswith('Secret') and key not in NOT_A_RETURN:
                    reading[1].add(key)
            for match in SECRET_MARK.finditer(line):
                if reading and match.group(1) not in NOT_A_RETURN:
                    reading[1].add(match.group(1))
            label = None
            match = KEY_TABLE.match(code)
            if match:
                label = match.group(1)
            elif pending_key and code.strip().startswith('{'):
                label = pending_key
            for char in code:
                if char == '{':
                    stack.append(label or '')
                    label = None
                elif char == '}' and stack:
                    if reading and len(stack) == reading[2]:
                        keep()
                        reading = None
                    stack.pop()
            alone = KEY_ALONE.match(code)
            pending_key = alone.group(1) if alone else None
        keep()
    return names


def read(folder, client):
    names = documented(folder)
    header = [
        '# The functions the game client of WoW: Forever has, as its own API documentation lists them:',
        '# Blizzard_APIDocumentationGenerated in the source of its interface (Gethe/wow-ui-source, branch forever),',
        '# client %s. Read with: python -I tools/check_apis.py --read <that folder> --client %s' % (client, client),
        '# One a line: "C_Name.Function", a mixin\'s "Name.Function", "Enum.Table.Value", or a global function\'s name;',
        '# and after a tab, separated by commas, when the client keeps its value secret.',
    ]
    lines = [name + ('\t' + ','.join(marks) if marks else '') for name, marks in sorted(names.items())]
    with open(LIST, 'w', encoding='utf-8', newline='\n') as handle:
        handle.write('\n'.join(header) + '\n' + '\n'.join(lines) + '\n')
    print('%s: written with %d names, %d of them possibly secret, from client %s'
          % (os.path.relpath(LIST), len(names), sum(1 for marks in names.values() if marks), client))


def own_files(folder):
    """The add-on's own Lua files, by the .toc: not the libraries it ships."""
    _, listed = toc_files(folder)
    return [path for path in listed if path.split('/')[0] in OWN_GROUPS]


def calls(path):
    """What one file of the add-on's names or calls: (line, what).

    Read from the code with comments and strings emptied. A name the file itself declares (a
    local, a parameter, a loop's variable) is not a call into the client.
    """
    with open(path, encoding='utf-8') as handle:
        text = handle.read()
    stripped = strip(text)
    declared = set()
    for match in LOCAL.finditer(stripped):
        for group in match.groups():
            if group:
                declared.update(word.strip() for word in group.split(','))
    found = []
    for index, code in enumerate(stripped.split('\n'), 1):
        for pattern in (C_FUNCTION, ENUM_VALUE):
            found.extend((index, match.group(1)) for match in pattern.finditer(code))
        for match in CALL.finditer(code):
            name = match.group(1)
            if name not in declared and name not in LUA:
                found.append((index, name))
    return found


def mentions(path):
    """Every name the file writes on its own, not after a dot, and every "C_Name.Function" it
    names: what it calls, and what it hands on, as a function given to another."""
    with open(path, encoding='utf-8') as handle:
        code = strip(handle.read())
    found = {match.group(0) for match in WORD.finditer(code)}
    found.update(match.group(1) for match in C_FUNCTION.finditer(code))
    return found


def load():
    """The list: { name: (when it may be secret, ...) }."""
    names = {}
    with open(LIST, encoding='utf-8') as handle:
        for line in handle:
            line = line.rstrip('\n')
            if not line or line.startswith('#'):
                continue
            name, _, marks = line.partition('\t')
            names[name] = tuple(marks.split(',')) if marks else ()
    return names


def check(folder, known):
    """Checks one add-on; says each use that is wrong; returns how many."""
    problems, checked, unlisted = 0, 0, 0
    for path in own_files(folder):
        where = os.path.relpath(os.path.join(folder, path))
        for line, name in calls(os.path.join(folder, path)):
            checked += 1
            if name in ASKED_FIRST:
                # Said once at the end of the line for the add-on, not at every use.
                unlisted += 1
            elif name not in known and name not in ENGINE and name not in FRAME_XML and name not in LIBRARY:
                problems += 1
                print('%s:%d: %s: in neither what the client documents nor the lists in tools/check_apis.py of '
                      'what it does not document' % (where, line, name))
            marks = known.get(name) or ()
            if marks and name not in GUARDED:
                problems += 1
                print('%s:%d: %s: the client may keep its value secret (%s), and GUARDED in tools/check_apis.py '
                      'does not say how the add-on looks before reading it' % (where, line, name, ', '.join(marks)))
    print('%s: %d uses of the client checked, %d wrong; %d of them of the %d names the client does not document, '
          'which the add-on asks for first' % (os.path.relpath(folder), checked, problems, unlisted, len(ASKED_FIRST)))
    return problems


def main(argv):
    if len(argv) > 1 and argv[1] == '--read':
        if len(argv) < 3:
            raise SystemExit(__doc__)
        client = argv[argv.index('--client') + 1] if '--client' in argv else 'not said'
        read(os.path.abspath(argv[2]), client)
        return 0
    if len(argv) < 2:
        raise SystemExit(__doc__)
    known = load()
    folders = [os.path.abspath(argument) for argument in argv[1:]]
    problems = sum(check(folder, known) for folder in folders)
    # A name on a list is one an add-on uses, called or handed on. Said, not failed: the lists
    # are one for the three add-ons, and this may be run for one of them.
    used = set()
    for folder in folders:
        for path in own_files(folder):
            used.update(mentions(os.path.join(folder, path)))
    listed = ENGINE | FRAME_XML | LIBRARY | set(ASKED_FIRST) | set(GUARDED)
    for name in sorted(listed - used):
        print('note: on a list in tools/check_apis.py, and used by none of the add-ons checked: ' + name)
    for name in sorted(name for name in GUARDED if name in known and not known[name]):
        print('on GUARDED, and not one the client marks as possibly secret: ' + name)
        problems += 1
    print('RESULT: ' + ('PASS' if problems == 0 else 'FAIL (%d)' % problems))
    return 0 if problems == 0 else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv))
