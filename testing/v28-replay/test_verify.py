import tempfile
import unittest
from pathlib import Path
from verify import check_rows, pinned, RUN


class ReplayTests(unittest.TestCase):
    def test_order(self):
        check_rows(b"J-02\tPASS\nJ-01\tPASS\n", {"J-01": "PASS", "J-02": "PASS"})

    def test_reject_corruption(self):
        good = b"J-01\tPASS\n"
        for raw in (b"", good * 2, good[:-1], good + b"\n", b"J-01\tFAIL\n",
                    b"J-01\tPASS\textra\n", b"B-01\tPASS\n", b"J-01\tPASS\r\n"):
            with self.subTest(raw=raw), self.assertRaises(ValueError):
                check_rows(raw, {"J-01": "PASS"})

    def test_pin_before_parsing(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "wrong.zip"
            path.write_bytes(b"not the original")
            with self.assertRaisesRegex(ValueError, "SHA-256"):
                pinned(path, RUN)


if __name__ == "__main__":
    unittest.main()
