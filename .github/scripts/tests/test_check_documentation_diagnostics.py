from contextlib import redirect_stderr, redirect_stdout
import io
import json
import tempfile
import unittest
from unittest.mock import patch
from pathlib import Path

import importlib.util


MODULE_PATH = Path(__file__).parents[1] / "check-documentation-diagnostics.py"
MODULE_SPEC = importlib.util.spec_from_file_location("check_documentation_diagnostics", MODULE_PATH)
assert MODULE_SPEC is not None and MODULE_SPEC.loader is not None
check_documentation_diagnostics = importlib.util.module_from_spec(MODULE_SPEC)
MODULE_SPEC.loader.exec_module(check_documentation_diagnostics)


class DocumentationDiagnosticsTests(unittest.TestCase):
    def write_payload(self, root: Path, diagnostics: list[dict]) -> None:
        path = root / "Build" / "Intermediates" / "DaVinciComponents-diagnostics.json"
        path.parent.mkdir(parents=True)
        path.write_text(json.dumps({"diagnostics": diagnostics}), encoding="utf-8")

    def test_gate_requires_a_diagnostics_file_even_for_a_clean_build(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            output = io.StringIO()
            with patch("sys.argv", ["check-documentation-diagnostics.py", directory]):
                with redirect_stderr(output):
                    self.assertEqual(check_documentation_diagnostics.main(), 2)
                self.assertIn("No DocC diagnostics files", output.getvalue())
                self.write_payload(root, [])
                with redirect_stdout(output):
                    self.assertEqual(check_documentation_diagnostics.main(), 0)
                self.assertIn("1 diagnostics files scanned", output.getvalue())

    def test_own_warning_fails(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            self.write_payload(
                root,
                [
                    {
                        "severity": "warning",
                        "source": "file:///repo/Sources/DaVinciComponents/DSButton.swift",
                        "summary": "unresolved topic",
                        "range": {"start": {"line": 12}},
                    }
                ],
            )
            self.assertEqual(check_documentation_diagnostics.owned_failures(
                check_documentation_diagnostics.diagnostics_files(root)
            ), [
                "/repo/Sources/DaVinciComponents/DSButton.swift:12: warning: unresolved topic"
            ])

    def test_external_warning_is_allowed(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            self.write_payload(
                root,
                [
                    {
                        "severity": "warning",
                        "source": "file:///repo/.build/SwiftUI.swift",
                        "summary": "SDK diagnostic",
                    }
                ],
            )
            self.assertEqual(check_documentation_diagnostics.owned_failures(
                check_documentation_diagnostics.diagnostics_files(root)
            ), [])

    def test_own_note_is_allowed(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            self.write_payload(
                root,
                [
                    {
                        "severity": "note",
                        "source": "file:///repo/Sources/DaVinciComponents/DSButton.swift",
                        "summary": "informational",
                    }
                ],
            )
            self.assertEqual(check_documentation_diagnostics.owned_failures(
                check_documentation_diagnostics.diagnostics_files(root)
            ), [])


if __name__ == "__main__":
    unittest.main()
