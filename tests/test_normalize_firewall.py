import importlib.util
from pathlib import Path
import unittest

spec = importlib.util.spec_from_file_location('normalize_firewall', Path(__file__).with_name('normalize-firewall.py'))
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

class FirewallComparisonTest(unittest.TestCase):
    empty_nat = '*nat\n:PREROUTING ACCEPT [0:0]\n:INPUT ACCEPT [0:0]\n:OUTPUT ACCEPT [0:0]\n:POSTROUTING ACCEPT [0:0]\nCOMMIT\n'

    def test_empty_table_is_equivalent_to_absent(self):
        self.assertEqual(module.normalize(self.empty_nat), module.normalize(''))

    def test_changed_policy_is_not_ignored(self):
        self.assertNotEqual(module.normalize(self.empty_nat.replace('OUTPUT ACCEPT', 'OUTPUT DROP')), module.normalize(''))

    def test_routing_rule_is_not_ignored(self):
        rules = self.empty_nat.replace('COMMIT', '-A OUTPUT -j REDIRECT --to-ports 9040\nCOMMIT')
        self.assertNotEqual(module.normalize(rules), module.normalize(''))

if __name__ == '__main__':
    unittest.main()
