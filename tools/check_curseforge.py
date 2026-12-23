"""Says what an upload needs from CurseForge, and uploads nothing.

Asks CurseForge, with the token: whether it works, and which of its game versions the .toc's
"## Interface:" names. The number of the project is not asked about: the token an account makes for
uploading does not open a project for reading, so that is read on the project's page on CurseForge,
under Details. Nothing is written on CurseForge. CurseForge quotes a token back when it finds it
malformed, and the log of a run is public: whatever it answers is passed on with the token taken out.

Without the project's number the token and the game version are asked about all the same: whether
the token works is then known before there is a project to upload to. The type an upload would be
made as is said too: the workflow gives the add-on's own, from tools/curseforge.json, or the one a
run started by hand chose.

Environment: as upload_curseforge.py: CF_API_TOKEN (required), CF_PROJECT_ID (optional),
CF_GAME_VERSION_ID (optional), CF_RELEASE_TYPE (optional).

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

    The versions are asked for even when CF_GAME_VERSION_ID gives the id, since any token that
    works is let to see them: a refusal here is the token's and nothing else's.
    """
    matches = [entry for entry in ask('/game/versions', token) if entry.get('name') == name]
    if not matches:
        raise SystemExit('The token works. CurseForge has no game version named %s: give the id of the right one to CF_GAME_VERSION_ID' % name)
    if len(matches) > 1:
        listed = '; '.join('id %s, type %s' % (entry.get('id'), entry.get('gameVersionTypeID')) for entry in matches)
        raise SystemExit('The token works. Several game versions on CurseForge are named %s (%s): give the id of one to CF_GAME_VERSION_ID' % (name, listed))
    return matches[0]['id']


def main(folder):
    token = os.environ.get('CF_API_TOKEN', '').strip()
    number = os.environ.get('CF_PROJECT_ID', '').strip()
    if not token:
        raise SystemExit('CF_API_TOKEN must be set')
    fields = read_toc(folder)
    name = game_version_name(fields['Interface'])
    version = game_version(name, token)
    chosen = os.environ.get('CF_GAME_VERSION_ID', '').strip()
    if chosen:
        version = int(chosen)
    print('The token works.')
    print('Game version %s, which the .toc names as interface %s, is number %s on CurseForge.' % (name, fields['Interface'], version))
    if not number:
        print('The add-on has no number of a project on CurseForge yet (tools/curseforge.json): an upload would go '
              'nowhere, and the token was asked about all the same, so that it is known to work before there is one.')
        return 0
    print('The number of the project, %s, is not asked about: the token does not open a project for reading. '
          "The project's page on CurseForge shows it, under Details." % number)
    kind = os.environ.get('CF_RELEASE_TYPE', '').strip() or 'release'
    print('An upload of %s would go to project %s, as game version %s, as %s %s.' % (
        fields['Version'], number, name, 'an' if kind[0] in 'aeiou' else 'a', kind))
    return 0


if __name__ == '__main__':
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    sys.exit(main(sys.argv[1]))
