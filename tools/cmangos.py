"""Reads `creature_template` out of a cmangos full-database dump, as text: the path is an argument.

`load(path)` -> {npc: {'name', 'model', 'low', 'high', 'rank', 'family'}}. The dump is streamed and
nothing but the wanted rows is kept. The dump packs thousands of rows into one INSERT statement,
split here where a row ends and the next begins, outside quoted names.
"""
import gzip
import re

B = chr(92)  # a backslash
Q = chr(39)  # a quote
# A quoted name, or the end of one row and the start of the next.
ROW_END = re.compile(Q + "(?:[^" + Q + B + B + "]|" + B + B + ".)*" + Q + "|" + B + ")," + B + "(")
NUMBER = re.compile("NULL|-?[0-9.]+")


def _values(row):
    """The values of one row, `(1,'Name',...)`: numbers, strings, None for NULL."""
    out, pos = [], 1
    while pos < len(row):
        char = row[pos]
        if char in ", ":
            pos += 1
            continue
        if char == ")":
            break
        if char == "'":
            pos += 1
            start = pos
            while row[pos] != "'" or row[pos - 1] == B:
                pos += 1
            out.append(row[start:pos].replace(B + "'", "'"))
            pos += 1
            continue
        match = NUMBER.match(row, pos)
        if not match:
            break
        word = match.group(0)
        out.append(None if word == "NULL" else (float(word) if "." in word else int(word)))
        pos = match.end()
    return out


def _rows(line):
    body = line[line.index("VALUES") + 6:].strip().rstrip(";").strip()
    start = 0
    for found in ROW_END.finditer(body):
        if found.group(0) == "),(":
            yield body[start:found.start() + 1]
            start = found.end() - 1
    yield body[start:]


def load(path):
    columns, out, reading = [], {}, False
    with gzip.open(path, "rt", encoding="utf-8", errors="replace") as handle:
        for raw in handle:
            line = raw.strip()
            if reading:
                match = re.match("`(" + B + "w+)`", line)
                if match:
                    columns.append(match.group(1).lower())  # the dump spells them its own way
                    continue
                reading = False
            if line.startswith("CREATE TABLE `creature_template` ("):
                reading, columns = True, []
            elif columns and line.startswith("INSERT INTO `creature_template`"):
                for row in _rows(line):
                    record = dict(zip(columns, _values(row)))
                    out[record["entry"]] = {
                        "name": record.get("name"),
                        "model": record.get("modelid_a") or record.get("modelid1") or record.get("modelid"),
                        "low": record.get("minlevel"), "high": record.get("maxlevel"),
                        "rank": record.get("rank"), "family": record.get("family"),
                    }
            elif out and line.startswith("CREATE TABLE"):
                break  # the creature table is through; nothing after it is wanted
    return out
