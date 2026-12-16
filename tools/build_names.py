"""Writes the creature and trainer names of a language from pfQuest's own tables.

Usage: python -I tools/build_names.py <addon-folder> <locale>=<pfQuest units.lua> [...]

For every language named, writes locales/creatures_<locale>.lua in the add-on: the names of the
creatures and of the trainers of Skinning that the add-on's tables hold, as pfQuest has them for
that language. Those its table does not have are left out: in the game the client is asked for a
creature's name before these are looked at, and the English name stands in where all are silent.

pfQuest's files are read as text only. They are at <https://github.com/shagu/pfQuest>, one
units.lua to a folder under db/, and are not kept in this repository.
"""
import os
import re
import sys

CREATURE = re.compile(r'^\t\[(\d+)\] = \{ "((?:[^"\\]|\\.)*)",')
TRAINER = re.compile(r'^\t\[(\d+)\] = \{ "((?:[^"\\]|\\.)*)", "')
PF_NAME = re.compile(r'^\s*\[(\d+)\] = "((?:[^"\\]|\\.)*)",?\s*$')


def read(path):
    with open(path, encoding='utf-8') as handle:
        return handle.read()


def unescape(text):
    return text.replace('\\"', '"').replace('\\\\', '\\')


def escape(text):
    return text.replace('\\', '\\\\').replace('"', '\\"')


def ids(text, pattern):
    found = {}
    for line in text.split('\n'):
        match = pattern.match(line)
        if match:
            found[int(match.group(1))] = unescape(match.group(2))
    return found


def pfquest_names(path):
    names = ids(read(path), PF_NAME)
    if not names:
        raise SystemExit('%s holds no names in the form [id] = "name": is it a units.lua of pfQuest?' % path)
    return names


def emit(path, addon, locale, creatures, trainers):
    lines = [
        '-- GENERATED FILE: do not edit by hand. Produced by tools/build_names.py from pfQuest.',
        '-- Creature names, and the names of the trainers of Skinning: pfQuest (MIT License,',
        '-- Copyright (c) 2017-2021 Eric Mauser / Shagu). In the game the client is asked for a',
        "-- creature's name before these are read. See THIRD_PARTY_NOTICES.md.",
        'local ADDON, ns = ...',
        'ns.CreatureNames = ns.CreatureNames or {}',
        'ns.CreatureNames.%s = {' % locale,
    ]
    for creature_id in sorted(creatures):
        lines.append('\t[%d] = "%s",' % (creature_id, escape(creatures[creature_id])))
    lines.append('}')
    lines.append('ns.TrainerNames = ns.TrainerNames or {}')
    lines.append('ns.TrainerNames.%s = {' % locale)
    for trainer_id in sorted(trainers):
        lines.append('\t[%d] = "%s",' % (trainer_id, escape(trainers[trainer_id])))
    lines.append('}')
    with open(path, 'w', encoding='utf-8', newline='') as handle:
        handle.write('\n'.join(lines) + '\n')


def main(addon, *pairs):
    creatures = ids(read(os.path.join(addon, 'data', 'Creatures.lua')), CREATURE)
    trainers = ids(read(os.path.join(addon, 'data', 'Trainers.lua')), TRAINER)
    if not creatures or not trainers:
        raise SystemExit('the creature or the trainer table was not read: %d, %d' % (len(creatures), len(trainers)))
    for pair in pairs:
        locale, _, path = pair.partition('=')
        names = pfquest_names(path)
        mine = {creature_id: name.strip() for creature_id, name in names.items() if creature_id in creatures}
        theirs = {trainer_id: name.strip() for trainer_id, name in names.items() if trainer_id in trainers}
        target = os.path.join(addon, 'locales', 'creatures_%s.lua' % locale)
        emit(target, addon, locale, mine, theirs)
        print('%s: %d of %d creatures named, %d of %d trainers' % (locale, len(mine), len(creatures), len(theirs), len(trainers)))
    return 0


if __name__ == '__main__':
    sys.exit(main(*sys.argv[1:]) or 0)
