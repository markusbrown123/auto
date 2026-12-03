#!/bin/sh
# One-time set-up of the Character Builder's tools on a fresh machine. Nothing here is paid and nothing is committed:
# the add-on and the asset packs live in Blender's user folder, outside the repository.
#   tools/charbuilder/setup.sh [download dir]
# Needs: Blender 4.2+ (BLENDER=...), curl, unzip, python3 with pip. About 800 MB of downloads.
set -e
BLENDER="${BLENDER:-/opt/blender/blender-4.2.9-linux-x64/blender}"
DL="${1:-${TMPDIR:-/tmp}/charbuilder_dl}"
mkdir -p "$DL"
# 1. MPFB 2 (MakeHuman for Blender; GPL-3 code, CC0 base mesh, targets and rigs). Pick the current file from
#    https://extensions.blender.org/add-ons/mpfb/ if this version has been replaced.
MPFB_URL="${MPFB_URL:-https://extensions.blender.org/download/sha256:c075b3e9b94b8e5556a5f03f4653602d02ea306de08126e8f55ed6dee28a2dad/add-on-mpfb-v2.0.18.zip?repository=%2Fapi%2Fv1%2Fextensions%2F&blender_version_min=4.2.0}"
[ -f "$DL/mpfb.zip" ] || curl -fL -o "$DL/mpfb.zip" "$MPFB_URL"
"$BLENDER" -b --command extension install-file -r user_default --enable "$DL/mpfb.zip"
# 2. MakeHuman Community asset packs. Only the CC0 ones (and the CC0 face-unit and viseme targets); hair02/hair03 are
#    CC-BY and are deliberately not fetched. See art/characters/SOURCES.md.
VER=$("$BLENDER" --version | head -n 1 | sed 's/Blender \([0-9]*\.[0-9]*\).*/\1/')
DATA="$HOME/.config/blender/$VER/extensions/.user/user_default/mpfb/data"
mkdir -p "$DATA"
for p in makehuman_system_assets/makehuman_system_assets_cc0 skins01/skins01_cc0 skins02/skins02_cc0 bodyparts05/bodyparts05_cc0 \
         eyebrows01/eyebrows01_cc0 eyelashes01/eyelashes01_cc0 cheek01/cheek01_cc0 nose01/nose01_cc0 hair01/hair01_cc0 \
         faceunits01/faceunits01 visemes01/visemes01 visemes02/visemes02; do
	f="$DL/$(basename "$p").zip"
	[ -f "$f" ] || curl -fL -o "$f" "https://files.makehumancommunity.org/asset_packs/$p.zip"
	unzip -qo "$f" -d "$DATA"
done
# 3. Python: Pillow inside Blender (texture baking), PocketSphinx for lip sync (BSD)
PY=$(ls "$(dirname "$BLENDER")"/*/python/bin/python3* | head -n 1)
"$PY" -m ensurepip >/dev/null 2>&1 || true
"$PY" -m pip install -q pillow
python3 -m pip install -q pocketsphinx numpy
echo "Character Builder tools ready. Try: tools/charbuilder/build.sh orren 40"
