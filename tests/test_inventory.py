import json
import unittest
from pathlib import Path
from tools.validate_inventory import validate

class InventoryTests(unittest.TestCase):
    def setUp(self):
        self.data = json.loads(Path("examples/estate.json").read_text())
    def test_valid(self):
        self.assertTrue(validate(self.data)["valid"])
    def test_overlap(self):
        self.data["hub"] = "10.10.0.0/16"
        with self.assertRaises(ValueError):
            validate(self.data)
    def test_subnet(self):
        self.data["spokes"][0]["subnet"] = "10.99.1.0/24"
        with self.assertRaises(ValueError):
            validate(self.data)
    def test_duplicate_subscription(self):
        self.data["subscriptions"]["corp"] = self.data["subscriptions"]["online"]
        with self.assertRaises(ValueError):
            validate(self.data)
    def test_duplicate_spoke(self):
        self.data["spokes"][1]["name"] = "corp"
        with self.assertRaises(ValueError):
            validate(self.data)
    def test_missing_role(self):
        del self.data["subscriptions"]["corp"]
        with self.assertRaises(ValueError):
            validate(self.data)
