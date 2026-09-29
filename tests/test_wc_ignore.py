import csv
import subprocess
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).resolve().parents[1] / "wc_ignore.sh"


class WcIgnoreTests(unittest.TestCase):
    def run_script(self, root):
        return subprocess.run(
            ["bash", str(SCRIPT), str(root)], capture_output=True, text=True, check=False
        )

    def test_empty_and_missing_roots(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            result = self.run_script(root)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(
                list(csv.reader(result.stdout.splitlines(keepends=True))),
                [["bytes", "chars", "lines", "words", "max_line_length", "filename"]],
            )
            missing = self.run_script(root / "missing")
            self.assertEqual(missing.returncode, 1)
            self.assertIn("Not a directory", missing.stderr)

    def test_names_counts_and_ignored_paths(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            named = root / 'quote" and\nnewline.txt'
            named.write_text("hello world\n")
            (root / "spaces here.txt").write_text("one two\n")
            (root / "node_modules").mkdir()
            (root / "node_modules" / "ignored.txt").write_text("ignore")
            (root / "ignored.log").write_text("ignore")
            result = self.run_script(root)
            self.assertEqual(result.returncode, 0, result.stderr)
            rows = list(csv.reader(result.stdout.splitlines(keepends=True)))
            values = {row[-1]: row[:-1] for row in rows[1:]}
            self.assertEqual(len(values), 2)
            self.assertEqual(values[str(named)], ["12", "12", "1", "2", "11"])
            self.assertEqual(values[str(root / "spaces here.txt")], ["8", "8", "1", "2", "7"])


if __name__ == "__main__":
    unittest.main()
