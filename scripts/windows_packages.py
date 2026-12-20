#!/usr/bin/env python3
"""Install/update pinned Windows packages using winget, with Chocolatey fallback.

Usage:
    python scripts/windows_packages.py status [--only NAME ...]
    python scripts/windows_packages.py apply [--dry-run] [--only NAME ...]
    python scripts/windows_packages.py install ...   (alias for apply)

The manifest is windows/packages.toml. Each entry has `name`, `version`, and at
least one of `winget` (preferred) or `choco` (fallback). If the winget package
does not exist or winget fails to install it, the Chocolatey package is used.
"""

from __future__ import annotations

import argparse
import ctypes
import os
import re
import shutil
import subprocess
import sys
import tomllib
from dataclasses import dataclass
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parent.parent
MANIFEST_PATH = REPO_ROOT / "windows" / "packages.toml"


def eprint(*args: object) -> None:
    print(*args, file=sys.stderr)


def is_windows() -> bool:
    return os.name == "nt"


def require_windows() -> None:
    if not is_windows():
        eprint("error: windows_packages.py only runs on Windows.")
        raise SystemExit(2)


def is_admin() -> bool:
    if not is_windows():
        return False
    try:
        return bool(ctypes.windll.shell32.IsUserAnAdmin())
    except Exception:
        return False


def run_capture(cmd: list[str]) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        cmd,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        check=False,
    )


def version_key(version: str) -> list[int]:
    nums = [int(n) for n in re.findall(r"\d+", version)]
    while len(nums) < 6:
        nums.append(0)
    return nums


# ---------------------------------------------------------------------------
# Manifest


def load_packages() -> list[dict[str, Any]]:
    if not MANIFEST_PATH.is_file():
        raise FileNotFoundError(f"manifest not found: {MANIFEST_PATH}")
    data = tomllib.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    raw_entries = data.get("package", [])
    if not isinstance(raw_entries, list):
        raise ValueError("windows/packages.toml: `package` must be an array of tables")

    packages: list[dict[str, Any]] = []
    seen: set[str] = set()
    for index, entry in enumerate(raw_entries, 1):
        winget = entry.get("winget")
        choco = entry.get("choco")
        version = entry.get("version")
        name = entry.get("name") or winget or choco
        if not name:
            raise ValueError(f"package #{index}: missing name/winget/choco")
        if not isinstance(version, str) or not version:
            raise ValueError(f"package #{index} ({name}): `version` must be a quoted string")
        if not winget and not choco:
            raise ValueError(f"package #{index} ({name}): needs `winget` or `choco`")
        key = str(name).lower()
        if key in seen:
            raise ValueError(f"duplicate package name: {name}")
        seen.add(key)
        packages.append(
            {
                "name": str(name),
                "version": version,
                "winget": str(winget) if winget else None,
                "choco": str(choco) if choco else None,
            }
        )
    if not packages:
        raise ValueError(f"no [[package]] entries in {MANIFEST_PATH}")
    return packages


# ---------------------------------------------------------------------------
# Provider queries


_winget_exists_cache: dict[str, bool] = {}


def winget_available() -> bool:
    return shutil.which("winget") is not None


def choco_available() -> bool:
    return shutil.which("choco") is not None


def winget_installed_map(package_ids: list[str]) -> dict[str, list[str]]:
    result: dict[str, list[str]] = {pid: [] for pid in package_ids}
    if not package_ids or not winget_available():
        return result
    cp = run_capture(
        [
            "winget",
            "list",
            "--source",
            "winget",
            "--accept-source-agreements",
            "--disable-interactivity",
        ]
    )
    if cp.returncode != 0:
        return result
    lookup = {pid.lower(): pid for pid in package_ids}
    for line in cp.stdout.splitlines():
        tokens = line.split()
        for idx, token in enumerate(tokens):
            pid = lookup.get(token.lower())
            if pid is None:
                continue
            if idx + 1 < len(tokens):
                candidate = tokens[idx + 1]
                if candidate and not candidate.startswith("-"):
                    result[pid].append(candidate)
            break
    return result


def winget_package_exists(package_id: str) -> bool:
    if package_id in _winget_exists_cache:
        return _winget_exists_cache[package_id]
    cp = run_capture(
        [
            "winget",
            "show",
            "--id",
            package_id,
            "--exact",
            "--source",
            "winget",
            "--accept-source-agreements",
            "--disable-interactivity",
        ]
    )
    exists = cp.returncode == 0
    _winget_exists_cache[package_id] = exists
    return exists


def choco_installed_map(package_ids: list[str]) -> dict[str, str | None]:
    result: dict[str, str | None] = {pid: None for pid in package_ids}
    if not package_ids or not choco_available():
        return result
    cp = run_capture(["choco", "list", "--local-only", "--limit-output"])
    if cp.returncode != 0:
        return result
    lookup = {pid.lower(): pid for pid in package_ids}
    for line in cp.stdout.splitlines():
        if "|" not in line:
            continue
        name, version = line.rsplit("|", 1)
        pid = lookup.get(name.strip().lower())
        if pid is not None:
            result[pid] = version.strip()
    return result


