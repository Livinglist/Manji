#!/usr/bin/env python3
"""Keep Manji's Flutter pins synchronized and resolve the actual stable release."""

import argparse
import json
import re
import subprocess
from pathlib import Path


VERSION = re.compile(r"(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)\.(?:0|[1-9][0-9]*)")
FLUTTER_PIN = re.compile(
    r"^(?P<prefix>[ \t]+flutter:[ \t]*)(?P<quote>[\"']?)"
    r"(?P<version>[0-9]+\.[0-9]+\.[0-9]+)(?P=quote)"
    r"(?P<tail>[ \t]*(?:#.*)?)(?P<newline>\r?\n)?$"
)


def normalize_version(value):
    version = value.strip()
    if version.startswith(("v", "V")):
        version = version[1:]
    if VERSION.fullmatch(version) is None:
        raise ValueError("Expected an exact stable Flutter version, such as 3.50.1.")
    return version


def pubspec_pin(text):
    """Find only environment.flutter, preserving the surrounding YAML text."""
    lines = text.splitlines(keepends=True)
    in_environment = False
    matches = []
    for index, line in enumerate(lines):
        if re.fullmatch(r"environment:[ \t]*(?:#.*)?\r?\n?", line):
            in_environment = True
            continue
        if in_environment and line.strip() and not line.lstrip().startswith("#"):
            if not line[0].isspace():
                in_environment = False
            elif match := FLUTTER_PIN.fullmatch(line):
                matches.append((index, match))
    if len(matches) != 1:
        raise ValueError("Expected one exact environment.flutter pin in pubspec.yaml.")
    index, match = matches[0]
    version = normalize_version(match["version"])
    return lines, index, match, version


def read_pins(root):
    pubspec = pubspec_pin((root / "pubspec.yaml").read_text())
    fvm = json.loads((root / ".fvmrc").read_text())
    if not isinstance(fvm, dict) or not isinstance(fvm.get("flutter"), str):
        raise ValueError("Expected a Flutter version string in .fvmrc.")
    fvm_version = normalize_version(fvm["flutter"])
    if fvm_version != fvm["flutter"] or pubspec[3] != fvm_version:
        raise ValueError("The Flutter pins in pubspec.yaml and .fvmrc must match exactly.")
    return pubspec, fvm


def current_version(root):
    pubspec, _ = read_pins(root)
    return pubspec[3]


def stable_version_from_refs(refs):
    """Match numeric release tags to stable HEAD, including annotated tags."""
    stable_head = None
    tags = {}
    for line in refs.splitlines():
        parts = line.split()
        if len(parts) != 2:
            continue
        commit, ref = parts
        if ref == "refs/heads/stable":
            stable_head = commit
        elif match := re.fullmatch(
            r"refs/tags/([0-9]+\.[0-9]+\.[0-9]+)(\^\{\})?", ref
        ):
            version = normalize_version(match[1])
            tags.setdefault(version, {})["peeled" if match[2] else "direct"] = commit
    candidates = [
        version
        for version, commits in tags.items()
        if commits.get("peeled", commits.get("direct")) == stable_head
    ]
    if stable_head is None or not candidates:
        raise ValueError("Upstream stable HEAD does not match an exact stable release tag.")
    return max(candidates, key=version_tuple)


def stable_version():
    result = subprocess.run(
        [
            "git", "ls-remote", "https://github.com/flutter/flutter.git",
            "refs/heads/stable", "refs/tags/[0-9]*",
        ],
        check=True,
        capture_output=True,
        text=True,
        timeout=60,
    )
    return stable_version_from_refs(result.stdout)


def version_tuple(version):
    return tuple(int(part) for part in normalize_version(version).split("."))


def update_pins(root, version):
    version = normalize_version(version)
    (lines, index, match, current), fvm = read_pins(root)
    if current == version:
        return
    line = lines[index]
    lines[index] = line[:match.start("version")] + version + line[match.end("version"):]
    fvm["flutter"] = version
    (root / "pubspec.yaml").write_text("".join(lines))
    (root / ".fvmrc").write_text(json.dumps(fvm, indent=2) + "\n")


def resolve_target(current, requested, upstream):
    """Manual pins may downgrade; scheduled updates never downgrade."""
    target = normalize_version(requested) if requested.strip() else normalize_version(upstream)
    up_to_date = target == current or (
        not requested.strip() and version_tuple(target) < version_tuple(current)
    )
    return target, up_to_date


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path.cwd())
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("current")
    commands.add_parser("stable")
    update = commands.add_parser("update")
    update.add_argument("version")
    resolve = commands.add_parser("resolve")
    resolve.add_argument("--requested", default="")
    resolve.add_argument("--github-output", type=Path, required=True)
    args = parser.parse_args()
    try:
        if args.command == "current":
            print(current_version(args.root))
        elif args.command == "stable":
            print(stable_version())
        elif args.command == "update":
            update_pins(args.root, args.version)
        else:
            current = current_version(args.root)
            upstream = stable_version() if not args.requested.strip() else ""
            target, up_to_date = resolve_target(current, args.requested, upstream)
            with args.github_output.open("a") as output:
                output.write(f"current_version={current}\n")
                output.write(f"flutter_version={target}\n")
                output.write(f"up_to_date={str(up_to_date).lower()}\n")
            print(f"Current Flutter: {current}; target: {target}; up to date: {up_to_date}")
    except (ValueError, OSError, subprocess.SubprocessError) as error:
        parser.exit(1, f"Flutter update failed: {error}\n")


if __name__ == "__main__":
    main()
