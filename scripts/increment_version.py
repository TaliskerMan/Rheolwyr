#!/usr/bin/env python3
# Copyright (C) 2026 Chuck Talk <chuck@nordheim.online>
# This file is part of Rheolwyr.
#
# Rheolwyr is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as
# published by the Free Software Foundation, version 3.
#
# Rheolwyr is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY. See the GNU GPL v3 for details.
# CP-ChangeComments (2026-11-27, v0.5.22): Normalized license header to GPLv3,
# added docstrings to every function per CP-Comments, and added explicit UTF-8 encoding.

"""Helper utility to auto-increment Rheolwyr's patch version across project manifests."""

import os
import re
import subprocess
import sys

PYPROJECT_PATH = "pyproject.toml"


def get_current_version():
    """Read and return the current semantic version string from pyproject.toml."""
    with open(PYPROJECT_PATH, encoding="utf-8") as handle:
        content = handle.read()
        match = re.search(r'version\s*=\s*"(\d+\.\d+\.\d+)"', content)
        if match:
            return match.group(1)
    return None


def increment_patch_version(version):
    """Increment the patch component of a three-part semantic version string."""
    major, minor, patch = map(int, version.split("."))
    return f"{major}.{minor}.{patch + 1}"


def update_pyproject(new_version):
    """Write new_version into pyproject.toml."""
    with open(PYPROJECT_PATH, encoding="utf-8") as handle:
        content = handle.read()

    new_content = re.sub(
        r'version\s*=\s*"\d+\.\d+\.\d+"',
        f'version = "{new_version}"',
        content,
    )

    with open(PYPROJECT_PATH, "w", encoding="utf-8") as handle:
        handle.write(new_content)
    print(f"Updated pyproject.toml to version {new_version}")


def update_readme(new_version):
    """Update the displayed Version line and .deb filenames in README.md."""
    readme_path = "README.md"
    if os.path.exists(readme_path):
        with open(readme_path, encoding="utf-8") as handle:
            content = handle.read()
        new_content = re.sub(r"Version \d+\.\d+\.\d+", f"Version {new_version}", content)
        new_content = re.sub(
            r"rheolwyr_\d+\.\d+\.\d+-1_all\.deb",
            f"rheolwyr_{new_version}-1_all.deb",
            new_content,
        )
        with open(readme_path, "w", encoding="utf-8") as handle:
            handle.write(new_content)
        print(f"Updated README.md to version {new_version}")


def update_user_guide(new_version):
    """Update the version front matter and .deb filenames in Rheolwyr_User_Guide.md."""
    guide_path = "docs/guide/Rheolwyr_User_Guide.md"
    if os.path.exists(guide_path):
        with open(guide_path, encoding="utf-8") as handle:
            content = handle.read()
        new_content = re.sub(r"version: \d+\.\d+\.\d+.*", f"version: {new_version}", content)
        new_content = re.sub(
            r"rheolwyr_\d+\.\d+\.\d+-1_all\.deb",
            f"rheolwyr_{new_version}-1_all.deb",
            new_content,
        )
        with open(guide_path, "w", encoding="utf-8") as handle:
            handle.write(new_content)
        print(f"Updated {guide_path} to version {new_version}")


def update_changelog(new_version):
    """Append a new unstable release entry to debian/changelog via dch."""
    os.environ["DEBFULLNAME"] = "Chuck Talk"
    os.environ["DEBEMAIL"] = "chuck@nordheim.online"
    subprocess.run(
        [
            "dch",
            "-v",
            f"{new_version}-1",
            "--distribution",
            "unstable",
            f"Release {new_version}: Auto-incremented official Linux release build",
        ],
        check=True,
        env=os.environ,
    )
    subprocess.run(["dch", "--release", ""], check=True, env=os.environ)
    print(f"Updated debian/changelog to version {new_version}-1")


def main():
    """Auto-increment the patch version across all Rheolwyr release metadata files."""
    current_version = get_current_version()
    if not current_version:
        print("Could not find current version in pyproject.toml", file=sys.stderr)
        sys.exit(1)

    print(f"Current version: {current_version}")
    new_version = increment_patch_version(current_version)
    print(f"New version: {new_version}")

    update_pyproject(new_version)
    update_readme(new_version)
    update_user_guide(new_version)
    update_changelog(new_version)


if __name__ == "__main__":
    main()
