"""Every function of the game client that an add-on calls is one the client has, one whose
value it knows may be kept secret, and one it gives the arguments the client asks for.

The client ships the documentation of its own API (Blizzard_APIDocumentationGenerated, in the
source of its interface): every C_ table with its functions, the global functions it documents,
the functions of every kind of frame and region, and its Enum tables; and for each function,
when it hands back a value it keeps secret from add-ons, which an add-on that reads is stopped
for (2.5.1 filled its error log with that, on UnitGUID, in a dungeon); and the arguments it
takes: which it needs, which it may be left without, and of what kind each is.

It is read once, with --read, into tools/client_apis.txt next to this. Then the Lua of an
add-on's own is checked against that list:

  * every "C_Name.Function" it names, every "Enum.Table.Value" it names and every global
    function it calls has to be on the list, or on the lists below of what the client has but
    does not document: each of those was looked up in the source of the client's interface
    by hand, and the lists say what was found;
  * every function it calls that the client marks as possibly secret has to be on the list
    GUARDED below, which says where the add-on looks before it reads the value;
  * every call of a function the list gives arguments to (a C_ function, a global one, or one
    of a frame or a region, called after a colon: `frame:SetSize(width, height)`) gives as many
    arguments as the list says, at the least and at the most; and an argument written out in
    the code, a number or a text, is of the kind the list asks at that place. In the game too
    few arguments is an error, and so is a text where a number is asked: 2.10.4 tied the ends of
    its route's line with ("CENTER", frame, "CENTER"), as many arguments as the client takes,
    but the third is a number's place. The stand-in client of the scenarios is written from the
    same belief about the client as the add-on, and took any list: no scenario saw it. Where
    the client takes fewer arguments than the documentation asks, FEWER_TAKEN says so.

The libraries an add-on ships are not checked: they are others' work. The stand-in client
cannot tell a function the client lacks, nor one it keeps secret, nor a list of arguments it
refuses: this can, from what the client says of itself.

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
# Functions the client takes with fewer arguments than its documentation asks for, where what
# is given shifts what the places hold: for these only how many at the most is held. The
# documentation of SetPoint asks for five, none to be left out; the 120 add-ons installed in
# the game's folder call it with one, two, three or four in more than five thousand places: a
# point alone; a point with a region; a point and two offsets; a point with a region and two
# offsets; or a point with a region, the region's point and two offsets.
FEWER_TAKEN = {
    'SetPoint',
}
# The kinds the documentation gives an argument that are a number, beyond doubt, and a text.
# The others are left alone: an enumeration's is a text too ("CENTER"), and luaIndex may be
# either.
NUMBER = {
    'number', 'uiUnit', 'BigUInteger', 'fileID', 'time_t', 'Seconds', 'WOWMONEY',
}
TEXT = {
    'cstring', 'string',
}

PAIR = re.compile(r'(\w+)\s*=\s*"((?:[^"\\]|\\.)*)"|(\w+)\s*=\s*(-?\d+)\b')
NILABLE = re.compile(r'\bNilable\s*=\s*(true|false)')
HAS_DEFAULT = re.compile(r'\bDefault\s*=')
REPEATS = re.compile(r'\bStrideIndex\s*=')
SECRET_MARK = re.compile(r'\b(Secret\w+)\s*=\s*true\b')
# About what a function is given, not about what it hands back.
NOT_A_RETURN = {'SecretArguments', 'SecretPayloads'}
KEY_ALONE = re.compile(r'^\s*(\w+)\s*=\s*$')
KEY_TABLE = re.compile(r'^\s*(\w+)\s*=\s*\{')
C_FUNCTION = re.compile(r'(?<![\w.])(C_\w+\.\w+)')
ENUM_VALUE = re.compile(r'(?<![\w.])(Enum\.\w+\.\w+)')
CALL = re.compile(r'(?<![\w.:])([A-Za-z_]\w*)\s*\(')
METHOD = re.compile(r'(?<=:)([A-Za-z_]\w*)\s*\(')
WORD = re.compile(r'(?<![\w.:])[A-Za-z_]\w*')
NAME = re.compile(r'[A-Za-z_]\w*')
NUMBER_WRITTEN = re.compile(r'^-?(?:0[xX][0-9a-fA-F]+|(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)$')
LOCAL = re.compile(r'\bfunction\s*([\w.:]*)\s*\(([^)]*)\)|\blocal\s+([\w\s,]+?)\s*=|\bfor\s+([\w\s,]+?)\s+(?:=|in)\b')
OWN_GROUPS = ('src', 'locales')
# The words of Lua that open a block closed by "end"; "do" is one too where it is not the "do"
# of a for or a while, which opened it already, and "repeat" is closed by "until".
OPENS = {'function', 'if', 'for', 'while', 'repeat'}


def how_many(arguments):
    """(the least arguments, the most, the kind of each) the documentation gives a function in
    one entry: the least ends at the first argument that may be left out, nilable or with a
    default, as one after it cannot be given without it; the most is None where the last may
    repeat, which StrideIndex says: RegisterForClicks takes as many as you like."""
    least = 0
    while least < len(arguments) and not (arguments[least]['nilable'] or arguments[least]['default']):
        least += 1
    most = None if arguments and arguments[-1]['repeats'] else len(arguments)
    return least, most, [argument['type'] or '' for argument in arguments]


def fits(way, count):
    """Whether a call with `count` arguments is within what one entry of the documentation gives:
    at least its least, and at most its most where it has one."""
    return way[0] <= count and (way[1] is None or count <= way[1])


def documented(folder):
    """What the client's documentation lists: (names, ways).

    names is { name: (when it may be secret, ...) }, where a name is "C_Name.Function", a
    function's of a frame or a region by its name alone, "Enum.Table.Value", or a global
    function's. ways is { name: [(the least arguments, the most, the kind of each), ...] }, one
    for each entry the documentation gives the function, and only for functions it gives
    arguments to; the most is None where the last argument may repeat.

    Each file is one table of entries, each entry a table with a Name and a Type; a function is
    an entry of a Function's type under the table's Functions, and belongs to the table's
    Namespace, or is global where the table has none. An entry's keys that begin with "Secret"
    and are true say when the client keeps its value secret; its Arguments hold one entry to an
    argument, where Nilable or Default says it may be left out. Braces are counted line by line
    to know which entry, and which table, a line is in.
    """
    names, ways = {}, {}
    for file in sorted(os.listdir(folder)):
        if not file.endswith('.lua'):
            continue
        with open(os.path.join(folder, file), encoding='utf-8') as handle:
            text = handle.read()
        namespace, stack, pending_key = None, [], None
        last_name, last_depth = None, None
        mixin, enumeration, reading, argument = None, None, None, None
        override = {}

        def keep():
            if reading and reading[0]:
                name, marks, depth, kind, owner, arguments = reading
                if kind == 'Functions':
                    # An entry's own Namespace says where the function lives: "" is global.
                    where = override.pop(depth, namespace)
                    name = where + '.' + name if where else name
                else:
                    name = owner + '.' + name
                names[name] = tuple(sorted(marks))
                ways.setdefault(name, []).append(how_many(arguments))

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
                    # An argument of the function being read: an entry of its Arguments, whose
                    # brace opens either on this line or on the one before.
                    if reading and argument is None and 'Arguments' in stack and depth - reading[2] in (1, 2):
                        argument = {'type': None, 'nilable': False, 'default': False, 'repeats': False}
                elif key == 'Type' and last_depth == depth:
                    if argument is not None and argument['type'] is None:
                        argument['type'] = value
                        continue
                    owner = next((label for label in reversed(stack) if label), None)
                    if value == 'Function' and owner == 'Functions':
                        reading = [last_name, set(), depth, 'Functions', None, []]
                    elif value == 'Function' and owner == 'Methods' and mixin:
                        reading = [last_name, set(), depth, 'Methods', mixin, []]
                    elif value == 'Mixin':
                        mixin = last_name
                    elif value == 'Enumeration':
                        enumeration = last_name
                elif key == 'EnumValue' and last_depth == depth and enumeration:
                    names['Enum.' + enumeration + '.' + last_name] = ()
                elif reading and key.startswith('Secret') and key not in NOT_A_RETURN:
                    reading[1].add(key)
            if argument:
                found = NILABLE.search(line)
                if found:
                    argument['nilable'] = found.group(1) == 'true'
                if HAS_DEFAULT.search(line):
                    argument['default'] = True
                if REPEATS.search(line):
                    argument['repeats'] = True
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
                    if argument and reading and len(stack) == reading[2] + 2:
                        reading[5].append(argument)
                        argument = None
                    if reading and len(stack) == reading[2]:
                        keep()
                        reading = None
                    stack.pop()
            alone = KEY_ALONE.match(code)
            pending_key = alone.group(1) if alone else None
        keep()
    return names, ways


def read(folder, client):
    names, ways = documented(folder)
    header = [
        '# The functions the game client of WoW: Forever has, as its own API documentation lists them:',
        '# Blizzard_APIDocumentationGenerated in the source of its interface (Gethe/wow-ui-source, branch forever),',
        '# client %s. Read with: python -I tools/check_apis.py --read <that folder> --client %s' % (client, client),
        '# One a line: "C_Name.Function", a mixin\'s "Name.Function", "Enum.Table.Value", a global function\'s name,',
        '# or a function\'s of a frame or a region by its name alone (every kind of frame and region together);',
        '# after a tab, separated by commas, when the client keeps its value secret;',
        '# after another tab, for each entry the documentation gives the function, separated by semicolons,',
        '# "the least..the most" arguments ("many" where the last may repeat) and, after a colon, the kind of each,',
        '# separated by commas.',
    ]
    lines = []
    for name, marks in sorted(names.items()):
        columns = [name]
        if marks or ways.get(name):
            columns.append(','.join(marks))
        if ways.get(name):
            columns.append(';'.join('%d..%s:%s' % (least, 'many' if most is None else most, ','.join(kinds))
                                    for least, most, kinds in ways[name]))
        lines.append('\t'.join(columns))
    with open(LIST, 'w', encoding='utf-8', newline='\n') as handle:
        handle.write('\n'.join(header) + '\n' + '\n'.join(lines) + '\n')
    print('%s: written with %d names, %d of them possibly secret, %d with arguments listed, from client %s'
          % (os.path.relpath(LIST), len(names), sum(1 for marks in names.values() if marks), len(ways), client))


def own_files(folder):
    """The add-on's own Lua files, by the .toc: not the libraries it ships."""
    _, listed = toc_files(folder)
    return [path for path in listed if path.split('/')[0] in OWN_GROUPS]


