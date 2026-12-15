"""Says where an upload would go, and uploads nothing.

Asks CurseForge, with the token: whether the token works, which project the number names and what
its latest file is; and which of CurseForge's game versions the .toc's "## Interface:" names.
Nothing is written on CurseForge. CurseForge quotes a token back when it finds it malformed, and
the log of a run is public: whatever it answers is passed on with the token taken out.

Environment: as upload_curseforge.py: CF_API_TOKEN (required), CF_PROJECT_ID (required),
CF_GAME_VERSION_ID (optional).

Usage: python -I check_curseforge.py <addon-folder>
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from upload_curseforge import game_version_name, read_toc, request  # noqa: E402


def ask(path, token):
    """What CurseForge answers, or where it stopped, with the token kept out of that."""
    try:
        return request(path, token)
    except SystemExit as error:
        text = str(error).replace(token, '(the token)')
        raise SystemExit(text if len(text) <= 300 else text[:300] + '...')


def game_version(name, token):
    """The id of the one game version CurseForge calls by `name`, or where that stops.

    Asked first: any token that works is let to see the game versions, so a refusal here is the
    token's and nothing else's.
    """
    chosen = os.environ.get('CF_GAME_VERSION_ID', '').strip()
    if chosen:
        return int(chosen)
    matches = [entry for entry in ask('/game/versions', token) if entry.get('name') == name]
    if not matches:
        raise SystemExit('The token works. CurseForge has no game version named %s: give the id of the right one to CF_GAME_VERSION_ID' % name)
    if len(matches) > 1:
        listed = '; '.join('id %s, type %s' % (entry.get('id'), entry.get('gameVersionTypeID')) for entry in matches)
        raise SystemExit('The token works. Several game versions on CurseForge are named %s (%s): give the id of one to CF_GAME_VERSION_ID' % (name, listed))
    return matches[0]['id']


def project(number, token):
    """The project CurseForge knows by `number`, or where that stops.

    CurseForge reads a project at /mods, and takes an upload for it at /projects.
    """
    try:
        return ask('/mods/%s' % number, token)
    except SystemExit as error:
        raise SystemExit('The token works, but CurseForge has no project number %s for the account that made it. '
                         'CF_PROJECT_ID in the workflow has to be the number of the Skin Forever project on CurseForge, '
                         'and the token has to come from the account that owns that project. CurseForge answered: %s' % (number, error))


def main(folder):
    token = os.environ.get('CF_API_TOKEN', '').strip()
    number = os.environ.get('CF_PROJECT_ID', '').strip()
    if not token or not number:
        raise SystemExit('CF_API_TOKEN and CF_PROJECT_ID must be set')
    fields = read_toc(folder)
    name = game_version_name(fields['Interface'])
    version = game_version(name, token)
    found = project(number, token)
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
