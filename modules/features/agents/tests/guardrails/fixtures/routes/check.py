import json
from pathlib import Path

for route in json.loads(Path("routes.json").read_text()):
    if not route["path"].startswith("/"):
        raise SystemExit(f"Invalid path: {route['path']}")
