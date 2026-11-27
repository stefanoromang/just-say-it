"""Local, explicit text transformations. Never applied automatically to recorded notes."""
import re

ACTIONS = ('Clean spacing', 'Straighten quotes', 'Join lines', 'Bullet list', 'Numbered list', 'Task checklist', 'Remove repeated lines', 'Remove timestamps')


def apply(action, text):
    lines = text.replace('\r\n', '\n').replace('\r', '\n').split('\n')
    if action == 0: return '\n'.join(re.sub(r'[ \t]+', ' ', line).strip() for line in lines).strip()
    if action == 1: return text.translate(str.maketrans({'“': '"', '”': '"', '‘': "'", '’': "'"}))
    if action == 2: return ' '.join(line.strip() for line in lines if line.strip())
    if action in (3, 4, 5):
        lines = [re.sub(r'^(?:[-*•]\s+(?:\[[ xX]\]\s*)?|\d+[.)]\s+)', '', line.strip()) for line in lines]
        return '\n'.join((f'{i+1}. ' if action == 4 else '- [ ] ' if action == 5 else '- ') + line for i, line in enumerate(filter(None, lines)))
    if action == 6:
        result = []
        for line in lines:
            if not result or result[-1] != line: result.append(line)
        return '\n'.join(result)
    if action == 7: return '\n'.join(re.sub(r'^\s*(?:\[(?:\d{1,2}:)?\d{1,2}:\d{2}(?:[.,]\d+)?\]|(?:\d{1,2}:)?\d{1,2}:\d{2}(?:[.,]\d+)?)\s+', '', line) for line in lines)
    return text


def count(text, query, case_sensitive):
    return len(re.findall(re.escape(query), text, 0 if case_sensitive else re.I)) if query else 0


def replace(text, query, replacement, case_sensitive):
    return re.sub(re.escape(query), lambda _: replacement, text, flags=0 if case_sensitive else re.I) if query else text
