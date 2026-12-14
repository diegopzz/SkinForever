"""Minimal reader for the Lua table-literal files shipped in an addon's data folder.

Only understands what generated WoW data files use: table constructors with
`[expr] = value`, `name = value` and positional entries, plus strings, numbers,
booleans and nil. Not a Lua interpreter; anything else raises ValueError.
"""
import re

_STRING = r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\''
_COMMENT = r'--[^\n]*'
_IDENT = r'[A-Za-z_]\w*'
_NUMBER = r'[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?'
_ESCAPES = {'n': '\n', 't': '\t', 'r': '\r', '"': '"', "'": "'", '\\': '\\'}
_WORDS = (('true', True), ('false', False), ('nil', None))


class _Scanner:
    def __init__(self, text):
        # Drop line comments while leaving string contents untouched.
        self.text = re.sub(_STRING + '|' + _COMMENT,
                           lambda m: '\n' if m.group(0).startswith('--') else m.group(0), text)
        self.pos = 0

    def skip(self):
        while self.pos < len(self.text) and self.text[self.pos].isspace():
            self.pos += 1

    def match(self, pattern):
        return re.match(pattern, self.text[self.pos:])

    def take(self, token):
        if self.text.startswith(token, self.pos):
            self.pos += len(token)
            return True
        return False


def _parse_string(s):
    quote = s.text[s.pos]
    s.pos += 1
    out = []
    while True:
        c = s.text[s.pos]
        s.pos += 1
        if c == '\\':
            nxt = s.text[s.pos]
            s.pos += 1
            out.append(_ESCAPES.get(nxt, nxt))
        elif c == quote:
            return ''.join(out)
        else:
            out.append(c)


def _parse_value(s):
    s.skip()
    if s.take('{'):
        return _parse_table(s)
    ch = s.text[s.pos]
    if ch in '"\'':
        return _parse_string(s)
    for word, value in _WORDS:
        if s.match(word + r'(?![\w])'):
            s.pos += len(word)
            return value
    m = s.match(_NUMBER)
    if m:
        text = m.group(0)
        s.pos += len(text)
        return float(text) if any(c in text for c in '.eE') else int(text)
    raise ValueError('unexpected token at %d: %r' % (s.pos, s.text[s.pos:s.pos + 40]))


def _parse_key(s):
    s.skip()
    if s.take('['):
        key = _parse_value(s)
        s.skip()
        if not s.take(']'):
            raise ValueError('expected ] at %d' % s.pos)
        return key
    m = s.match(_IDENT)
    if not m:
        raise ValueError('bad key at %d: %r' % (s.pos, s.text[s.pos:s.pos + 30]))
    s.pos += m.end()
    return m.group(0)


def _parse_table(s):
    table, index = {}, 1
    while True:
        s.skip()
        if s.take('}'):
            break
        if s.text[s.pos] == '[' or s.match(_IDENT + r'\s*=(?!=)'):
            key = _parse_key(s)
            s.skip()
            if not s.take('='):
                raise ValueError('expected = after key at %d' % s.pos)
            table[key] = _parse_value(s)
        else:
            table[index] = _parse_value(s)
            index += 1
        s.skip()
        if not (s.take(',') or s.take(';')):
            s.skip()
    if table and set(table) == set(range(1, len(table) + 1)):
        return [table[i] for i in range(1, len(table) + 1)]
    return table


def read_globals(path):
    """Return {name: value} for every top-level `Name = <expr>` / `Name.Field = <expr>`."""
    with open(path, encoding='utf-8') as handle:
        s = _Scanner(handle.read())
    result, end = {}, len(s.text)
    while True:
        s.skip()
        if s.pos >= end:
            return result
        m = s.match('(' + _IDENT + r')((?:\.' + _IDENT + r')*)\s*=(?!=)')
        if m:
            s.pos += m.end()
            s.skip()
            # Guards such as `X = X or {}` are expressions, not literals: skip them.
            if s.text[s.pos] == '{':
                result[m.group(1) + m.group(2)] = _parse_value(s)
                continue
        # Anything that is not a plain assignment is skipped, one line at a time.
        stop = s.text.find('\n', s.pos)
        s.pos = end if stop < 0 else stop + 1
