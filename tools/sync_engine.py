"""Copies the engine shared by the gathering add-ons into each of them, and checks the copies.

Usage: python -I sync_engine.py [--check]

The engine is written once, in authoring/_gather: its Lua files and the libraries it ships. Every
add-on whose .toc says `## X-Engine: _gather` is shipped whole on its own, as a player downloads
it from CurseForge, so each holds a copy under src/ and Libs/. This writes those copies; with
--check it only says whether they are the same as the engine, and stops with an error if not,
which is what the checks run before a release.
"""
import filecmp
import os
import sys

AUTHORING = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'authoring')
MARKER = '## X-Engine:'


def shared_files(engine):
    """Every file of the engine, as paths under the engine's folder, sorted."""
    found = []
    for part in ('src', 'Libs'):
        for base, _, names in os.walk(os.path.join(engine, part)):
            for name in names:
                if name != '.gitkeep':
                    found.append(os.path.relpath(os.path.join(base, name), engine))
    return sorted(found)


def users():
    """Every add-on folder whose .toc names the shared engine: (folder, engine folder)."""
    out = []
    for name in sorted(os.listdir(AUTHORING)):
        folder = os.path.join(AUTHORING, name)
        if not os.path.isdir(folder) or name == '_gather':
            continue
        for entry in os.listdir(folder):
            if entry.endswith('.toc'):
                with open(os.path.join(folder, entry), encoding='utf-8') as handle:
                    for line in handle:
                        if line.startswith(MARKER):
                            # The engine's folder, beside the add-on's in authoring/.
                            out.append((folder, os.path.join(AUTHORING, line.split(':', 1)[1].strip())))
                break
    return out


def toc_lists(folder):
    """The files the add-on's .toc loads, with forward slashes."""
    for entry in os.listdir(folder):
        if entry.endswith('.toc'):
            with open(os.path.join(folder, entry), encoding='utf-8') as handle:
                return {line.strip().replace('\\', '/') for line in handle if line.strip() and not line.lstrip().startswith('#')}
    return set()


def main(check):
    sys.stdout.reconfigure(encoding='utf-8', errors='backslashreplace')
    wrong = 0
    for folder, engine in users():
        files = shared_files(engine)
        listed = toc_lists(folder)
        differing = 0
        for relative in files:
            source = os.path.join(engine, relative)
            target = os.path.join(folder, relative)
            if not os.path.exists(target) or not filecmp.cmp(source, target, shallow=False):
                differing += 1
                if check:
                    print('%s: %s is not the engine\'s' % (os.path.basename(folder), relative))
                else:
                    os.makedirs(os.path.dirname(target), exist_ok=True)
                    with open(source, 'rb') as reading, open(target, 'wb') as writing:
                        writing.write(reading.read())
                    print('%s: copied %s' % (os.path.basename(folder), relative))
            if relative not in listed and relative.startswith('src/'):
                differing += 1
                print('%s: %s is not loaded by the .toc' % (os.path.basename(folder), relative))
        # Nothing else lives in the copies: a file of the add-on's own belongs elsewhere.
        for part in ('src', 'Libs'):
            base = os.path.join(folder, part)
            if not os.path.isdir(base):
                continue
            for current, _, names in os.walk(base):
                for name in names:
                    relative = os.path.relpath(os.path.join(current, name), folder)
                    if relative not in files:
                        differing += 1
                        print('%s: %s is not the engine\'s and is in its place' % (os.path.basename(folder), relative))
        wrong += differing
        print('%s: %d files of the engine%s' % (os.path.basename(folder), len(files), ', all the same' if not differing else ''))
    return 1 if wrong else 0


if __name__ == '__main__':
    sys.exit(main('--check' in sys.argv[1:]))
