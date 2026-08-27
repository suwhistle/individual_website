#!/usr/bin/env python3
import argparse
import json
import os
import secrets
import time


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", required=True)
    parser.add_argument("--website-cwd", required=True)
    args = parser.parse_args()

    path = os.path.expanduser(args.config)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if os.path.exists(path):
        with open(path, "r", encoding="utf-8") as file:
            config = json.load(file)
    else:
        config = {
            "schemaVersion": 1,
            "apps": [],
            "hidden": [],
            "pinned": [],
            "promoted": [],
            "watchedKeywords": [],
            "uiTheme": "ops",
        }

    apps = config.setdefault("apps", [])
    app = next((item for item in apps if item.get("name") == "个人网站"), None)
    if app is None:
        app = {"id": secrets.token_hex(4), "createdAt": int(time.time())}
        apps.append(app)

    app.update({
        "name": "个人网站",
        "command": ("/mnt/c/Windows/System32/schtasks.exe /Run /TN "
                    "LocalOps-IndividualWebsite"),
        "cwd": args.website_cwd,
        "port": 4174,
        "emoji": None,
        "glyph": "user",
        "icon": app.get("icon"),
        "favicon": app.get("favicon"),
        "kind": "service",
        "lastPid": None,
        "lastPgid": None,
        "runToken": None,
        "attached": False,
        "lastExit": None,
    })

    temporary = path + ".tmp"
    with open(temporary, "w", encoding="utf-8") as file:
        json.dump(config, file, ensure_ascii=False, indent=2)
        file.write("\n")
    os.replace(temporary, path)
    os.chmod(path, 0o600)


if __name__ == "__main__":
    main()
