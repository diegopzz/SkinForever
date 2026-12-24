"""Packages the add-on for upload, and proves the archive against the files on disk.

The archive holds one folder, named after the add-on, with the .toc directly inside it: the layout
the add-on sites unpack into Interface/AddOns. Every file of the add-on has to be listed in the
.toc, be one of its documents, lie under its assets/, or be the licence of a library it ships.

Usage: python -I package.py <addon-folder> <output-zip>
"""
import hashlib
import os
import sys
import zipfile

DOCUMENTS = ('README.md', 'CHANGELOG.md', 'LICENSE', 'THIRD_PARTY_NOTICES.md')
# Fixed, so that the same files give byte for byte the same archive.
STAMP = (2026, 12, 12, 12, 0, 0)


def companions(paths):
    """Of the add-on's files, those that go with it without being loaded by its .toc: whatever lies
    under assets/, and the licence of every library under Libs/."""
    return [path for path in paths
            if path.startswith('assets/')
            or (path.startswith('Libs/') and os.path.basename(path).upper().startswith(('LICENSE', 'LICENCE', 'COPYING')))]


def read_toc(folder):
    """The .toc's file name, the add-on's version, and the files it loads."""
    names = [name for name in os.listdir(folder) if name.lower().endswith('.toc')]
    if len(names) != 1:
        raise SystemExit('expected exactly one .toc in %s, found %d' % (folder, len(names)))
    with open(os.path.join(folder, names[0]), encoding='utf-8-sig') as handle:
        text = handle.read()
    version, listed = None, []
    for line in text.splitlines():
        line = line.strip()
        if not line:
            continue
        if line.startswith('##'):
            if line.startswith('## Version:'):
                version = line.split(':', 1)[1].strip()
            continue
        listed.append(line.replace('\\', '/'))
    return names[0], version, listed


def main(folder, output):
    toc, version, listed = read_toc(folder)
    addon = toc[:-4]
    on_disk = []
    for base, _dirs, names in os.walk(folder):
        for name in names:
            on_disk.append(os.path.relpath(os.path.join(base, name), folder).replace(os.sep, '/'))
    on_disk.sort()

    problems = []
    allowed = set(listed) | set(DOCUMENTS) | set(companions(on_disk)) | {toc}
    for entry in listed:
        if entry not in on_disk:
            problems.append('listed in the .toc but not on disk: ' + entry)
    for path in on_disk:
        if path not in allowed:
            problems.append('on disk but neither loaded by the .toc nor a companion file: ' + path)
    for path in (toc,) + DOCUMENTS:
        if path not in on_disk:
            problems.append('missing: ' + path)
    if problems:
        for problem in problems:
            print('  ' + problem)
        print('RESULT: FAIL (%d)' % len(problems))
        return 1

    folder = os.path.abspath(folder)
    output = os.path.abspath(output)
    if os.path.dirname(output) == folder or folder.startswith(output + os.sep):
        raise SystemExit('the archive must not be written into the add-on folder')
    if not os.path.isdir(os.path.dirname(output)):
        os.makedirs(os.path.dirname(output))

    def content(path):
        with open(os.path.join(folder, path), 'rb') as handle:
            return handle.read()

    if os.path.exists(output):
        os.remove(output)
    with zipfile.ZipFile(output, 'w', zipfile.ZIP_DEFLATED) as archive:
        for path in on_disk:
            info = zipfile.ZipInfo(addon + '/' + path, STAMP)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o100644 << 16
            archive.writestr(info, content(path))

    # The proof: open the archive again and compare it with the disk, member by member.
    with zipfile.ZipFile(output) as archive:
        if archive.testzip() is not None:
            problems.append('a member failed its checksum: ' + archive.testzip())
        names = sorted(archive.namelist())
        if names != sorted(addon + '/' + path for path in on_disk):
            problems.append('the archive does not hold exactly the add-on\'s files')
        if addon + '/' + toc not in names:
            problems.append('the .toc is not directly inside the add-on\'s folder')
        for path in on_disk:
            if addon + '/' + path in names and archive.read(addon + '/' + path) != content(path):
                problems.append('differs from the file on disk: ' + path)

    with open(output, 'rb') as handle:
        data = handle.read()
    digest = hashlib.sha256(data).hexdigest()
    with open(output + '.sha256', 'w', encoding='utf-8', newline=chr(10)) as handle:
        handle.write(digest + '  ' + os.path.basename(output) + chr(10))

    size = sum(len(content(path)) for path in on_disk)
    print('%s  version %s' % (addon, version))
    print('  %d files, %d bytes unpacked, %d bytes in the archive' % (len(on_disk), size, len(data)))
    print('  sha256 %s' % digest)
    for problem in problems:
        print('  ' + problem)
    print('RESULT: %s' % ('PASS' if not problems else 'FAIL (%d)' % len(problems)))
    return 0 if not problems else 1


if __name__ == '__main__':
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    sys.exit(main(sys.argv[1], sys.argv[2]))
