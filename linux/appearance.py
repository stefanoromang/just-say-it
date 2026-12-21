"""Shared theme values; color is never the only recording-status indicator."""
# The 3.0.6 look: a bright window with one green accent ('forest'). Other palettes remain a choice.
PALETTES = {'violet': '#6e52d4', 'ocean': '#146ec2', 'forest': '#0b7a5c', 'rose': '#b83664', 'amber': '#965a0f'}
DEFAULT_PALETTE, DEFAULT_MODE = 'forest', 'light'
# The looks: follow the desktop, Light, Dark, and SR Mode (Stefano Roman's own colors) in light and dark.
MODES = ('system', 'light', 'dark', 'srLight', 'srDark')
DARK_ACCENTS = dict(zip(PALETTES, ('#b7a7ff', '#86c8ff', '#5fd9b4', '#f2a4c4', '#f2cd8a')))


def is_sr(mode):
    return mode in ('srLight', 'srDark')


def colors(dark, sr=False):
    if sr:
        return dict(zip(('background', 'surface', 'editor', 'text', 'muted', 'border', 'pink', 'cyan'),
                        ('#000000', '#0a0b10', '#12141c', '#f2f5ff', '#a9b1c6', '#3a3f52', '#ff5c5c', '#fff200') if dark else
                        ('#eef6f9', '#ffffff', '#ffffff', '#0a2230', '#4a6170', '#c5d6de', '#b8000f', '#1447e6')))
    return dict(zip(('background', 'surface', 'editor', 'text', 'muted', 'border', 'pink', 'cyan'),
                    ('#12161b', '#1c2229', '#161b21', '#eef1f4', '#aeb7c2', '#3a444f', '#5fd9b4', '#7acfd9') if dark else
                    ('#f6f7f9', '#ffffff', '#ffffff', '#16202b', '#55606e', '#d5dae1', '#0b7a5c', '#0e6b74')))


def css(palette, dark, sr=False):
    accent = PALETTES.get(palette, PALETTES[DEFAULT_PALETTE])
    ink = DARK_ACCENTS.get(palette, DARK_ACCENTS[DEFAULT_PALETTE]) if dark else accent
    theme = colors(dark, sr)
    # SR Mode: red for the selected tab and focus, a solid red behind selected text (white stays readable on it).
    if sr: accent, ink = ('#d40f18' if dark else '#c8000f'), theme['pink']
    background, surface, editor, text, muted, border = (theme[key] for key in ('background', 'surface', 'editor', 'text', 'muted', 'border'))
    return f'''window, notebook {{background:{background};color:{text}}}
    label {{color:{text}}} .title {{font-size:30px;font-weight:700}} .subtitle {{color:{muted}}}
    .brand-header {{border-bottom:1px solid {border};padding-bottom:16px}}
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
