"""One-shot codemod: replace hardcoded UI colors in lib/ with AppColors tokens.

Run from the repo root: python tools/tokenize_colors.py
"""

import re
from pathlib import Path

LIB = Path(__file__).resolve().parent.parent / "lib"
SKIP = {LIB / "core" / "constants" / "app_colors.dart"}

RULES = [
    (
        re.compile(r"(?:const\s+)?Color\.fromRGBO\(\s*255,\s*220,\s*120,\s*0\.0[678],?\s*\)"),
        "AppColors.warmBorder",
    ),
    (re.compile(r"(?:const\s+)?Color\(0xFFFF5050\)"), "AppColors.dangerRed"),
    (re.compile(r"(?:const\s+)?Color\(0xFFFF6666\)"), "AppColors.dangerRed"),
    (re.compile(r"(?:const\s+)?Color\(0xFF4ADE80\)"), "AppColors.successGreen"),
]

changed = []
for path in sorted(LIB.rglob("*.dart")):
    if path in SKIP:
        continue
    text = path.read_text(encoding="utf-8")
    original = text
    for pattern, replacement in RULES:
        text = pattern.sub(replacement, text)
    if text != original:
        path.write_text(text, encoding="utf-8", newline="")
        changed.append(str(path.relative_to(LIB)))

print(f"updated {len(changed)} files")
for name in changed:
    print(f"  {name}")
