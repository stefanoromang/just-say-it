"""Frozen Linux entry: installer and speech helper do not initialise GTK."""
import json
import os
from pathlib import Path
import sys

if '--install-user' in sys.argv:
    from core import VERSION
    from user_install import install, bundle_root
    try:
        binary = install(bundle_root(), Path.home(), VERSION)
    except Exception as error:
        if '--no-launch' in sys.argv: raise
        import gi
        gi.require_version('Gtk', '3.0')
        from gi.repository import Gtk
        message = Gtk.MessageDialog(message_type=Gtk.MessageType.ERROR, buttons=Gtk.ButtonsType.CLOSE, text='Just Say It could not install')
        message.format_secondary_text(str(error) + '\nNo system permissions were requested and your notes were not deleted.')
        message.run(); message.destroy(); sys.exit(1)
    print('Installed for your user: ' + str(binary))
    if '--no-launch' not in sys.argv:
        import subprocess
        subprocess.Popen([str(binary)], start_new_session=True)
elif '--transcribe' in sys.argv:
    import runpy
    sys.argv = [str(Path(__file__).with_name('transcribe.py'))] + sys.argv[2:]
    runpy.run_path(sys.argv[0], run_name='__main__')
elif '--bundle-check' in sys.argv:
    import gi
    gi.require_version('Gtk', '3.0')
    gi.require_version('WebKit2', '4.1')
    from gi.repository import Gtk, WebKit2
    from faster_whisper import WhisperModel
    import app
    import subprocess
    for command in [['ffmpeg', '-version'], ['parec', '--version']]:
        subprocess.run(command, check=True, stdout=subprocess.DEVNULL)
    print(json.dumps({'bundle': 'ok', 'uid': os.getuid(), 'gtk': Gtk.MAJOR_VERSION, 'webkit': WebKit2.get_major_version()}))
elif '--gtk-smoke' in sys.argv:
    import gi
    gi.require_version('Gtk', '3.0'); gi.require_version('WebKit2', '4.1')
    from gi.repository import Gtk, WebKit2, GLib
    import app
    window = Gtk.Window(title='Just Say It package smoke test')
    from writing_desk import WritingDesk
    desk = WritingDesk(window)
    desk.change('First\nSecond')
    desk.undo()
    assert desk.text() == ''
    from core import parse_story
    assert parse_story((Path(app.__file__).with_name('story.txt')).read_text(encoding='utf-8'))['steps'], 'Founder story missing from bundle'
    from appearance import PALETTES, css
    provider = Gtk.CssProvider()
    for palette in PALETTES:
        for dark in (True, False): provider.load_from_data(css(palette, dark).encode())
    web = WebKit2.WebView(); window.add(web); window.show_all()
    passed = False
    def loaded(_, event):
        global passed
        if event == WebKit2.LoadEvent.FINISHED:
            passed = True
            Gtk.main_quit()
    web.connect('load-changed', loaded)
    web.load_html('<!doctype html><title>Just Say It</title><p>Local startup check</p>', 'about:blank')
    GLib.timeout_add_seconds(30, lambda: (Gtk.main_quit(), False)[1])
    Gtk.main()
    print(json.dumps({'gtk_window_and_webkit': passed, 'theme_variants_parsed': 10, 'uid': os.getuid()}))
    sys.exit(0 if passed else 1)
else:
    import runpy
    sys.argv[0] = str(Path(__file__).with_name('app.py'))
    runpy.run_path(sys.argv[0], run_name='__main__')
