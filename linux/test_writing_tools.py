import unittest
from writing_tools import apply, count, replace

class WritingToolsTests(unittest.TestCase):
    def test_transformations(self):
        cases = [(0, '  Hola   María  \n\tbudget  48,000  ', 'Hola María\nbudget 48,000'),
                 (1, '“Olá” and ‘ciao’', '"Olá" and \'ciao\''),
                 (2, ' First \n\nSecond  ', 'First Second'),
                 (3, '1. First\n- Second', '- First\n- Second'),
                 (4, '• Uno\n\n- [x] Dos', '1. Uno\n2. Dos'),
                 (5, '- First\n2. Second', '- [ ] First\n- [ ] Second'),
                 (6, 'Yes\nYes\nNo\nYes', 'Yes\nNo\nYes'),
                 (7, '[01:23] María: Hola\n00:02:04.500 Stefano: Hello', 'María: Hola\nStefano: Hello')]
        for action, text, expected in cases:
            with self.subTest(action=action): self.assertEqual(apply(action, text), expected)
    def test_literals(self):
        self.assertEqual(count('$1 and $1', '$1', False), 2)
        self.assertEqual(count('Hola hola', 'hola', True), 1)
        self.assertEqual(replace('$1 budget', '$1', '$2', False), '$2 budget')
        self.assertEqual(replace('Hola', '', 'x', False), 'Hola')

if __name__ == '__main__': unittest.main()
