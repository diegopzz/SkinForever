"""The game's own names of Skinning, of its four ranks and of the five leathers, in every language
of the game, against the add-on's strings.

The names are read from the client's own tables for one build, exported as CSV from
<https://wago.tools>: SpellName for the spells, SkillLine for the profession as the skill list
names it, ItemSparse for the items, one export per language. They are what players see, so where
the strings differ from them the strings are wrong. The ranks are the add-on's own words, for the
client names the spell of every rank as the profession alone; of them it is checked that the client
knows each spell the add-on asks the game about. In the game the client's names come first,
but the strings stand in where it gives none, and a leather's name in the strings is what
`/skinf where` is given.

Usage: python -I check_game_names.py <addon-folder> <downloads-folder> [--fetch]

With --fetch, the exports are downloaded first: each table's rows go into a folder of that
table's own under the downloads folder, as CSV files and nothing else. Without it, they must be
in that folder already. Exit status 1 when any name differs.
"""
import csv
import glob
import io
import os
import re
import sys
import time
import urllib.request

BUILD = '1.60.1.70205'
LOCALES = ['enUS', 'deDE', 'esES', 'esMX', 'frFR', 'itIT', 'koKR', 'ptBR', 'ruRU', 'zhCN', 'zhTW']
SKINNING = 393
# The spell of the profession, and what it is called among the strings; the spells of the ranks
# are read from the add-on's own strings, to check that the client knows each.
SPELLS = [(8613, 'skill')]
ITEMS = [(2318, 'light'), (2319, 'medium'), (4234, 'heavy'), (4304, 'thick'), (8170, 'rugged')]
TABLES = {
    'SpellName': ('wago-spellname', ['861', '862', '1076'], 'Name_lang'),
    'SkillLine': ('wago-skillline', [str(SKINNING)], 'DisplayName_lang'),
    'ItemSparse': ('wago-itemsparse', [str(number) for number, _ in ITEMS], 'Display_lang'),
}


def fetch(downloads):
    """Downloads the rows wanted of each table, in each language. A short pause between two."""
    agent = {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'}
    asked = 0
    for table, (folder, needles, _) in TABLES.items():
        target = os.path.join(downloads, folder)
        os.makedirs(target, exist_ok=True)
        for locale in LOCALES:
            for needle in needles:
                name = '%s.%s.%s.csv' % (table, locale, needle)
                url = 'https://wago.tools/db2/%s/csv?build=%s&locale=%s&filter%%5BID%%5D=%s' % (
                    table, BUILD, locale, needle)
                request = urllib.request.Request(url, headers=agent)
                with urllib.request.urlopen(request, timeout=60) as answer:
                    with open(os.path.join(target, name), 'wb') as handle:
                        handle.write(answer.read())
                asked += 1
                time.sleep(1.5)
    print('fetched %d exports of build %s into %s' % (asked, BUILD, downloads))


def read(downloads, table, locale, wanted, column):
    """{id: name} for the wanted ids, from a table's exports in one language."""
    folder = TABLES[table][0]
    names = {}
    for path in sorted(glob.glob(os.path.join(downloads, folder, '%s.%s.*.csv' % (table, locale)))):
        with open(path, encoding='utf-8-sig', newline='') as handle:
            for row in csv.DictReader(io.StringIO(handle.read())):
                try:
                    number = int(row['ID'])
                except (KeyError, TypeError, ValueError):
                    continue
                if number in wanted and row.get(column):
                    names[number] = row[column]
    return names


def block(text, name):
    found = re.search(r'\n\t' + name + r' = \{\n(.*?)\n\t\},', text, re.S)
    return found.group(1) if found else ''


def strings(path):
    """What a language's strings call the profession, each rank and each leather."""
    with open(path, encoding='utf-8') as handle:
        text = handle.read()
    names = {}
    skill = re.search(r'\n\tskill = "([^"]*)"', text)
    if skill:
        names['skill'] = skill.group(1)
    for key, value in re.findall(r'\[(\d+)\] = "([^"]*)"', block(text, 'rank')):
        names[key] = value
    for key, value in re.findall(r'(\w+) = "([^"]*)"', block(text, 'leather')):
        names[key] = value
    return names


def main(addon, downloads, fetch_first):
    sys.stdout.reconfigure(encoding='utf-8', errors='backslashreplace')
    if fetch_first:
        fetch(downloads)
    differences = 0
    for locale in LOCALES:
        spells = read(downloads, 'SpellName', locale, {number for number, _ in SPELLS}, 'Name_lang')
        profession = read(downloads, 'SkillLine', locale, {SKINNING}, 'DisplayName_lang')
        items = read(downloads, 'ItemSparse', locale, {number for number, _ in ITEMS}, 'Display_lang')
        game = {'skill': profession.get(SKINNING)}
        for number, key in SPELLS[1:]:
            game[key] = spells.get(number)
        for number, key in ITEMS:
            game[key] = items.get(number)
        if not any(game.values()):
            print('%s: no exports found' % locale)
            differences += 1
            continue
        path = os.path.join(addon, 'locales', locale + '.lua')
        ours = strings(path) if os.path.exists(path) else {}
        # A rank's spell the client does not have could never be seen as learned.
        known = read(downloads, 'SpellName', locale, {int(key) for key in ours if key.isdigit()}, 'Name_lang')
        for key in ours:
            if key.isdigit() and int(key) not in known:
                differences += 1
                print('%s: the client has no spell %s among the ranks' % (locale, key))
        for key, name in game.items():
            if not name:
                print('%s: the game leaves %s nameless' % (locale, key))
            elif key in ours and ours[key] != name:
                differences += 1
                print('%s: %s: the strings say "%s", the game "%s"' % (locale, key, ours[key], name))
    print('DIFFERENCES: %d' % differences)
    return 0 if differences == 0 else 1


if __name__ == '__main__':
    arguments = [argument for argument in sys.argv[1:] if argument != '--fetch']
    if len(arguments) != 2:
        raise SystemExit(__doc__)
    main(os.path.abspath(arguments[0]), os.path.abspath(arguments[1]), '--fetch' in sys.argv)
