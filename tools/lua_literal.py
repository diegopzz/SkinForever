"""Reads the table literals of a Lua data file as plain data, without running any Lua.

`tables(path, names)` returns, for each `name`, the value of the top-level `ns.NAME = { ... }` (or
`NAME = { ... }`) that stands alone on its line in the file. A Lua table becomes a dict: the array
part keeps its numbers (1, 2, 3...), the rest its own keys.
"""
import re

# Both are matched with a start position, never on a slice of the text: a slice copies the rest
# of the file for every value read.
NUMBER = re.compile(r"[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?")
NAMED = re.compile(r"([A-Za-z_]\w*)\s*=(?!=)")


def _skip(text, pos):
    while True:
        while pos < len(text) and text[pos].isspace():
            pos += 1
        if text.startswith("--", pos):
            end = text.find("\n", pos)
            pos = len(text) if end < 0 else end
            continue
        return pos


def _value(text, pos):
    pos = _skip(text, pos)
    char = text[pos]
    if char in "\"'":
        quote, out, pos = char, [], pos + 1
        while text[pos] != quote:
            if text[pos] == "\\":
                out.append({"n": "\n", "t": "\t", "\\": "\\"}.get(text[pos + 1], text[pos + 1]))
                pos += 2
            else:
                out.append(text[pos])
                pos += 1
        return "".join(out), pos + 1
    if char == "{":
        pos, table, index = _skip(text, pos + 1), {}, 1
        while text[_skip(text, pos)] != "}":
            pos = _skip(text, pos)
            if text[pos] == "[":  # [key] = value
                key, pos = _value(text, pos + 1)
                pos = _skip(text, pos)
                assert text[pos] == "]" and text[_skip(text, pos + 1)] == "=", "bad key at %d" % pos
                value, pos = _value(text, _skip(text, pos + 1) + 1)
            else:
                match = NAMED.match(text, pos)
                if match:  # name = value
                    key = match.group(1)
                    value, pos = _value(text, match.end())
                else:  # value alone
                    key = index
                    value, pos = _value(text, pos)
            table[key] = value
            if isinstance(key, int):
                index = max(index, key + 1)
            pos = _skip(text, pos)
            if text[pos] in ",;":
                pos += 1
        return table, _skip(text, pos) + 1  # past the brace, not past a trailing comma
    if text.startswith("true", pos):
        return True, pos + 4
    if text.startswith("false", pos):
        return False, pos + 5
    match = NUMBER.match(text, pos)
    if match:
        word = match.group(0)
        return (float(word) if any(c in word for c in ".eE") else int(word)), match.end()
    raise ValueError("cannot read a value at %d: %r" % (pos, text[pos:pos + 40]))


def tables(path, names):
    with open(path, encoding="utf-8") as handle:
        text = handle.read()
    out = {}
    for name in names:
        found = re.search(r"^(?:ns\.)?%s\s*=\s*\{" % re.escape(name), text, re.M)
        assert found, "no top-level %s in %s" % (name, path)
        out[name], _ = _value(text, found.end() - 1)
    return out
