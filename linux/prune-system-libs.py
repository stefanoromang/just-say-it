"""Remove libraries every Debian or Ubuntu desktop provides from the frozen bundle, so the system's own are used.

Older bundled copies of GTK, GLib and the C++ runtime clash with newer system ones (for example WebKit on
Debian 13 needs a newer libstdc++ than the one the build machine had). The desktop pieces removed here are
the same ones the GTK interface needs anyway; speech recognition, ffmpeg and Python stay bundled.
libexpat and libffi stay bundled: the bundled Python is built against Ubuntu's copies (Debian 12's libexpat
lacks a function Ubuntu's Python calls), and both are backwards-compatible on newer systems.
"""
from pathlib import Path
import sys

SYSTEM = ('libgtk-3', 'libgdk-3', 'libgdk_pixbuf', 'libglib-2.0', 'libgobject-2.0', 'libgio-2.0', 'libgmodule-2.0',
          'libgirepository', 'libcairo', 'libpango', 'libharfbuzz', 'libfontconfig', 'libfreetype', 'libatk', 'libatspi',
          'libepoxy', 'libX', 'libxcb', 'libxkbcommon', 'libwayland', 'libdbus-1', 'libsystemd', 'libudev', 'libstdc++',
          'libgcc_s', 'libicu', 'libpixman', 'libpng16', 'libfribidi', 'libthai', 'libdatrie', 'libgraphite2',
          'libpcre2', 'libmount', 'libblkid', 'libselinux', 'libpulse', 'libasound', 'libdrm', 'libgbm',
          'libvulkan', 'libbrotli', 'libuuid', 'libcap', 'libgcrypt', 'libgpg-error', 'libjpeg', 'libtiff', 'libwebp',
          'librsvg', 'libxml2', 'libdeflate', 'libLerc', 'libjbig', 'libsharpyuv', 'libtinfo', 'libncursesw', 'libreadline')


def prune(folder):
    removed = []
    for path in sorted(Path(folder).rglob('*.so*')):
        if path.is_file() and path.name.startswith(SYSTEM) and 'python' not in path.name:
            path.unlink(); removed.append(path.name)
    return removed


if __name__ == '__main__':
    gone = prune(sys.argv[1])
    print('Using the desktop\'s own copy of %d libraries' % len(gone))