def arguments(code, open_at):
    """Where each argument of a call is in the code, from the bracket that opens them: a list of
    (start, end), one to an argument; nothing between the brackets gives [].

    A comma divides arguments only between the brackets of the call and outside every block of
    the Lua within them: a function written inside the call has commas of its own, in a "for"
    from one number to another or in a "local" of two names.
    """
    spans, start, depth, blocks = [], open_at + 1, 1, []
    index = open_at + 1
    while index < len(code):
        char = code[index]
        if char in '({[':
            depth += 1
        elif char in ')}]':
            depth -= 1
            if depth == 0:
                if code[start:index].strip():
                    spans.append((start, index))
                break
        elif char in '"\'':
            index += 1
        elif char == ',' and depth == 1 and not blocks:
            if code[start:index].strip():
                spans.append((start, index))
            start = index + 1
        elif ('a' <= char <= 'z') or ('A' <= char <= 'Z') or char == '_':
            match = NAME.match(code, index)
            word = match.group(0)
            if word in OPENS:
                blocks.append(word)
            elif word == 'do':
                # The "do" of a for or a while opens nothing more: it is where its header ends.
                if blocks and blocks[-1] in ('for', 'while'):
                    blocks[-1] = 'do'
                else:
                    blocks.append('do')
            elif word in ('end', 'until') and blocks:
                blocks.pop()
            index = match.end() - 1
        index += 1
    return spans


