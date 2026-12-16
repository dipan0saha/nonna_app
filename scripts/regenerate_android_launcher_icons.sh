#!/usr/bin/env bash
# Regenerate launcher mipmaps; square = full F tile, round = circular F tile (neo_tools-style XML).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

dart run flutter_launcher_icons

ADAPTIVE_DIR="android/app/src/main/res/mipmap-anydpi-v26"
cat >"$ADAPTIVE_DIR/ic_launcher.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
EOF

cat >"$ADAPTIVE_DIR/ic_launcher_round.xml" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground_round" />
</adaptive-icon>
EOF

python3 <<'PY'
from pathlib import Path
from PIL import Image

root = Path("android/app/src/main/res")
round_src = Path("assets/brand/app_launcher_icon_round.png")
legacy_round = Image.open(round_src).convert("RGBA")
densities = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}
for folder, px in densities.items():
    out_dir = root / folder
    out_dir.mkdir(parents=True, exist_ok=True)
    legacy_round.resize((px, px), Image.Resampling.LANCZOS).save(
        out_dir / "ic_launcher_round.png"
    )

fg = Image.open(round_src).convert("RGBA")
for folder, px in {
    "drawable-mdpi": 108,
    "drawable-hdpi": 162,
    "drawable-xhdpi": 216,
    "drawable-xxhdpi": 324,
    "drawable-xxxhdpi": 432,
}.items():
    out_dir = root / folder
    out_dir.mkdir(parents=True, exist_ok=True)
    fg.resize((px, px), Image.Resampling.LANCZOS).save(
        out_dir / "ic_launcher_foreground_round.png"
    )
PY

echo "✅ Android square + round launcher icons updated"
