import unittest
from pathlib import Path


class TestReadme(unittest.TestCase):
    def test_readme_exists(self):
        readme = Path(__file__).resolve().parent.parent / "README.md"
        self.assertTrue(readme.is_file(), "README.md should exist")


if __name__ == "__main__":
    unittest.main()