def written(code):
    """How an argument is written in the code with its strings empty: "text", "number", or None
    for the rest (a name, a call, a table, nil)."""
    code = code.strip()
    if code.startswith('"'):
        return 'text'
    return 'number' if NUMBER_WRITTEN.match(code) else None


def calls(path):
    """What one file of the add-on's names or calls: (line, what, how its arguments are written,
    kind), the kind "call" for a global function or a C_ one and "method" for one called after a
    colon. How an argument is written is "text", "number" or None for the rest; a call with none
    is []; one with no bracket to close them, None.

    Read from the code with comments and strings emptied. A name the file itself declares (a
    local, a parameter, a loop's variable) is not a call into the client. Enum values and C_
    functions that are only named are in the list too, with None.
    """
    with open(path, encoding='utf-8') as handle:
        text = handle.read()
    code = strip(text)
    declared = set()
    for match in LOCAL.finditer(code):
        for group in match.groups():
            if group:
                declared.update(word.strip() for word in group.split(','))
    found = []
    for pattern, kind in ((C_FUNCTION, 'call'), (ENUM_VALUE, 'call'), (CALL, 'call'), (METHOD, 'method')):
        for match in pattern.finditer(code):
            name = match.group(1)
            if kind == 'call' and (name in declared or name in LUA):
                continue
            open_at = match.end() - 1 if pattern in (CALL, METHOD) else bracket_after(code, match.end())
            given = [written(code[start:end]) for start, end in arguments(code, open_at)] if open_at >= 0 else None
            found.append((match.start(), name, given, kind))
    found.sort(key=lambda found_first: found_first[0])
    return [(code.count('\n', 0, at) + 1, name, given, kind) for at, name, given, kind in found]


