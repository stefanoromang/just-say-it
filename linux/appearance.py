"""Shared theme values; color is never the only recording-status indicator."""
PALETTES = {'violet': '#6e52d4', 'ocean': '#146ec2', 'forest': '#147a57', 'rose': '#b83664', 'amber': '#965a0f'}
MODES = ('system', 'light', 'dark')


def css(palette, dark):
    accent = PALETTES.get(palette, PALETTES['violet'])
    background, surface, text, muted = ('#1a1d26', '#242834', '#eaedf5', '#b5bdd0') if dark else ('#f6f7fb', '#ffffff', '#202633', '#565f72')
    return f'''window, notebook {{background:{background};color:{text}}}
    label {{color:{text}}} .title {{font-size:30px;font-weight:700}} .subtitle {{color:{muted}}}
    entry, textview, textview text {{background:{surface};color:{text}}}
    button {{padding:9px 14px;border-radius:7px;background:{accent};color:white}}
    button label {{color:white}} button:disabled {{opacity:0.55}}
    notebook tab {{padding:12px}} notebook tab:checked {{border-bottom:3px solid {accent}}}
    textview {{font-family:monospace;font-size:14px}}'''
