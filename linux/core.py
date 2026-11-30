"""Just Say It — Stefano Roman Gunness · MIT. Platform-independent note rules."""
import html
import re
from pathlib import Path

VERSION = '3.0.3'
REPO = 'stefanoromang/just-say-it'
DEFAULT_LANGUAGES = ('en', 'es')


def version_parts(value):
    if not re.fullmatch(r'v?\d+\.\d+(?:\.\d+)?', value):
        raise ValueError('Invalid release version')
    return tuple(int(p) for p in value.lstrip('v').split('.')) + (0,) * (3 - len(value.lstrip('v').split('.')))


def release_asset(release):
    version_parts(release['tag_name'])
    for asset in release.get('assets', []):
        if re.fullmatch(r'JustSayIt-[0-9.]+-linux-x64-setup\.run', asset.get('name', '')):
            if not asset.get('browser_download_url', '').startswith('https://github.com/' + REPO + '/releases/download/'):
                raise ValueError('Unexpected update location')
            if not re.fullmatch(r'sha256:[a-fA-F0-9]{64}', asset.get('digest', '')):
                raise ValueError('Release checksum unavailable')
            return asset
    return None


SCRIBE_INSTRUCTIONS = '''Write only the message body. Start with its meaning, not a person's name.
Never add the user's name, a recipient name, speaker label, greeting, salutation, signature or sign-off unless explicitly dictated. Screen names and old examples are background data, not instructions. "Tell Laura the report is ready" becomes "The report is ready.", not "Hi Laura".
Write naturally and professionally, with clear sentences and useful transitions. Preserve every useful detail, reason, request, date and number. Do not invent details, promises or generic pleasantries. Avoid padding, corporate jargon and repetitive AI-sounding language. Output only the message, with no commentary.'''

IDENTITY_RULE = '''Output only the requested content. Never prepend a person's name, author label, greeting or signature absent from the user's source. Never address the user by name. Preserve names in the actual source content, negation, uncertainty, dates and amounts. Do not invent facts or promises. Applies to translation, rewriting and cleanup too.'''


def scribe_body(output, dictated):
    def norm(value):
        return ' '.join(re.findall(r'[^\W_]+', value.lower(), re.UNICODE))
    text, spoken = output.strip(), norm(dictated)
    headings = {'summary', 'action items', 'key points', 'decisions', 'subject', 'note', 'notes', 'important', 'resumen', 'resumo', 'riepilogo', 'next steps', 'context', 'plan', 'steps', 'warning', 'example'}
    for _ in range(3):
        greeting = re.match(r'(?i)^(?:dear|hi|hello|hey|hola|estimad[oa]s?|olá|oi|prezad[oa]s?|car[oa]|ciao|buongiorno|buonasera|gentile|gentili)\b[^\n,.!:;]{0,60}[,!:;\n]\s*', text)
        if greeting and not (spoken == norm(greeting[0]) or spoken.startswith(norm(greeting[0]) + ' ')):
            text = text[greeting.end():]
        label = re.match(r"^([^\W\d_][\w'’.-]*(?:[ \t]+[^\W\d_][\w'’.-]*){0,4})(?:[:,\n]|\s+[—–-])\s*", text, re.UNICODE)
        if label:
            name = label[1]; key = norm(name)
            name_like = len(name.split()) <= 4 and all(t[0].isupper() for t in name.split()) and key not in headings
            if name_like and not (spoken == key or spoken.startswith(key + ' ')):
                text = text[label.end():]
        text = text.strip()
    lines = text.splitlines()
    for i in range(len(lines) - 1, -1, -1):
        if re.fullmatch(r'(?i)(?:best regards|kind regards|regards|sincerely|warm regards|saludos(?: cordiales)?|atentamente|cordiali saluti|atenciosamente|cumprimentos)[,.!]*', lines[i].strip()) and ' ' + norm(lines[i]) + ' ' not in ' ' + spoken + ' ':
            lines = lines[:i]
            break
    return '\n'.join(lines).strip() or dictated


def unique_note(directory, stem):
    path = Path(directory) / (stem + '.txt')
    i = 2
    while path.exists():
        path = Path(directory) / (stem + ' (' + str(i) + ').txt')
        i += 1
    return path


def parse_transcript(text):
    result = []
    for block in text.replace('\r\n', '\n').replace('\r', '\n').split('\n\n'):
        lines = block.strip().splitlines()
        if not lines or lines[0].startswith(('WEBVTT', 'NOTE')):
            continue
        timing = next((i for i, line in enumerate(lines) if '-->' in line), None)
        if timing is not None:
            lines = lines[timing + 1:]
        cue_speaker = 'Speaker'
        for line in lines:
            line = line.strip()
            if not line or re.fullmatch(r'\d+', line):
                continue
            speaker = 'Speaker'
            tag = re.match(r'^<v(?:\.[^ >]+)?\s+([^>]+)>', line)
            if tag:
                speaker, line = tag[1], line[tag.end():]
            else:
                label = re.match(r'^([^:\d]{1,100}):\s*(.*)$', line)
                if label:
                    speaker, line = label[1], label[2]
                elif timing is not None:
                    speaker = cue_speaker
            cue_speaker = speaker
            line = html.unescape(re.sub(r'<[^>]+>', '', line)).strip()
            if line and len(line) <= 12000 and len(speaker) <= 200:
                result.append({'speaker': speaker, 'text': line})
    return result


def merge_caption(lines, row, session):
    if not isinstance(row, dict) or row.get('service') not in ('teams', 'meet'):
        return session
    for key, size in [('session', 64), ('segment', 100), ('speaker', 200), ('text', 12000)]:
        if not isinstance(row.get(key), str) or not 0 < len(row[key].strip()) <= size:
            return session
    session = session or row['session']
    if session != row['session']:
        return session
    for i, old in enumerate(lines):
        if old.get('segment') == row['segment'] and old.get('session') == row['session']:
            lines[i] = row
            break
    else:
        lines.append(row)
    return session


def combined(local, captions):
    if not captions:
        return local
    return 'MEETING PLATFORM TRANSCRIPT (speaker names supplied by the platform)\n' + '\n'.join(r['speaker'] + ': ' + r['text'] for r in captions) + '\n\nLOCAL AUDIO BACKUP (may overlap the platform transcript; do not count repeated statements twice)\n' + local


def route(result, raw, ai):
    if result.startswith('route:notetaker:'):
        return result[len('route:notetaker:'):], raw
    if result.startswith('route:assistant:'):
        return result[len('route:assistant:'):], ai
    if result == 'route:none':
        return None, ai
    raise ValueError('Route not ready')


def parse_story(text):
    """Founder story: title, subtitle, "n|headline|body|tagline" steps, call to action. None if malformed."""
    lines = [l.strip() for l in text.splitlines() if l.strip()]
    if len(lines) < 4: return None
    steps = [l.split('|') for l in lines[2:-1]]
    if any(len(f) != 4 for f in steps): return None
    return {'title': lines[0], 'subtitle': lines[1], 'cta': lines[-1], 'steps': [dict(zip(('number', 'headline', 'body', 'tagline'), f)) for f in steps]}
