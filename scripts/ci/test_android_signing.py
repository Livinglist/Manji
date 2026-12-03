import base64
import json
import tempfile
import unittest
from pathlib import Path

from android_signing import configure, property_value


class AndroidSigningTest(unittest.TestCase):
    def environment(self, package="jiaqifeng.kanji_dictionary"):
        firebase = {"client": [{"client_info": {"android_client_info": {"package_name": package}}}]}
        return {
            "KEYSTORE_BASE64": base64.b64encode(b"test signing material").decode(),
            "STORE_PASSWORD": " p=a:ss\\word\n",
            "KEY_PASSWORD": "private-key-password",
            "KEY_ALIAS": "release",
            "GOOGLE_SERVICES_JSON_BASE64": base64.b64encode(json.dumps(firebase).encode()).decode(),
        }

    def test_writes_manji_configuration_without_exposing_passwords(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            repository, temporary = root / "repo", root / "runner"
            configure(repository, temporary, self.environment())
            self.assertEqual((temporary / "manji-release.jks").read_bytes(), b"test signing material")
            properties = (repository / "android/key.properties").read_text()
            self.assertIn("storePassword=\\ p\\=a\\:ss\\\\word\\n\n", properties)
            self.assertIn(f"storeFile={temporary}/manji-release.jks", properties)
            self.assertEqual((repository / "android/key.properties").stat().st_mode & 0o777, 0o600)
            self.assertEqual((temporary / "manji-release.jks").stat().st_mode & 0o777, 0o600)

    def test_rejects_hacki_firebase_config_before_writing_any_signing_files(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            with self.assertRaisesRegex(ValueError, "jiaqifeng.kanji_dictionary"):
                configure(root / "repo", root / "runner", self.environment("hacki.example"))
            self.assertEqual(list(root.iterdir()), [])

    def test_reports_missing_or_invalid_secrets_without_their_contents(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            with self.assertRaisesRegex(ValueError, "KEYSTORE_BASE64"):
                configure(root, root, {})
            environment = self.environment()
            environment["KEYSTORE_BASE64"] = "not valid base64!"
            with self.assertRaisesRegex(ValueError, "KEYSTORE_BASE64 must contain valid base64"):
                configure(root, root, environment)
            self.assertEqual(list(root.iterdir()), [])

    def test_java_properties_escape_unicode_and_control_characters(self):
        self.assertEqual(property_value("漢\t!\\"), r"\u6f22\t\!\\")


if __name__ == "__main__":
    unittest.main()
