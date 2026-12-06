#!/bin/sh
# Rebuilds the Terrain3D GDExtension libraries from source, pinned to a commit. Needs: git, python3, scons
# (pip install scons), g++ (linux) and mingw-w64 (apt install mingw-w64) for the Windows DLL.
# iOS: run on a Mac with Xcode:  scons platform=ios target=template_release  (and template_debug); unsigned.
# Usage: ./build_terrain3d.sh [work-dir]   (default /tmp/terrain3d_build); results go to addons/terrain_3d/bin
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
W="${1:-/tmp/terrain3d_build}"
COMMIT=69699ff                                       # Terrain3D (Nov 2026), compatibility_minimum Godot 4.6
CPP=507ed9d840c01a3c5b2a39af8bb4000bfac30bf5         # godot-cpp submodule commit that Terrain3D pins
[ -d "$W/terrain3d/.git" ] || git clone https://github.com/TokisanGames/Terrain3D.git "$W/terrain3d"
cd "$W/terrain3d" && git checkout -q $COMMIT
if [ ! -f godot-cpp/SConstruct ]; then
  rm -rf godot-cpp && git clone https://github.com/godotengine/godot-cpp.git godot-cpp
  (cd godot-cpp && git checkout -q $CPP)
fi
scons platform=linux target=template_debug -j4
scons platform=linux target=template_release -j4
scons platform=windows target=template_release use_mingw=yes arch=x86_64 -j4 || echo "windows build skipped"
mkdir -p "$HERE/addons/terrain_3d/bin"
cp project/addons/terrain_3d/bin/* "$HERE/addons/terrain_3d/bin/"
# the addon itself (scripts, icons, brushes, gdextension), licence included
rsync -a --exclude bin --exclude csharp project/addons/terrain_3d/ "$HERE/addons/terrain_3d/"
cp LICENSE.txt "$HERE/addons/terrain_3d/LICENSE.txt"
