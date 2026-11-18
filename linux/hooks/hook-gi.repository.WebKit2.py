from PyInstaller.utils.hooks.gi import GiModuleInfo
from pathlib import Path

module = GiModuleInfo('WebKit2', '4.1')
binaries, datas, hiddenimports = module.collect_typelib_data()
root = Path('/usr/lib/x86_64-linux-gnu/webkit2gtk-4.1')
for helper in root.glob('WebKit*Process'):
    binaries.append((str(helper), 'libexec'))
for library in (root / 'injected-bundle').glob('*.so'):
    binaries.append((str(library), 'webkit-injected'))
