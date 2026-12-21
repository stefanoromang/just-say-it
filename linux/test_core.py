from pathlib import Path
import tempfile
import unittest
from core import DEFAULT_LANGUAGES, parse_story, combined, merge_caption, parse_transcript, unique_note, version_parts, release_asset, route, scribe_body, adds_content
from user_install import install
from appearance import PALETTES, MODES, DARK_ACCENTS, DEFAULT_PALETTE, DEFAULT_MODE, colors, css, is_sr


class CoreTests(unittest.TestCase):
    def test_bilingual_defaults(self):
        self.assertEqual(DEFAULT_LANGUAGES, ('en', 'es'))
        custom = dict(languages=['it', 'pt'])
        prefs = dict(languages=list(DEFAULT_LANGUAGES)); prefs.update(custom)
        self.assertEqual(prefs['languages'], ['it', 'pt'])
    def test_palette_contrast_and_fallback(self):
        def luminance(color):
            values = [int(color[i:i+2], 16) / 255 for i in (1, 3, 5)]
            values = [v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in values]
            return sum(v*w for v,w in zip(values, (0.2126, 0.7152, 0.0722)))
        self.assertEqual(len(PALETTES), 5); self.assertEqual(MODES, ('system', 'light', 'dark', 'srLight', 'srDark'))
        self.assertTrue(is_sr('srLight') and is_sr('srDark') and not is_sr('light'))
        for dark in (True, False):
            theme = colors(dark, sr=True)
            self.assertNotEqual(theme, colors(dark))
            for foreground in ('text', 'muted', 'pink', 'cyan'):
                for background in ('background', 'surface', 'editor'):
                    a, b = luminance(theme[foreground]), luminance(theme[background])
                    self.assertGreaterEqual((max(a, b) + 0.05) / (min(a, b) + 0.05), 4.5, ('SR', dark, foreground, background))
            self.assertIn(theme['background'], css('forest', dark, True))
            self.assertGreaterEqual(1.05 / (luminance('#d40f18' if dark else '#c8000f') + 0.05), 4.5)
        for name, color in PALETTES.items():
            self.assertGreaterEqual(1.05 / (luminance(color) + 0.05), 4.5, name)
            for dark in (True, False): self.assertIn(color, css(name, dark))
        self.assertIn(PALETTES['forest'], css('invalid', False))
        self.assertEqual((DEFAULT_PALETTE, DEFAULT_MODE), ('forest', 'light'))
        for dark in (True, False):
            for background in ('background', 'surface', 'editor'):
                a, b = luminance((DARK_ACCENTS if dark else PALETTES)['forest']), luminance(colors(dark)[background])
                self.assertGreaterEqual((max(a, b) + 0.05) / (min(a, b) + 0.05), 4.5, (dark, background))
        for dark in (True, False):
            theme = colors(dark)
            for foreground in ('text', 'muted', 'pink', 'cyan'):
                for background in ('background', 'surface', 'editor'):
                    a, b = luminance(theme[foreground]), luminance(theme[background])
                    self.assertGreaterEqual((max(a, b) + 0.05) / (min(a, b) + 0.05), 4.5, (dark, foreground, background))
            for accent in (DARK_ACCENTS if dark else PALETTES).values():
                a, b = luminance(accent), luminance(theme['surface'])
                self.assertGreaterEqual((max(a, b) + 0.05) / (min(a, b) + 0.05), 4.5)

    def test_story_parses_and_matches_readme(self):
        root = Path(__file__).resolve().parent.parent
        story = parse_story((root / 'assets/story.txt').read_text(encoding='utf-8'))
        self.assertEqual([s['number'] for s in story['steps']], ['1', '2', '3'])
        readme = (root / 'README.md').read_text(encoding='utf-8')
        for s in story['steps']:
            self.assertIn(s['body'], readme); self.assertIn('**' + s['tagline'] + '**', readme)
        self.assertIsNone(parse_story('Title\nSub\n1|only two\nGo'))

    def test_vtt_names(self):
        rows = parse_transcript('WEBVTT\n\n00:00:01.000 --> 00:00:03.000\n<v María Rossi>Hello &amp; welcome.</v>\n\n00:00:04.000 --> 00:00:05.000\n<v Stefano>Thank you.</v>')
        self.assertEqual(rows, [{'speaker': 'María Rossi', 'text': 'Hello & welcome.'}, {'speaker': 'Stefano', 'text': 'Thank you.'}])

    def test_srt(self):
        self.assertEqual(parse_transcript('1\n00:00:01,000 --> 00:00:02,000\nAna: Hola.')[0]['speaker'], 'Ana')

    def test_no_guessed_identity(self):
        self.assertEqual(parse_transcript('Unattributed speech.')[0]['speaker'], 'Speaker')

    def test_caption_revisions(self):
        lines = []; row = dict(service='meet', session='meeting-1', segment='1', speaker='Ana', text='Hello')
        session = merge_caption(lines, row, None)
        merge_caption(lines, dict(row, text='Hello everyone.'), session)
        self.assertEqual(len(lines), 1); self.assertEqual(lines[0]['text'], 'Hello everyone.')
        merge_caption(lines, dict(row, session='other'), session)
        self.assertEqual(len(lines), 1)

    def test_sources_separate(self):
        self.assertIn('LOCAL AUDIO BACKUP', combined('Me: hello', [dict(speaker='Ana', text='Hola')]))

    def test_never_overwrites(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = unique_note(tmp, 'Meeting'); path.write_text('Keep me')
            second = unique_note(tmp, 'Meeting')
            self.assertNotEqual(path, second); self.assertEqual(path.read_text(), 'Keep me')

    def test_version(self):
        self.assertGreater(version_parts('v2.10'), version_parts('2.9.0'))
        with self.assertRaises(ValueError): version_parts('2.7;execute')

    def test_update_source_and_hash(self):
        release = dict(tag_name='v2.8', assets=[dict(name='JustSayIt-2.8.0-linux-x64-setup.run', digest='sha256:' + 'a' * 64, browser_download_url='https://github.com/stefanoromang/just-say-it/releases/download/v2.8/JustSayIt-2.8.0-linux-x64-setup.run')])
        self.assertIsNotNone(release_asset(release))
        release['assets'][0]['browser_download_url'] = 'https://attacker.invalid/payload'
        with self.assertRaises(ValueError): release_asset(release)

    def test_scribe_does_not_invent_greetings(self):
        self.assertEqual(scribe_body('Hi Stefano,\nThe report is ready.\n\nBest regards,\nLaura', 'the report is ready'), 'The report is ready.')
        self.assertEqual(scribe_body('Hi Laura,\nThe report is ready.', 'Hi Laura, the report is ready'), 'Hi Laura,\nThe report is ready.')
        self.assertEqual(scribe_body('Laura will send the report.', 'Laura will send the report'), 'Laura will send the report.')
        self.assertEqual(scribe_body('Someone: The report is ready.', 'the report is ready'), 'The report is ready.')
        self.assertEqual(scribe_body('Paolo — Il rapporto è pronto.', 'il rapporto è pronto'), 'Il rapporto è pronto.')
        self.assertEqual(scribe_body('Summary: The report is ready.', 'summarize the report'), 'Summary: The report is ready.')
        self.assertEqual(scribe_body('Laura, the report is ready.', 'tell Laura the report is ready'), 'the report is ready.')

    def test_user_install_only_touches_home_and_keeps_data(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp); source = base / 'source'; source.mkdir()
            binary = source / 'justsayit'; binary.write_text('#!/bin/sh\nexit 0\n'); binary.chmod(0o755)
            home = base / 'User With Spaces'; home.mkdir()
            notes = home / 'Documents/Just Say It Notes'; notes.mkdir(parents=True); (notes / 'keep.txt').write_text('Keep my notes')
            launcher = install(source, home, '2.8.0')
            self.assertTrue(launcher.is_file()); self.assertTrue(launcher.stat().st_mode & 0o111)
            first = (home / '.local/opt/just-say-it/current').resolve()
            install(source, home, '2.8.0')
            self.assertTrue(first.exists()); self.assertNotEqual(first, (home / '.local/opt/just-say-it/current').resolve())
            self.assertEqual((notes / 'keep.txt').read_text(), 'Keep my notes')
            self.assertIn(str(launcher), (home / '.local/share/applications/just-say-it.desktop').read_text())

    def test_install_rejects_missing_binary_and_invalid_version(self):
        with tempfile.TemporaryDirectory() as temp:
            with self.assertRaises(ValueError): install(temp, temp, '../../escape')
            with self.assertRaises(ValueError): install(temp, temp, '2.8.0')

    def test_collectiviq_rule(self):
        self.assertEqual(route('route:notetaker:Notetaker'), 'Notetaker')
        self.assertIsNone(route('route:missing'))
        for old in ('route:assistant:Ana', 'route:none'):
            with self.assertRaises(ValueError): route(old)

    def test_dictation_adds_nothing(self):
        self.assertFalse(adds_content('I think we should meet on Wednesday at 3 PM.', 'um I think we should uh meet on Tuesday no wait Wednesday at 3pm'))
        self.assertFalse(adds_content('Cuando hice la compra, no me di cuenta de que era una suscripción.', 'cuando hice la compra no me percaté de que era una suscripción'))
        self.assertTrue(adds_content('Should I provide an opinion on this?', 'Opinion on this'))
        self.assertTrue(adds_content('Every single email related to Chase must go to the Finance folder.', 'every single email related to'))
        self.assertTrue(adds_content('Every single email related to Stefano', 'every single email related to'))
        self.assertFalse(adds_content('Laura will send the report on Friday.', 'laura will send the report on friday'))


if __name__ == '__main__': unittest.main()