def bracket_after(code, at):
    """Where the bracket that opens the arguments is after a name, skipping the blanks between;
    -1 where the name is only named, not called."""
    while at < len(code) and code[at].isspace():
        at += 1
    return at if code[at:at + 1] == '(' else -1


def mentions(path):
    """Every name the file writes on its own, not after a dot, and every "C_Name.Function" it
    names: what it calls, and what it hands on, as a function given to another."""
    with open(path, encoding='utf-8') as handle:
        code = strip(handle.read())
    found = {match.group(0) for match in WORD.finditer(code)}
    found.update(match.group(1) for match in C_FUNCTION.finditer(code))
    return found


def load():
    """The list: (names, ways), as documented() gives them."""
    names, ways = {}, {}
    with open(LIST, encoding='utf-8') as handle:
        for line in handle:
            line = line.rstrip('\n')
            if not line or line.startswith('#'):
                continue
            columns = line.split('\t')
            names[columns[0]] = tuple(columns[1].split(',')) if len(columns) > 1 and columns[1] else ()
            if len(columns) > 2 and columns[2]:
                ways[columns[0]] = []
                for entry in columns[2].split(';'):
                    span, _, kinds = entry.partition(':')
                    least, most = span.split('..')
                    ways[columns[0]].append((int(least), None if most == 'many' else int(most),
                                             kinds.split(',') if kinds else []))
    return names, ways


def said(ways):
    """The arguments the documentation gives a function, in words: one range for each entry."""
    return ' or '.join('%d at least%s' % (least, '' if most is None else ' and %d at most' % most)
                       for least, most, _ in ways)


def mismatch(given, way):
    """The first argument of a call that is written out in the code and is of another kind than
    the documentation asks at that place, as (which argument, how it is written, the kind
    asked); None where all agree. An argument past the last listed has the kind of the last,
    where that one repeats."""
    for index, kind in enumerate(given):
        if index < len(way[2]):
            asked = way[2][index]
        else:
            asked = way[2][-1] if way[2] and way[1] is None else ''
        if (kind == 'text' and asked in NUMBER) or (kind == 'number' and asked in TEXT):
            return index + 1, kind, asked
    return None


def check(folder, known, ways):
    """Checks one add-on; says each use that is wrong; returns how many."""
    problems, checked, counted, unlisted = 0, 0, 0, 0
    for path in own_files(folder):
        where = os.path.relpath(os.path.join(folder, path))
        for line, name, given, kind in calls(os.path.join(folder, path)):
            if kind == 'method':
                # One of a frame's or a region's where the documentation knows its name; a name
                # it does not know is the add-on's own, or a library's, and not asked about.
                if name not in ways:
                    continue
            else:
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
            listed = ways.get(name)
            if not (listed and given is not None):
                continue
            counted += 1
            # What the client takes with fewer arguments than it asks is held at the most only.
            fitting = [way for way in listed if fits((0,) + way[1:] if name in FEWER_TAKEN else way, len(given))]
            if not fitting:
                problems += 1
                print('%s:%d: %s is given %s; the client\'s documentation gives it %s'
                      % (where, line, name, '%d argument%s' % (len(given), '' if len(given) == 1 else 's')
                         if given else 'no argument', said(listed)))
                continue
            if name in FEWER_TAKEN:
                continue
            wrong = next((hit for hit in (mismatch(given, way) for way in fitting) if hit), None)
            if wrong:
                problems += 1
                print('%s:%d: %s: its argument %d is written as a %s; the client\'s documentation asks a %s there (%s)'
                      % (where, line, name, wrong[0], wrong[1], 'number' if wrong[2] in NUMBER else 'text', wrong[2]))
    print('%s: %d uses of the client checked, %d wrong; %d calls held against the arguments the client asks; '
          '%d of them of the %d names the client does not document, which the add-on asks for first'
          % (os.path.relpath(folder), checked, problems, counted, unlisted, len(ASKED_FIRST)))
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
    known, ways = load()
    folders = [os.path.abspath(argument) for argument in argv[1:]]
    problems = sum(check(folder, known, ways) for folder in folders)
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
    for name in sorted(name for name in FEWER_TAKEN if name not in ways):
        print('on FEWER_TAKEN, and not one the documentation gives arguments: ' + name)
        problems += 1
    print('RESULT: ' + ('PASS' if problems == 0 else 'FAIL (%d)' % problems))
    return 0 if problems == 0 else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv))
