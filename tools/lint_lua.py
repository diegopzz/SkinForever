"""Static checks for the add-on's Lua, using the same Lua version as the game client (5.1).

  * every .lua file under the add-on folder must compile
  * no syntax the client's Lua cannot run (integer division, bitwise operators, goto, table.unpack)
  * every file the .toc lists must exist, and nothing on disk may be missing from the .toc
  * the .toc is named as the add-on folder; its title, in every language, is the add-on's name;
    its icon lies in the add-on folder; it names the saved variable the add-on reads
  * no string of the add-on's own may hold four backslashes in a row: its value is then a path
    with doubled separators, from which the client loads nothing (2.1.0 and 2.2.0 had that)

Usage: python -I lint_lua.py <addon-folder>
"""
import os
import re
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '_vendor'))
import lupa.lua51 as lua51  # noqa: E402

# Things that compile in newer Lua but are rejected (or missing) by the client. Checked against
# code with comments and string contents removed, so a path or a message cannot trigger them.
FORBIDDEN = [
    ('integer division', re.compile(r'//')),
    # "&", "|", or a "~" that is not the client's "not equal" operator "~="
    ('bitwise operator', re.compile(r'[&|]|~(?!\s*=)')),
    ('goto', re.compile(r'\bgoto\b')),
    ('table.unpack (the client only has the global unpack)', re.compile(r'\btable\.unpack\b')),
]
COMMENTED_ASSIGNMENT = re.compile(r'^\s*local\s+[\w,\s]+=\s*--')
BACKSLASH = chr(92)
# "local x, y = a and f()": Lua keeps a single value from an expression joined with and/or, so
# only x gets one. The pattern once cost this add-on three working features.
SEVERAL_NAMES = re.compile(r'^\s*(?:local\s+)?[\w.]+(?:\s*,\s*[\w.]+)+\s*=(?!=)\s*(.+)$')


def joined_single_value(code):
    """True for one expression whose top level is joined with "and" or "or".
    
    An "and" or "or" inside brackets is harmless: "(x or ""):lower()" is still a call that
    can return several values. At the top level the whole expression is a single value.
    """
    depth, part, parts = 0, [], []
    for char in code:
        if char in '([{':
            depth += 1
        elif char in ')]}':
            depth -= 1
        if char == ',' and depth == 0:
            parts.append(''.join(part))
            part = []
        else:
            part.append(char)
    parts.append(''.join(part))
    if len(parts) > 1:
        return False
    depth, word = 0, []
    for char in parts[0] + ' ':
        if char.isalnum() or char == '_':
            word.append(char)
            continue
        if ''.join(word) in ('and', 'or') and depth == 0:
            return True
        word = []
        if char in '([{':
            depth += 1
        elif char in ')]}':
            depth -= 1
    return False

def blank(text):
    return '\n' * text.count('\n')


def long_bracket(code, start):
    """The level of a long bracket `[[`, `[=[`, ... beginning at `start`, or None."""
    match = re.match(r'\[(=*)\[', code[start:])
    return match.group(1) if match else None


def skip_to(code, start, closer):
    """Index just past the next `closer` at or after `start`, or the end of the text."""
    end = code.find(closer, start)
    return len(code) if end < 0 else end + len(closer)


def strip(code, strings=None):
    """Removes comments and string contents so patterns cannot match inside them.

    Walks the text rather than using one big pattern: Lua has quoted strings with escapes,
    long strings in `[[ ]]` brackets of any level, and comments in both of those forms.

    Given a list as `strings`, it gets each quoted string's own text with its line number, in
    order: what a test wants to know about a string is read from there.
    """
    out, i, n = [], 0, len(code)
    while i < n:
        c = code[i]
        if c == '"' or c == "'":
            j = i + 1
            while j < n and code[j] != c:
                j += 2 if code[j] == BACKSLASH else 1
            out.append('""')
            if strings is not None:
                strings.append((code.count('\n', 0, i) + 1, code[i + 1:j]))
            i = j + 1
        elif code.startswith('--', i):
            level = long_bracket(code, i + 2)
            if level is not None:
                j = skip_to(code, i, ']' + level + ']')
            else:
                end = code.find('\n', i)
                j = n if end < 0 else end
            out.append(blank(code[i:j]))
            i = j
        elif c == '[' and long_bracket(code, i) is not None:
            j = skip_to(code, i, ']' + long_bracket(code, i) + ']')
            out.append('""' + blank(code[i:j]))
            i = j
        else:
            out.append(c)
            i += 1
    return ''.join(out)


def toc_files(folder):
    for name in sorted(os.listdir(folder)):
        if name.lower().endswith('.toc') and not name.lower().endswith('-dev.toc'):
            listed = []
            with open(os.path.join(folder, name), encoding='utf-8-sig') as handle:
                for line in handle:
                    line = line.split('#')[0].strip().replace(BACKSLASH, '/')
                    if line:
                        listed.append(line)
            return name, listed
    return None, []


def descriptor(folder, toc_name):
    """The "##" lines of the .toc: {field: value}, the field without "##" and the colon."""
    fields = {}
    with open(os.path.join(folder, toc_name), encoding='utf-8-sig') as handle:
        for line in handle:
            found = re.match(r'##\s*([^:]+):\s*(.*?)\s*$', line)
            if found:
                fields[found.group(1).strip()] = found.group(2)
    return fields