# ---------------------------------------------------------------------------
# Planning


@dataclass
class Plan:
    package: dict[str, Any]
    provider: str | None
    installed: str | None
    state: str  # ok | missing | outdated | error
    action: str | None  # install | upgrade | downgrade
    command: list[str] | None
    note: str = ""


def build_command(provider: str, action: str, ident: str, version: str) -> list[str]:
    if provider == "winget":
        subcommand = "upgrade" if action == "upgrade" else "install"
        cmd = [
            "winget",
            subcommand,
            "--id",
            ident,
            "--exact",
            "--source",
            "winget",
            "--version",
            version,
            "--accept-package-agreements",
            "--accept-source-agreements",
            "--silent",
            "--disable-interactivity",
        ]
        if action == "downgrade":
            cmd.append("--force")
        return cmd
    if provider == "choco":
        if action == "install":
            return ["choco", "install", ident, f"--version={version}", "--yes", "--no-progress"]
        cmd = ["choco", "upgrade", ident, f"--version={version}", "--yes", "--no-progress"]
        if action == "downgrade":
            cmd.append("--allow-downgrade")
        return cmd
    raise ValueError(f"unknown provider: {provider}")


def build_plans(
    packages: list[dict[str, Any]],
    winget_ok: bool,
    choco_ok: bool,
) -> list[Plan]:
    winget_ids = [p["winget"] for p in packages if p["winget"]]
    choco_ids = [p["choco"] for p in packages if p["choco"]]
    winget_versions = winget_installed_map(winget_ids)
    choco_versions = choco_installed_map(choco_ids)

    plans: list[Plan] = []
    for pkg in packages:
        name = pkg["name"]
        pinned = pkg["version"]
        wid = pkg["winget"]
        cid = pkg["choco"]
        notes: list[str] = []

        provider: str | None = None
        installed_versions: list[str] = []

        # Already installed via winget?
        if wid and winget_ok and winget_versions.get(wid):
            provider = "winget"
            installed_versions = winget_versions[wid]

        # Otherwise already installed via Chocolatey?
        if provider is None and cid and choco_ok:
            cver = choco_versions.get(cid)
            if cver:
                provider = "choco"
                installed_versions = [cver]

        if provider is not None:
            if pinned in installed_versions:
                plans.append(
                    Plan(pkg, provider, ", ".join(installed_versions), "ok", None, None)
                )
                continue
            installed = installed_versions[0]
            action = "upgrade" if version_key(pinned) >= version_key(installed) else "downgrade"
            ident = wid if provider == "winget" else cid
            assert ident is not None
            cmd = build_command(provider, action, ident, pinned)
            plans.append(Plan(pkg, provider, ", ".join(installed_versions), "outdated", action, cmd))
            continue

        # Not installed: pick winget if the package exists there, else Chocolatey fallback.
        if wid and winget_ok and winget_package_exists(wid):
            provider = "winget"
            if cid and not choco_ok:
                notes.append("choco fallback unavailable")
        elif cid and choco_ok:
            provider = "choco"
            if wid and winget_ok:
                notes.append("winget package not found; chocolatey fallback")
            elif wid and not winget_ok:
                notes.append("winget unavailable; chocolatey fallback")
        else:
            if not winget_ok and not choco_ok:
                reason = "neither winget nor chocolatey found"
            elif wid and winget_ok and not cid:
                reason = f"winget package {wid!r} not found and no choco fallback configured"
            elif wid and winget_ok and cid and not choco_ok:
                reason = f"winget package {wid!r} not found and chocolatey is not installed"
            elif wid and not winget_ok and not cid:
                reason = "winget not found and no choco fallback configured"
            else:
                reason = "no available provider"
            plans.append(Plan(pkg, None, None, "error", None, None, reason))
            continue

        ident = wid if provider == "winget" else cid
        assert ident is not None
        cmd = build_command(provider, "install", ident, pinned)
        plans.append(Plan(pkg, provider, None, "missing", "install", cmd, "; ".join(notes)))

    return plans


def print_plan(plan: Plan, show_command: bool = False) -> None:
    pkg = plan.package
    installed = plan.installed or "-"
    provider = plan.provider or "-"
    line = (
        f"{plan.state.upper():<8} {pkg['name']:<26} {provider:<7} "
        f"installed={installed:<14} pinned={pkg['version']}"
    )
    if plan.note:
        line += f"  [{plan.note}]"
    print(line)
    if show_command and plan.command:
        print(f"         $ {' '.join(plan.command)}")


# ---------------------------------------------------------------------------
# Commands


