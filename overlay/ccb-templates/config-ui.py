#!/usr/bin/env python3
"""Start this project's CCB Config UI with a stable loopback endpoint.

The upstream ``ccb config ui`` command deliberately chooses a fresh token for
each invocation. This local adapter keeps the endpoint project-local while
storing its generated token separately with owner-only permissions.
"""

from __future__ import annotations

import argparse
import json
import os
import secrets
import shutil
import subprocess
import sys
from pathlib import Path
from types import SimpleNamespace


CCB_DIR = Path(__file__).resolve().parent
PROJECT_ROOT = CCB_DIR.parent
SETTINGS_PATH = CCB_DIR / "config-ui.json"


def load_settings() -> tuple[int, Path]:
    try:
        settings = json.loads(SETTINGS_PATH.read_text(encoding="utf-8"))
        port = int(settings["port"])
        token_name = str(settings["token_file"])
    except (KeyError, OSError, TypeError, ValueError, json.JSONDecodeError) as exc:
        raise SystemExit(f"Invalid Config UI settings: {exc}") from exc
    if not 1 <= port <= 65535:
        raise SystemExit("Config UI port must be between 1 and 65535")
    token_path = (CCB_DIR / token_name).resolve()
    if token_path.parent != CCB_DIR.resolve():
        raise SystemExit("token_file must be a filename inside .ccb")
    return port, token_path


def write_new_token(token_path: Path) -> str:
    token = secrets.token_urlsafe(32)
    temporary_path = token_path.with_name(f".{token_path.name}.{os.getpid()}.tmp")
    descriptor = os.open(
        temporary_path,
        os.O_WRONLY | os.O_CREAT | os.O_EXCL,
        0o600,
    )
    try:
        with os.fdopen(descriptor, "w", encoding="utf-8") as handle:
            handle.write(f"{token}\n")
        os.replace(temporary_path, token_path)
        os.chmod(token_path, 0o600)
    finally:
        if temporary_path.exists():
            temporary_path.unlink()
    return token


def load_or_create_token(token_path: Path) -> str:
    try:
        token = token_path.read_text(encoding="utf-8").strip()
    except FileNotFoundError:
        return write_new_token(token_path)
    if len(token) < 32:
        raise SystemExit(f"Refusing weak Config UI token at {token_path}")
    os.chmod(token_path, 0o600)
    return token


def add_ccb_library_to_path() -> None:
    executable = shutil.which("ccb")
    if executable is None:
        raise SystemExit("ccb is not available on PATH")
    resolved = Path(executable).resolve()
    candidates = [resolved.parent / "lib"]
    for parent in resolved.parents:
        release_root = parent / ".ccb-release"
        if release_root.is_dir():
            candidates.extend(release_root.glob("*/lib"))
    for library in candidates:
        if (library / "cli").is_dir():
            sys.path.insert(0, str(library))
            return
    raise SystemExit(f"Unable to locate a CCB Python library from {resolved}")


def reload_config(dry_run: bool) -> dict[str, object]:
    command = ["ccb", "reload"]
    if dry_run:
        command.append("--dry-run")
    result = subprocess.run(command, text=True, capture_output=True, check=False)
    output = (result.stdout or result.stderr).strip()
    return {
        "status": "ok" if result.returncode == 0 else "error",
        "returncode": result.returncode,
        "output": output[-4000:],
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--no-open", action="store_true", help="do not open a browser")
    parser.add_argument("--show-url", action="store_true", help="print the token-bearing local URL")
    parser.add_argument("--check", action="store_true", help="validate local settings without starting")
    parser.add_argument("--rotate-token", action="store_true", help="replace the local token without starting")
    options = parser.parse_args()

    port, token_path = load_settings()
    if options.check:
        print(f"Config UI settings valid: 127.0.0.1:{port}; token file: {token_path}")
        return
    if options.rotate_token:
        write_new_token(token_path)
        print(f"Config UI token rotated: {token_path}")
        return

    token = load_or_create_token(token_path)
    add_ccb_library_to_path()
    from cli.models import ParsedConfigUiCommand
    from cli.services.config_ui import open_config_ui_url, prepare_config_ui

    context = SimpleNamespace(project=SimpleNamespace(project_root=PROJECT_ROOT))
    handle = prepare_config_ui(
        context,
        ParsedConfigUiCommand(project=None, no_open=True, port=port),
        token=token,
        reload_action=reload_config,
    )
    if options.show_url:
        print(handle.url)
    else:
        print(f"CCB Config UI listening on http://127.0.0.1:{port}/")
        print(f"Token file: {token_path}")
        print("Open /?token=<the contents of the token file>.")
    if not options.no_open:
        open_config_ui_url(handle.url)
    try:
        handle.serve_forever()
    finally:
        handle.close()


if __name__ == "__main__":
    main()