def descriptor_problems(folder, toc_name, own_source):
    """What is wrong with what the client shows of the add-on, or reads from it, by its .toc.

    An add-on of this repository is named for its folder, the same in every language, with its
    icon in its own folder, and it reads the saved variable the .toc names. A descriptor copied
    from another add-on once put a second "Herb Forever" in the game's list where Ore Forever
    should have stood, in every language.
    """
    problems = []
    folder_name = os.path.basename(os.path.normpath(folder))
    expected = re.sub(r'(?<=[a-z])(?=[A-Z])', ' ', folder_name)
    if toc_name[:-4].lower() != folder_name.lower():
        problems.append('%s: the client loads only the .toc named as the add-on folder: %s.toc' % (toc_name, folder_name))
    fields = descriptor(folder, toc_name)
    titles = {key: value for key, value in fields.items() if key == 'Title' or key.startswith('Title-')}
    notes = {key for key in fields if key == 'Notes' or key.startswith('Notes-')}
    for key, value in sorted(titles.items()):
        if value != expected:
            problems.append('%s: %s is "%s"; the add-on is %s, as its folder is' % (toc_name, key, value, expected))
        if 'Notes' + key[len('Title'):] not in notes:
            problems.append('%s: %s has no line of notes in that language' % (toc_name, key))
    for key in sorted(notes - {'Notes' + key[len('Title'):] for key in titles}):
        problems.append('%s: %s has no line of title in that language' % (toc_name, key))
    # The add-on's own name for itself, in its words, is the name the client lists it under.
    said = re.search(r'\btitle = "([^"]*)"', own_source.get('locales/enUS.lua', ''))
    if 'Title' in fields and said and said.group(1) != fields['Title']:
        problems.append('locales/enUS.lua: the add-on calls itself "%s"; %s lists it as "%s"' % (said.group(1), toc_name, fields['Title']))
    icon = fields.get('IconTexture', '')
    prefix = 'Interface' + BACKSLASH + 'AddOns' + BACKSLASH + folder_name + BACKSLASH
    if not icon.lower().startswith(prefix.lower()):
        problems.append('%s: IconTexture is outside the add-on folder, which begins %s: %s' % (toc_name, prefix, icon))
    elif not os.path.exists(os.path.join(folder, *icon[len(prefix):].split(BACKSLASH))):
        problems.append('%s: IconTexture names a file that is not there: %s' % (toc_name, icon))
    for saved in fields.get('SavedVariables', '').split(','):
        saved = saved.strip()
        if saved and not any(re.search(r'\b%s\b' % re.escape(saved), source) for source in own_source.values()):
            problems.append('%s: SavedVariables names %s, which nothing of the add-on reads or writes' % (toc_name, saved))
    return problems


def main(folder):
    lua = lua51.LuaRuntime(unpack_returned_tuples=True)
    compile_chunk = lua.eval('function(source, name) local chunk, err = loadstring(source, "@" .. name); return chunk ~= nil, err end')
    problems = []
    toc_name, listed = toc_files(folder)
    on_disk = []
    for root, _dirs, files in os.walk(folder):
        for name in files:
            if name.endswith('.lua'):
                on_disk.append(os.path.relpath(os.path.join(root, name), folder).replace(os.sep, '/'))
    on_disk.sort()
    own_source = {}

    for relative in on_disk:
        with open(os.path.join(folder, relative), 'rb') as handle:
            raw = handle.read()
        if raw.startswith(bytes((0xEF, 0xBB, 0xBF))):
            problems.append('%s: starts with a UTF-8 byte-order mark' % relative)
        try:
            source = raw.decode('utf-8')
        except UnicodeDecodeError as error:
            problems.append('%s: not valid UTF-8 (%s)' % (relative, error))
            continue
        if not relative.startswith('Libs/'):
            own_source[relative] = source
        ok, err = compile_chunk(source, relative)
        if not ok:
            problems.append('%s: %s' % (relative, (err or '').strip().splitlines()[0]))
            continue
        strings = []
        for number, line in enumerate(strip(source, None if relative.startswith('Libs/') else strings).split('\n'), 1):
            for label, pattern in FORBIDDEN:
                if pattern.search(line):
                    problems.append('%s:%d: %s is not available in the client: %s' % (relative, number, label, line.strip()[:80]))
            if not relative.startswith('Libs/'):
                match = SEVERAL_NAMES.match(line)
                if match and joined_single_value(match.group(1)):
                    problems.append('%s:%d: only the first value is kept from an expression joined with and/or: %s' % (relative, number, line.strip()[:80]))
        for number, text in strings:
            if BACKSLASH * 4 in text:
                problems.append('%s:%d: a string with four backslashes in a row: its value is a path with doubled separators, from which the client loads nothing (two backslashes make one): %s' % (relative, number, text[:70]))
        for number, line in enumerate(source.split('\n'), 1):
            if COMMENTED_ASSIGNMENT.match(line):
                problems.append('%s:%d: a "--" turns this declaration into a comment (should be "...")' % (relative, number))
            # The add-on's own Lua is indented with tabs only; a patch that writes spaces shows here.
            if not relative.startswith('Libs/') and line.startswith(' '):
                problems.append('%s:%d: indented with spaces; the add-on is indented with tabs: %s' % (relative, number, line.strip()[:80]))

    if not toc_name:
        problems.append('no .toc file found')
    else:
        for entry in listed:
            if not os.path.exists(os.path.join(folder, entry)):
                problems.append('%s lists a file that does not exist: %s' % (toc_name, entry))
        for relative in on_disk:
            if relative.lower() not in {entry.lower() for entry in listed}:
                problems.append('not loaded by %s: %s' % (toc_name, relative))
        problems += descriptor_problems(folder, toc_name, own_source)

    own = [p for p in on_disk if not p.startswith('Libs/')]
    print('checked %d Lua files (%d add-on, %d library) against %s' % (
        len(on_disk), len(own), len(on_disk) - len(own), toc_name or 'no .toc'))
    for problem in problems:
        print('  ' + problem)
    print('RESULT: %s' % ('PASS' if not problems else 'FAIL (%d)' % len(problems)))
    return 0 if not problems else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]))
