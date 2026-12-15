"""Says where an upload would go, and uploads nothing.

Asks CurseForge, with the token: whether the token works, which project the number names and what
its latest file is; and which of CurseForge's game versions the .toc's "## Interface:" names.
When the number is not known, it asks the search what it calls the project. Nothing is written on
CurseForge. CurseForge quotes a token back when it finds it malformed, and the log of a run is
public: whatever it answers is passed on with the token taken out.

CurseForge keeps the game versions, and takes an upload, at its address for World of Warcraft; a
project is read, and searched for, at its address for every game. Each takes the token under a
header of its own.

Environment: as upload_curseforge.py: CF_API_TOKEN (required), CF_PROJECT_ID (required),
CF_GAME_VERSION_ID (optional).

Usage: python -I check_curseforge.py <addon-folder>
"""
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from upload_curseforge import game_version_name, read_toc  # noqa: E402

WOW = 'https://wow.curseforge.com/api'
CURSEFORGE = 'https://api.curseforge.com/v1'
# Each address takes the token under its own header.
HEADER = {WOW: 'X-Api-Token', CURSEFORGE: 'x-api-key'}
# World of Warcraft, and its add-ons: where the project of Skin Forever lives on CurseForge.
GAME, CLASS = 1, 5


def ask(base, path, token):
    """What CurseForge answers at `base` and `path`, or where it stopped, token kept out of that."""
    request = urllib.request.Request(base + path, headers={HEADER[base]: token, 'Accept': 'application/json'})
    try:
        with urllib.request.urlopen(request, timeout=120) as response:
            return json.loads(response.read().decode('utf-8') or 'null')
    except urllib.error.HTTPError as error:
        text = ('CurseForge answered %d on %s: %s' % (error.code, path, error.read().decode('utf-8', 'replace'))).replace(token, '(the token)')
        raise SystemExit(text if len(text) <= 300 else text[:300] + '...')


def letters(text):
    """A name as letters and digits, lowercased, without its spaces and marks."""
    return ''.join(char for char in (text or '').lower() if char.isalnum())


def game_version(name, token):
    """The id of the one game version CurseForge calls by `name`, or where that stops.

    Asked first: any token that works is let to see the game versions, so a refusal here is the
    token's and nothing else's.
    """
    chosen = os.environ.get('CF_GAME_VERSION_ID', '').strip()
    if chosen:
        return int(chosen)
    matches = [entry for entry in ask(WOW, '/game/versions', token) if entry.get('name') == name]
    if not matches:
        raise SystemExit('The token works. CurseForge has no game version named %s: give the id of the right one to CF_GAME_VERSION_ID' % name)
    if len(matches) > 1:
        listed = '; '.join('id %s, type %s' % (entry.get('id'), entry.get('gameVersionTypeID')) for entry in matches)
        raise SystemExit('The token works. Several game versions on CurseForge are named %s (%s): give the id of one to CF_GAME_VERSION_ID' % (name, listed))
    return matches[0]['id']


def called_as(title, token):
    """The projects CurseForge's search calls as the add-on is, give or take its spaces."""
    found = ask(CURSEFORGE, '/mods/search?gameId=%d&classId=%d&filterText=%s&pageSize=50&index=0' % (
        GAME, CLASS, urllib.parse.quote(title)), token)
    if isinstance(found, dict):
        found = found.get('data') or []
    return [entry for entry in found if letters(entry.get('name')) == letters(title) or letters(entry.get('slug')) == letters(title)]


def project(number, title, token):
    """The project CurseForge knows by `number`, or where that stops.

    A project can be on CurseForge's site before the answer of its API carries it.
    """
    try:
        return ask(CURSEFORGE, '/mods/%s' % number, token)
    except SystemExit as error:
        same = called_as(title, token)
        if same:
            raise SystemExit('The token works. CurseForge does not give project number %s to it yet, though its search knows %s '
                             'under the number %s. CurseForge answered: %s' % (
                                 number, title, ', '.join('%s' % entry.get('id') for entry in same), error))
        raise SystemExit('The token works. CurseForge gives no project number %s to it, and its search has nothing called %s: '
                         'the project may be too new for it. Run this again in a while. CurseForge answered: %s' % (number, title, error))


def main(folder):
    token = os.environ.get('CF_API_TOKEN', '').strip()
    number = os.environ.get('CF_PROJECT_ID', '').strip()
    if not token or not number:
        raise SystemExit('CF_API_TOKEN and CF_PROJECT_ID must be set')
    fields = read_toc(folder)
    name = game_version_name(fields['Interface'])
    version = game_version(name, token)
    found = project(number, fields.get('Title') or 'Skin Forever', token)
    authors = ', '.join(author.get('name') or '?' for author in found.get('authors') or [])
    print('The token works.')
    print('Project %s on CurseForge: %s (%s), by %s' % (number, found.get('name'), found.get('slug'), authors))
    link = (found.get('links') or {}).get('websiteUrl')
    if link:
        print('  its page: ' + link)
    files = found.get('latestFiles') or []
    for entry in files[:5]:
        print('  a latest file: %s, for %s' % (entry.get('displayName'), ', '.join(entry.get('gameVersions') or [])))
    if not files:
        print('  it has no file yet')
    print('The .toc names interface %s: game version %s on CurseForge, id %s.' % (fields['Interface'], name, version))
    print('An upload of %s would go there, as that game version.' % fields['Version'])
    return 0


if __name__ == '__main__':
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    sys.exit(main(sys.argv[1]))
