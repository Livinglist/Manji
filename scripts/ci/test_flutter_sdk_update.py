import json
import tempfile
import unittest
from pathlib import Path

from flutter_sdk_update import (
    current_version,
    normalize_version,
    resolve_target,
    stable_version_from_refs,
    update_pins,
)


class FlutterUpdateTest(unittest.TestCase):
    def test_stable_ref_selects_its_exact_tag_instead_of_largest_tag(self):
        refs = "\n".join([
            "stable-commit\trefs/heads/stable",
            "stable-commit\trefs/tags/3.50.1",
            "other-commit\trefs/tags/3.99.0",
            "stable-commit\trefs/tags/3.51.0-0.1.pre",
        ])
        self.assertEqual(stable_version_from_refs(refs), "3.50.1")

    def test_annotated_tag_is_matched_by_peeled_commit(self):
        refs = "\n".join([
            "stable-commit\trefs/heads/stable",
            "tag-object\trefs/tags/3.50.1",
            "stable-commit\trefs/tags/3.50.1^{}",
        ])
        self.assertEqual(stable_version_from_refs(refs), "3.50.1")
        with self.assertRaises(ValueError):
            stable_version_from_refs("stable-commit\trefs/heads/stable")

    def test_versions_reject_prereleases_and_command_text(self):
        self.assertEqual(normalize_version(" v3.50.1 "), "3.50.1")
        for invalid in ("3.50.1-beta", "3.50", "3.050.1", "3.50.1\nother=bad", "$(id)"):
            with self.subTest(invalid=invalid), self.assertRaises(ValueError):
                normalize_version(invalid)

    def test_automatic_updates_never_downgrade_but_manual_pins_can(self):
        self.assertEqual(resolve_target("3.50.1", "", "3.49.0"), ("3.49.0", True))
        self.assertEqual(resolve_target("3.50.1", "3.49.0", ""), ("3.49.0", False))
        self.assertEqual(resolve_target("3.50.1", "", "3.51.0"), ("3.51.0", False))

    def test_both_pins_update_without_touching_sdk_or_dependency_flutter(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            pubspec = (
                "name: example\nenvironment:\n"
                "  sdk: \">=3.14.0 <4.0.0\"\n"
                "  flutter: '3.50.1' # pin\n"
                "dependencies:\n  flutter:\n    sdk: flutter\n"
            )
            (root / "pubspec.yaml").write_text(pubspec)
            (root / ".fvmrc").write_text(json.dumps({"flutter": "3.50.1", "other": True}))
            self.assertEqual(current_version(root), "3.50.1")
            update_pins(root, "3.51.0")
            self.assertEqual(current_version(root), "3.51.0")
            self.assertEqual((root / "pubspec.yaml").read_text(), pubspec.replace("3.50.1", "3.51.0"))
            self.assertTrue(json.loads((root / ".fvmrc").read_text())["other"])
            update_pins(root, "3.51.0")
            self.assertEqual(current_version(root), "3.51.0")

    def test_divergent_pins_are_rejected_before_mutating_either_file(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            pubspec = 'environment:\n  flutter: "3.50.1"\n'
            fvm = '{"flutter": "3.49.0"}'
            (root / "pubspec.yaml").write_text(pubspec)
            (root / ".fvmrc").write_text(fvm)
            with self.assertRaises(ValueError):
                update_pins(root, "3.51.0")
            self.assertEqual((root / "pubspec.yaml").read_text(), pubspec)
            self.assertEqual((root / ".fvmrc").read_text(), fvm)


if __name__ == "__main__":
    unittest.main()
