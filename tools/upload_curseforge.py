"""Uploads a packaged archive of the add-on to CurseForge.

The game version is worked out from the .toc's "## Interface:" line (16001 is 1.60.1) and looked up
on CurseForge, unless CF_GAME_VERSION_ID gives its id. The changelog is the section of CHANGELOG.md
for this version, or the whole file if no heading names the version.

Environment: CF_API_TOKEN (required), CF_PROJECT_ID (required), CF_GAME_VERSION_ID (optional),
CF_RELEASE_TYPE (optional: release, beta or alpha; release by default).

Usage: python -I upload_curseforge.py <addon-folder> <archive>
"""
import json
import os
import re
import sys
import urllib.error
import urllib.request
import uuid

API = 'https://wow.curseforge.com/api'


def read_toc(folder):
    names = [name for name in os.listdir(folder) if name.lower().endswith('.toc')]
    if len(names) != 1:
        raise SystemExit('expected exactly one .toc in %s, found %d' % (folder, len(names)))
    fields = {}
    with open(os.path.join(folder, names[0]), encoding='utf-8-sig') as handle:
        for line in handle:
            match = re.match(r'##\s*([^:]+):\s*(.*)', line.strip())
            if match:
                fields[match.group(1).strip()] = match.group(2).strip()
    if 'Version' not in fields or 'Interface' not in fields:
        raise SystemExit('the .toc needs both "## Version:" and "## Interface:"')
    return fields


def game_version_name(interface):
    number = int(interface.split(',')[0].strip())
    return '%d.%d.%d' % (number // 10000, (number // 100) % 100, number % 100)


def request(path, token, data=None, headers=None):
    req = urllib.request.Request(API + path, data=data, headers=dict(headers or {}, **{'X-Api-Token': token}))
    try:
        with urllib.request.urlopen(req, timeout=120) as response:
            return json.loads(response.read().decode('utf-8') or 'null')
    except urllib.error.HTTPError as error:
        raise SystemExit('CurseForge answered %d on %s: %s' % (error.code, path, error.read().decode('utf-8', 'replace')))


def game_version_id(name, token):
    matches = [v for v in request('/game/versions', token) if v.get('name') == name]
    if len(matches) == 1:
        return matches[0]['id']
    if not matches:
        raise SystemExit('CurseForge has no game version named %s; set CF_GAME_VERSION_ID' % name)
    raise SystemExit('several game versions are named %s (%s); set CF_GAME_VERSION_ID to one of them'
                     % (name, ', '.join('id %d, type %d' % (v['id'], v['gameVersionTypeID']) for v in matches)))


def changelog(folder, version):
    path = os.path.join(folder, 'CHANGELOG.md')
    if not os.path.exists(path):
        return 'Version %s' % version
    with open(path, encoding='utf-8-sig') as handle:
        text = handle.read()
    lines, section, level = text.splitlines(), [], None
    for line in lines:
        heading = re.match(r'(#+)\s', line)
        if level is None:
            if heading and re.search(r'(^|[^\d.])v?' + re.escape(version) + r'($|[^\d.])', line):
                level = len(heading.group(1))
                section.append(line)
        elif heading and len(heading.group(1)) <= level:
            break
        else:
            section.append(line)
    return ('\n'.join(section) if section else text).strip()


def main(folder, archive):
    token = os.environ.get('CF_API_TOKEN', '').strip()
    project = os.environ.get('CF_PROJECT_ID', '').strip()
    if not token or not project:
        raise SystemExit('CF_API_TOKEN and CF_PROJECT_ID must be set')
    fields = read_toc(folder)
    version = fields['Version']
    chosen = os.environ.get('CF_GAME_VERSION_ID', '').strip()
    game_version = int(chosen) if chosen else game_version_id(game_version_name(fields['Interface']), token)

    metadata = {
        'changelog': changelog(folder, version),
        'changelogType': 'markdown',
        'displayName': os.path.splitext(os.path.basename(archive))[0],
        'releaseType': os.environ.get('CF_RELEASE_TYPE', '').strip() or 'release',
        'gameVersions': [game_version],
    }
    boundary = uuid.uuid4().hex
    with open(archive, 'rb') as handle:
        content = handle.read()
    body = b''.join([
        ('--%s\r\nContent-Disposition: form-data; name="metadata"\r\n'
         'Content-Type: application/json\r\n\r\n' % boundary).encode('utf-8'),
        json.dumps(metadata).encode('utf-8'),
        ('\r\n--%s\r\nContent-Disposition: form-data; name="file"; filename="%s"\r\n'
         'Content-Type: application/zip\r\n\r\n' % (boundary, os.path.basename(archive))).encode('utf-8'),
        content,
        ('\r\n--%s--\r\n' % boundary).encode('utf-8'),
    ])
    result = request('/projects/%s/upload-file' % project, token, body,
                     {'Content-Type': 'multipart/form-data; boundary=%s' % boundary})
    print('uploaded %s for game version %s as file id %s' % (os.path.basename(archive), game_version, result.get('id')))
    return 0


if __name__ == '__main__':
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    sys.exit(main(sys.argv[1], sys.argv[2]))
