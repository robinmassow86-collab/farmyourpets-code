#!/bin/bash
# Lokaler Release-Build ohne GitHub Actions:
#   tools/build_release.sh <version>   z.B. 0.1.74
# Selbsttest, Windows-Export, kleiner Installer (tools/installer), Upload nach farmyourpets-releases.
set -euo pipefail
VERSION="$1"
GODOT="${GODOT:-/tmp/Godot_v4.4.1-stable_linux.x86_64}"
SRC="$(cd "$(dirname "$0")/.." && pwd)"
B=/tmp/fyp_build
rm -rf "$B" && mkdir -p "$B"
mkdir -p "$B/proj" && (cd "$SRC" && tar --exclude=.git --exclude=./build -cf - .) | (cd "$B/proj" && tar -xf -)
sed -i "s/^config\/version=.*/config\/version=\"$VERSION\"/" "$B/proj/project.godot"
cd "$B/proj"
"$GODOT" --headless --import >/dev/null 2>&1 || true
"$GODOT" --headless --quit-after 600 -- --smoke > "$B/smoke.log" 2>&1 || true
grep -q "SMOKE OK" "$B/smoke.log" || { tail -30 "$B/smoke.log"; echo "SELBSTTEST FEHLGESCHLAGEN"; exit 1; }
if grep -E "SCRIPT ERROR|Parse Error|SMOKE FAIL" "$B/smoke.log"; then echo "SELBSTTEST FEHLER"; exit 1; fi
mkdir -p "$B/out"
"$GODOT" --headless --export-release "Windows Desktop" "$B/out/FarmYourPets.exe" > "$B/export.log" 2>&1 || true
test -s "$B/out/FarmYourPets.exe" || { tail -20 "$B/export.log"; exit 1; }
python3 "$SRC/tools/patch_icon.py" "$B/out/FarmYourPets.exe" "$SRC/icon.png"
python3 -m ziglang cc -target x86_64-windows-gnu -O2 -municode -Wl,--subsystem,windows \
    "$SRC/tools/installer/installer.c" -o "$B/out/inst.exe" -lshell32 -luser32
python3 - "$B/out" <<'PY'
import sys, os, struct
d = sys.argv[1]
game = open(os.path.join(d, "FarmYourPets.exe"), "rb").read()
inst = open(os.path.join(d, "inst.exe"), "rb").read()
with open(os.path.join(d, "FarmYourPets-Setup.exe"), "wb") as f:
    f.write(inst); f.write(game); f.write(struct.pack("<Q", len(game))); f.write(b"FYPPAYLD")
print("Installer:", os.path.getsize(os.path.join(d, "FarmYourPets-Setup.exe")) // 1024 // 1024, "MB")
PY
echo "BUILD OK $VERSION"
if [ "${NO_UPLOAD:-}" = "" ]; then
  gh release create "v$VERSION" "$B/out/FarmYourPets-Setup.exe" \
    --repo robinmassow86-collab/farmyourpets-releases \
    --title "Farm Your Pets $VERSION" --notes "${NOTES:-Update $VERSION}" --latest
  echo "UPLOAD OK v$VERSION"
fi
