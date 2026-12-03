"""Materialize Android release configuration from GitHub Actions secrets."""

import base64
import binascii
import json
import os
from pathlib import Path


PACKAGE_NAME = "jiaqifeng.kanji_dictionary"
REQUIRED_SECRETS = (
    "KEYSTORE_BASE64",
    "STORE_PASSWORD",
    "KEY_PASSWORD",
    "KEY_ALIAS",
    "GOOGLE_SERVICES_JSON_BASE64",
)


def decode_secret(value, name):
    try:
        decoded = base64.b64decode("".join(value.split()), validate=True)
    except (ValueError, binascii.Error):
        raise ValueError(f"{name} must contain valid base64") from None
    if not decoded:
        raise ValueError(f"{name} must not decode to an empty file")
    return decoded


def property_value(value):
    """Escape a Java Properties value, including non-ASCII signing passwords."""
    escaped = []
    escapes = {"\\": "\\\\", "\n": "\\n", "\r": "\\r", "\t": "\\t", "\f": "\\f"}
    for character in value:
        if character in escapes:
            escaped.append(escapes[character])
        elif character in " =:#!":
            escaped.append("\\" + character)
        elif ord(character) < 32 or ord(character) > 126:
            encoded = character.encode("utf-16-be")
            escaped.extend(
                f"\\u{int.from_bytes(encoded[i:i + 2], 'big'):04x}"
                for i in range(0, len(encoded), 2)
            )
        else:
            escaped.append(character)
    return "".join(escaped)


def write_private(path, content):
    path.parent.mkdir(parents=True, exist_ok=True)
    # Set permissions on existing files too, without printing their contents.
    descriptor = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(descriptor, "wb") as destination:
        destination.write(content)
    path.chmod(0o600)


def configure(repository, temporary_directory, environment):
    missing = [name for name in REQUIRED_SECRETS if not environment.get(name)]
    if missing:
        raise ValueError("Configure these repository secrets: " + ", ".join(missing))

    keystore = decode_secret(environment["KEYSTORE_BASE64"], "KEYSTORE_BASE64")
    firebase = decode_secret(
        environment["GOOGLE_SERVICES_JSON_BASE64"], "GOOGLE_SERVICES_JSON_BASE64"
    )
    try:
        configuration = json.loads(firebase)
        packages = {
            client["client_info"]["android_client_info"]["package_name"]
            for client in configuration["client"]
        }
    except (ValueError, TypeError, KeyError):
        raise ValueError("GOOGLE_SERVICES_JSON_BASE64 is not a Firebase Android configuration") from None
    if PACKAGE_NAME not in packages:
        raise ValueError(f"Firebase configuration must include Android package {PACKAGE_NAME}")

    keystore_path = temporary_directory / "manji-release.jks"
    properties = {
        "storePassword": environment["STORE_PASSWORD"],
        "keyPassword": environment["KEY_PASSWORD"],
        "keyAlias": environment["KEY_ALIAS"],
        "storeFile": str(keystore_path.resolve()),
    }
    write_private(keystore_path, keystore)
    write_private(repository / "android/app/google-services.json", firebase)
    write_private(
        repository / "android/key.properties",
        "".join(f"{key}={property_value(value)}\n" for key, value in properties.items()).encode("ascii"),
    )


if __name__ == "__main__":
    try:
        configure(
            Path(__file__).resolve().parents[2],
            Path(os.environ["RUNNER_TEMP"]),
            os.environ,
        )
    except (ValueError, KeyError) as error:
        raise SystemExit(str(error)) from None
