#!/usr/bin/env python3
"""Verify the locally built KF6 conda channel.

Checks that every package listed in build-order.txt is present for one
platform and that the Qt pin and glibc floor survived packaging.
"""
import argparse
import json
import platform
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
QT_PIN = "qt6-main 6.12.1"
GLIBC_PIN = "__glibc >=2.28"


def default_platform() -> str:
    machine = platform.machine().lower()
    if machine in {"aarch64", "arm64"}:
        return "linux-aarch64"
    return "linux-64"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--platform",
        default=default_platform(),
        help="channel subdir to verify (default: current machine, e.g. linux-64)",
    )
    args = parser.parse_args()

    repodata_path = ROOT / "channel" / args.platform / "repodata.json"
    if not repodata_path.exists():
        print(
            f"missing {repodata_path}; run `conda index channel` first",
            file=sys.stderr,
        )
        return 1

    expected = [
        line.strip()
        for line in (ROOT / "build-order.txt").read_text().splitlines()
        if line.strip()
    ]
    packages = json.loads(repodata_path.read_text())["packages.conda"]
    names = {info["name"] for info in packages.values()}

    missing = sorted(set(expected) - names)
    if missing:
        print(
            f"{args.platform}: missing packages: {', '.join(missing)}",
            file=sys.stderr,
        )
        return 1

    for filename, info in sorted(packages.items()):
        depends = info.get("depends", [])
        if not any(dep.startswith(GLIBC_PIN) for dep in depends):
            print(
                f"{args.platform}/{filename}: no {GLIBC_PIN} dependency: {depends}",
                file=sys.stderr,
            )
            return 1
        if not any(dep.startswith(QT_PIN) for dep in depends):
            print(
                f"{args.platform}/{filename}: no {QT_PIN} dependency: {depends}",
                file=sys.stderr,
            )
            return 1

    print(f"{args.platform}: verified {len(packages)} packages from {repodata_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