def filter_packages(packages: list[dict[str, Any]], only: list[str] | None) -> list[dict[str, Any]]:
    if not only:
        return packages
    wanted = {name.lower() for name in only}
    selected = [
        p
        for p in packages
        if p["name"].lower() in wanted
        or (p["winget"] and p["winget"].lower() in wanted)
        or (p["choco"] and p["choco"].lower() in wanted)
    ]
    matched_keys = set()
    for p in selected:
        matched_keys.add(p["name"].lower())
        if p["winget"]:
            matched_keys.add(p["winget"].lower())
        if p["choco"]:
            matched_keys.add(p["choco"].lower())
    missing = sorted(wanted - matched_keys)
    if missing:
        eprint(f"error: unknown package(s): {', '.join(missing)}")
        raise SystemExit(2)
    return selected


def print_summary(plans: list[Plan]) -> None:
    for plan in plans:
        print_plan(plan)


def cmd_status(args: argparse.Namespace) -> int:
    require_windows()
    packages = filter_packages(load_packages(), args.only)
    plans = build_plans(packages, winget_available(), choco_available())
    print_summary(plans)
    problems = sum(1 for p in plans if p.state != "ok")
    print(f"\n{len(plans) - problems}/{len(plans)} package(s) at pinned version.")
    return 0 if problems == 0 else 1


def cmd_apply(args: argparse.Namespace) -> int:
    require_windows()
    packages = filter_packages(load_packages(), args.only)
    winget_ok = winget_available()
    choco_ok = choco_available()
    plans = build_plans(packages, winget_ok, choco_ok)

    for plan in plans:
        print_plan(plan, show_command=args.dry_run)

    errors = [p for p in plans if p.state == "error"]
    if errors:
        eprint("\nerror: cannot plan all packages; fix the issues above first.")
        return 1

    todo = [p for p in plans if p.action]
    if args.dry_run:
        print(f"\nDry-run: {len(todo)} package(s) would be changed; nothing was modified.")
        return 0
    if not todo:
        print("\nAll packages are already at their pinned versions.")
        return 0

    choco_todo = [p for p in todo if p.provider == "choco"]
    if choco_todo and not is_admin():
        eprint("\nerror: Chocolatey actions require an elevated terminal (Run as Administrator):")
        for p in choco_todo:
            eprint(f"  - {p.package['name']} ({p.package['choco']})")
        return 1

    failures = 0
    for plan in todo:
        pkg = plan.package
        pinned = pkg["version"]
        cid = pkg["choco"]
        assert plan.command is not None
        print(f"\n==> [{plan.action}] {pkg['name']} {plan.installed or 'not installed'} -> {pinned} ({plan.provider})")
        print(f"    $ {' '.join(plan.command)}")
        cp = subprocess.run(plan.command, check=False)
        if cp.returncode == 0:
            continue

        # winget failed: use Chocolatey fallback when configured.
        if plan.provider == "winget" and cid and choco_ok:
            if not is_admin():
                eprint(
                    f"error: winget failed for {pkg['name']} and the chocolatey fallback "
                    "requires an elevated terminal."
                )
                failures += 1
                continue
            fallback = build_command("choco", plan.action or "install", cid, pinned)
            print(f"    winget failed; falling back to chocolatey:")
            print(f"    $ {' '.join(fallback)}")
            cp2 = subprocess.run(fallback, check=False)
            if cp2.returncode == 0:
                continue
            eprint(f"error: chocolatey fallback also failed for {pkg['name']}.")
        else:
            eprint(f"error: command failed for {pkg['name']} (exit {cp.returncode}).")
        failures += 1

    # Verify final state.
    print("\n--- final status ---")
    final_plans = build_plans(packages, winget_ok, choco_ok)
    print_summary(final_plans)
    problems = sum(1 for p in final_plans if p.state != "ok")
    if problems:
        eprint(f"\n{problems} package(s) are not at the pinned version.")
        return 1
    if failures:
        return 1
    print("\nAll packages are at their pinned versions.")
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description="Pinned Windows packages via winget + Chocolatey fallback")
    sub = parser.add_subparsers(dest="command", required=True)

    p_status = sub.add_parser("status", help="show whether packages match the pinned versions")
    p_status.add_argument("--only", nargs="+", metavar="NAME", help="limit to specific package names or IDs")
    p_status.set_defaults(func=cmd_status)

    for name in ("apply", "install", "sync"):
        p_apply = sub.add_parser(name, help="install/update packages to the pinned versions")
        p_apply.add_argument("--dry-run", action="store_true", help="show planned commands without running them")
        p_apply.add_argument("--only", nargs="+", metavar="NAME", help="limit to specific package names or IDs")
        p_apply.set_defaults(func=cmd_apply)

    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    try:
        return int(args.func(args))
    except Exception as exc:  # noqa: BLE001
        eprint(f"error: {exc}")
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
