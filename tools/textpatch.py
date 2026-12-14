"""Exact-text replacements that refuse to run unless each target occurs the expected number of times.

Line endings are read and written untranslated, so a file keeps whichever it already uses.
"""


def apply(path, old, new, count=1):
    with open(path, encoding='utf-8', newline='') as handle:
        text = handle.read()
    found = text.count(old)
    if found != count:
        raise SystemExit('%s: expected %d match(es) of %r, found %d' % (path, count, old[:70], found))
    with open(path, 'w', encoding='utf-8', newline='') as handle:
        handle.write(text.replace(old, new))
    return found
