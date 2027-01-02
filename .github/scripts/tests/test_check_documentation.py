import importlib.util
import tempfile
import unittest
from pathlib import Path


SCRIPT_PATH = Path(__file__).parents[1] / "check-documentation.py"
SPEC = importlib.util.spec_from_file_location("check_documentation", SCRIPT_PATH)
MODULE = importlib.util.module_from_spec(SPEC)
assert SPEC.loader is not None
SPEC.loader.exec_module(MODULE)


class DocumentationValidationTests(unittest.TestCase):
    @staticmethod
    def installation_example(requirement, url="https://github.com/frankgumeta/DaVinci.git"):
        return (
            "### Swift Package Manager\n\n"
            "```swift\n"
            "dependencies: [\n"
            f'    .package(url: "{url}", {requirement})\n'
            "]\n"
            "```\n"
        )

    def test_prerelease_requires_exact_pin_in_the_installation_example(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / ".github").mkdir()
            (root / ".github" / "version-policy.json").write_text(
                '{"stableDependencyVersion": "2.0.0", "currentPreRelease": "2.0.0-rc.1"}',
                encoding="utf-8",
            )
            readme = root / "README.md"
            exact = self.installation_example('exact: "2.0.0-rc.1"')
            readme.write_text(exact, encoding="utf-8")
            self.assertEqual(MODULE.validate_release_floor(root), [])
            for example in (
                self.installation_example('from: "2.0.0-rc.1"'),
                self.installation_example('from: "2.0.0"'),
                self.installation_example('exact: "2.0.0-rc.1"', "https://example.com/DaVinci.git"),
                exact.replace("dependencies:", "// dependencies:"),
                f"<!--\n{exact}-->\n",
                exact.replace("### Swift Package Manager", "### Other examples"),
            ):
                with self.subTest(example=example):
                    readme.write_text(example + '\nUse `exact: "2.0.0-rc.1"`.', encoding="utf-8")
                    self.assertTrue(MODULE.validate_release_floor(root))

    def test_stable_version_in_prose_does_not_validate_an_old_example(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / ".github").mkdir()
            (root / ".github" / "version-policy.json").write_text(
                '{"stableDependencyVersion": "2.0.0", "currentPreRelease": null}',
                encoding="utf-8",
            )
            (root / "README.md").write_text(
                self.installation_example('exact: "2.0.0-rc.1"') + '\nUse `from: "2.0.0"`.',
                encoding="utf-8",
            )
            self.assertTrue(MODULE.validate_release_floor(root))

    def test_detects_removed_api_in_nested_docs(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "Docs").mkdir()
            (root / ".github").mkdir()
            (root / ".github" / "version-policy.json").write_text(
                '{"stableDependencyVersion": "1.4.0"}', encoding="utf-8"
            )
            (root / "README.md").write_text('from: "1.4.0"', encoding="utf-8")
            (root / "Docs" / "Usage.md").write_text(
                'DSIconButton(systemName: "trash") {}', encoding="utf-8"
            )

            failures = MODULE.find_removed_api_references(root)

            self.assertEqual(len(failures), 1)
            self.assertIn("raw systemName", failures[0])

    def test_current_api_examples_pass(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "Docs").mkdir()
            (root / ".github").mkdir()
            (root / ".github" / "version-policy.json").write_text(
                '{"stableDependencyVersion": "1.4.0"}', encoding="utf-8"
            )
            (root / "README.md").write_text(
                self.installation_example('from: "1.4.0"') + '\n'
                'DSText("Save", role: .titleMedium) {}\n'
                'DSTextStyle(size: 24, lineHeight: 30, weight: .bold, relativeTo: .title2)\n'
                'DSButton("Save", appearance: .primary) {}',
                encoding="utf-8",
            )
            (root / "ACCESSIBILITY.md").write_text(
                'DSIconButton(symbol: trash, titleForAccessibility: "Delete") {}',
                encoding="utf-8",
            )
            (root / "CONTRIBUTING.md").write_text("Appearance", encoding="utf-8")

            failures = (
                MODULE.find_removed_api_references(root)
                + MODULE.validate_release_floor(root)
            )

            self.assertEqual(failures, [])

    def test_detects_removed_2_0_typography_apis(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "Docs").mkdir()
            (root / ".github").mkdir()
            (root / ".github" / "version-policy.json").write_text(
                '{"stableDependencyVersion": "1.4.0"}', encoding="utf-8"
            )
            (root / "README.md").write_text('from: "1.4.0"', encoding="utf-8")
            (root / "Docs" / "Usage.md").write_text(
                'DSText("Title", role: .title)\n'
                'theme.typography.title\n'
                '    title: DSTextStyle(size: 24, lineHeight: 30, weight: .bold, relativeTo: .title)\n',
                encoding="utf-8",
            )

            failures = MODULE.find_removed_api_references(root)

            self.assertEqual(len(failures), 3)
            self.assertIn("removed text title role", failures[0])
            self.assertIn("removed title typography member", failures[1])
            self.assertIn("removed title typography initializer", failures[2])

    def test_migration_guide_can_reference_removed_apis(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "Docs").mkdir()
            (root / "Docs" / "Migration-2.0.md").write_text(
                'DSText("Title", role: .title)\n'
                'theme.typography.title\n',
                encoding="utf-8",
            )

            self.assertEqual(MODULE.find_removed_api_references(root), [])


if __name__ == "__main__":
    unittest.main()
