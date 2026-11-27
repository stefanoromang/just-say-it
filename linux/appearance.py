"""Shared theme values; color is never the only recording-status indicator."""
PALETTES = {'violet': '#6e52d4', 'ocean': '#146ec2', 'forest': '#147a57', 'rose': '#b83664', 'amber': '#965a0f'}
MODES = ('system', 'light', 'dark')
DARK_ACCENTS = dict(zip(PALETTES, ('#b7a7ff', '#86c8ff', '#79dfbc', '#f2a4c4', '#f2cd8a')))


def colors(dark):
    return dict(zip(('background', 'surface', 'editor', 'text', 'muted', 'border', 'pink', 'cyan'),
                    ('#101626', '#1b263b', '#121d30', '#edf2fa', '#b9c5d8', '#65748f', '#f3a2cc', '#74d9f1') if dark else
                    ('#eef2f9', '#ffffff', '#f8fafe', '#202d44', '#526078', '#79869c', '#9a315f', '#12667c')))


def css(palette, dark):
    accent = PALETTES.get(palette, PALETTES['violet'])
    ink = DARK_ACCENTS.get(palette, DARK_ACCENTS['violet']) if dark else accent
    theme = colors(dark)
    background, surface, editor, text, muted, border = (theme[key] for key in ('background', 'surface', 'editor', 'text', 'muted', 'border'))
    return f'''window, notebook {{background:{background};color:{text}}}
    label {{color:{text}}} .title {{font-size:30px;font-weight:700}} .subtitle {{color:{muted}}}
    .brand-header {{border-bottom:2px solid {theme['cyan']};padding-bottom:16px}}
    entry, textview, textview text {{background:{editor};color:{text}}}
    entry, scrolledwindow {{border:1px solid {border};border-radius:10px}}
    entry selection, textview text selection {{background:{accent};color:white}}
    button {{padding:9px 14px;border-radius:9px;background:{surface};color:{text};border:1px solid {border}}}
    button label {{color:{text}}} button:disabled {{opacity:0.55}}
    button:hover {{background:{editor};border-color:{ink}}}
    button:focus, entry:focus {{outline:2px solid {ink};outline-offset:2px}}
    notebook header {{background:{surface}}}
    notebook tab {{padding:12px}} notebook tab:checked {{border-bottom:3px solid {accent}}}
    notebook tab:checked label {{color:{ink}}}
    textview {{font-family:Sans;font-size:15px}}'''
