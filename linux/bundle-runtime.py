"""Set helper paths only for the frozen application, never disable WebKit sandboxing."""
import os
from pathlib import Path
import sys

root = Path(sys._MEIPASS)
os.environ['PATH'] = str(root / 'bin') + os.pathsep + os.environ.get('PATH', '')
os.environ['WEBKIT_EXEC_PATH'] = str(root / 'libexec')
os.environ['WEBKIT_INJECTED_BUNDLE_PATH'] = str(root / 'webkit-injected')
