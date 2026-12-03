#!/bin/sh
# Builds one character end to end: Blender build, Godot import settings, import.
#   tools/charbuilder/build.sh <name> [variant] [extra build_character.py args, e.g. --notex --size 1024]
#   TIER=hero|phone|low tools/charbuilder/build.sh orren 40      (texture tier written to the .import files; default hero)
cd "$(dirname "$0")/../.." || exit 1
BLENDER="${BLENDER:-/opt/blender/blender-4.2.9-linux-x64/blender}"
NAME="$1"; shift
VAR=""
case "$1" in --*|"") ;; *) VAR="$1"; shift ;; esac
"$BLENDER" -b --python tools/charbuilder/build_character.py -- --spec "art/characters/$NAME/$NAME.json" ${VAR:+--variant "$VAR"} "$@" 2>&1 \
	| grep -E "charbuilder\]|Traceback|Error|File \"" | grep -v "INFO"
tools/check.sh >/dev/null 2>&1          # first import writes the .import files at the project default (1024)
python3 tools/charbuilder/import_settings.py --tier "${TIER:-hero}"
tools/check.sh >/dev/null 2>&1          # second import applies the tier
