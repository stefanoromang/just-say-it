"""Per-user installation. Never writes /usr, invokes sudo or changes system packages."""
import os
from pathlib import Path
import shutil
import tempfile


def install(source, home, version):
    from core import version_parts
    version_parts(version)
    source, home = Path(source).resolve(), Path(home).resolve()
    if not (source / 'justsayit').is_file():
        raise ValueError('The application bundle is incomplete')
    base = home / '.local/opt/just-say-it'
    base.mkdir(parents=True, exist_ok=True)
    stage = Path(tempfile.mkdtemp(prefix='.install-', dir=base))
    target = base / ('release-' + version)
    if target.exists():
        # Do not modify an installed version underneath a running process.
        target = base / ('release-' + version + '-' + os.urandom(4).hex())
    try:
        shutil.copytree(source, stage / 'app', symlinks=True)
        (stage / 'app').rename(target)
        link = base / '.current-next'
        link.unlink(missing_ok=True)
        link.symlink_to(target.name, target_is_directory=True)
        link.replace(base / 'current')
        binary = home / '.local/bin/just-say-it'
        binary.parent.mkdir(parents=True, exist_ok=True)
        binary.write_text('#!/bin/sh\nexec "$HOME/.local/opt/just-say-it/current/justsayit" "$@"\n')
        binary.chmod(0o755)
        desktop = home / '.local/share/applications/just-say-it.desktop'
        desktop.parent.mkdir(parents=True, exist_ok=True)
        icon = target / '_internal/brand-icon.png'
        icon_line = str(icon) if icon.exists() else 'audio-input-microphone'
        desktop.write_text('[Desktop Entry]\nName=Just Say It\nComment=Private voice typing and meeting notes\nExec="' + str(binary).replace('\\', '\\\\').replace('"', '\\"').replace('%', '%%') + '"\nIcon=' + icon_line + '\nType=Application\nCategories=AudioVideo;Office;\nTerminal=false\n')
        return binary
    finally:
        shutil.rmtree(stage, ignore_errors=True)


def bundle_root():
    import sys
    return Path(sys.executable).resolve().parent
