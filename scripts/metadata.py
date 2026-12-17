# =========================
# Dependencies
# =========================

from pathlib import Path
import sys
import yaml

# =========================
# Code
# =========================

if len(sys.argv) != 2:
    sys.exit(f"Usage: {Path(sys.argv[0]).name} <metadata.yaml>")

with Path(sys.argv[1]).open(encoding="utf-8") as source:
    metadata = yaml.safe_load(source)

title = metadata.get("title") if isinstance(metadata, dict) else None
if not isinstance(title, str) or not title.strip() or any(
    character in title for character in "/\r\n\0"
):
    sys.exit("The title must be a non-empty PDF filename without slashes or line breaks.")

print(title.strip().translate(str.maketrans(" -", "__")) + ".pdf")

# -------------------------