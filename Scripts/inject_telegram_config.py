#!/usr/bin/env python3
"""Inject Telegram API credentials into a built .app without printing them."""
import os
import plistlib
import sys
from pathlib import Path


def main() -> int:
    if len(sys.argv) != 2:
        print("Usage: inject_telegram_config.py path/to/HelloApp.app", file=sys.stderr)
        return 2

    app_path = Path(sys.argv[1])
    if not app_path.is_dir():
        print("The built HelloApp.app directory was not found.", file=sys.stderr)
        return 2

    api_id = os.environ.get("TELEGRAM_API_ID", "").strip()
    api_hash = os.environ.get("TELEGRAM_API_HASH", "").strip()
    if not api_id.isdigit() or not api_hash:
        print(
            "Missing or invalid Telegram API credentials. Set TELEGRAM_API_ID and "
            "TELEGRAM_API_HASH in the GitHub Actions secrets; values were not displayed.",
            file=sys.stderr,
        )
        return 2

    config_path = app_path / "TelegramConfig.plist"
    with config_path.open("wb") as config_file:
        plistlib.dump({"api_id": int(api_id), "api_hash": api_hash}, config_file)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
