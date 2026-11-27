import gi
gi.require_version('Gtk', '3.0')
from gi.repository import Gtk, Gdk, GLib
from pathlib import Path
from writing_tools import ACTIONS, apply, count, replace


class WritingDesk(Gtk.Box):
    def __init__(self, window):
        super().__init__(orientation=Gtk.Orientation.VERTICAL, spacing=12, margin=16)
        self.window = window; self.previous = None
        self.buffer = Gtk.TextBuffer()
        toolbar = Gtk.Box(spacing=8); self.pack_start(toolbar, False, False, 0)
        for title, action in [('Import text', self.import_text), ('Export .txt', self.export_text), ('Copy plain text', self.copy), ('Undo tool action', self.undo)]: self.button(toolbar, title, action)
        view = Gtk.TextView(buffer=self.buffer, wrap_mode=Gtk.WrapMode.WORD_CHAR)
        scroll = Gtk.ScrolledWindow(); scroll.add(view); self.pack_start(scroll, True, True, 0)
        self.find = Gtk.Entry(placeholder_text='Find literal text'); self.replacement = Gtk.Entry(placeholder_text='Replace with')
        self.match_case = Gtk.CheckButton(label='Match case')
        search = Gtk.Box(spacing=8); search.pack_start(self.find, True, True, 0); search.pack_start(self.replacement, True, True, 0); search.pack_start(self.match_case, False, False, 0)
        self.button(search, 'Replace all', lambda: self.change(replace(self.text(), self.find.get_text(), self.replacement.get_text(), self.match_case.get_active()))); self.pack_start(search, False, False, 0)
        grid = Gtk.FlowBox(); grid.set_selection_mode(Gtk.SelectionMode.NONE)
        for i, title in enumerate(ACTIONS):
            button = Gtk.Button(label=title); button.connect('clicked', lambda _, action=i: self.change(apply(action, self.text()))); grid.add(button)
        self.pack_start(grid, False, False, 0)
        self.counts = Gtk.Label(xalign=0); self.pack_start(self.counts, False, False, 0)
        self.status = Gtk.Label(label='Private scratchpad · export before closing; nothing saved or sent automatically', xalign=0, wrap=True); self.pack_start(self.status, False, False, 0)
        self.buffer.connect('changed', lambda *_: self.update()); self.find.connect('changed', lambda *_: self.update()); self.match_case.connect('toggled', lambda *_: self.update()); self.update()
    def text(self): return self.buffer.get_text(self.buffer.get_start_iter(), self.buffer.get_end_iter(), False)
    def update(self):
        text = self.text(); self.counts.set_text(f'{len(text.split())} words · {len(text)} characters · {count(text, self.find.get_text(), self.match_case.get_active())} matches')
    def button(self, box, title, action):
        button = Gtk.Button(label=title); button.connect('clicked', lambda *_: action()); box.pack_start(button, False, False, 0)
    def change(self, text):
        if text == self.text(): return
        self.previous = self.text(); self.buffer.set_text(text); self.status.set_text('Changed locally · Undo available')
    def undo(self):
        if self.previous is not None: self.buffer.set_text(self.previous); self.previous = None; self.status.set_text('Last tool action undone')
    def copy(self): Gtk.Clipboard.get(Gdk.SELECTION_CLIPBOARD).set_text(self.text(), -1); self.status.set_text('Copied as plain text')
    def choose(self, save):
        dialog = Gtk.FileChooserDialog(title='Export draft' if save else 'Import UTF-8 text', parent=self.window, action=Gtk.FileChooserAction.SAVE if save else Gtk.FileChooserAction.OPEN)
        dialog.add_buttons('Cancel', Gtk.ResponseType.CANCEL, 'Save' if save else 'Import', Gtk.ResponseType.OK)
        if save: dialog.set_do_overwrite_confirmation(True); dialog.set_current_name('Just Say It draft.txt')
        path = Path(dialog.get_filename()) if dialog.run() == Gtk.ResponseType.OK else None
        dialog.destroy(); return path
    def import_text(self):
        path = self.choose(False)
        if path is None: return
        try:
            if path.stat().st_size > 2_000_000: raise ValueError('Maximum import is 2 MB')
            self.change(path.read_text(encoding='utf-8')); self.status.set_text('Imported; original file unchanged')
        except (OSError, ValueError) as error: self.status.set_text('Import failed: ' + str(error))
    def export_text(self):
        path = self.choose(True)
        if path is None: return
        try: GLib.file_set_contents(str(path), self.text().encode('utf-8')); self.status.set_text('Text exported')
        except (GLib.Error, OSError, ValueError) as error: self.status.set_text('Export failed: ' + str(error))
