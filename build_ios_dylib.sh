#!/usr/bin/env bash
set -euo pipefail

PIKA_SRC="${1:?usage: build_ios_dylib.sh <Pikafish-source-dir> <output-dir>}"
OUT_DIR="${2:?usage: build_ios_dylib.sh <Pikafish-source-dir> <output-dir>}"
ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="$PIKA_SRC/src"
mkdir -p "$OUT_DIR"
OUT_DIR="$(cd "$OUT_DIR" && pwd)"

[[ -d "$SRC" ]] || { echo "Pikafish src directory not found: $SRC" >&2; exit 2; }
[[ -f "$ROOT/ASXPikafishBridge.mm" ]] || { echo "Bridge source missing" >&2; exit 2; }

# Rename upstream main so the UCI engine can be hosted on a worker thread.
python3 - "$SRC/main.cpp" <<'PY'
from pathlib import Path
import re, sys
p = Path(sys.argv[1])
s = p.read_text()
s2, n = re.subn(r'\bint\s+main\s*\(\s*int\s+argc\s*,\s*char\s*\*\s*argv\s*\[\s*\]\s*\)(?=\s*\{)',
                'int pikafish_engine_main(int argc, char* argv[])', s)
if n != 1:
    raise SystemExit(f"expected one upstream main() definition, found {n}")
p.write_text(s2)
PY

SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
CXX="$(xcrun --sdk iphoneos --find clang++)"
COMMON="-target arm64-apple-ios15.0 -isysroot $SDK -O3 -fPIC -std=c++17 -stdlib=libc++"
LINK="-target arm64-apple-ios15.0 -isysroot $SDK -stdlib=libc++"

make -C "$SRC" net
make -C "$SRC" -j"$(sysctl -n hw.logicalcpu)" build \
  ARCH=apple-silicon dotprod=no COMP=clang optimize=no \
  CXX="$CXX" ENV_CXXFLAGS="$COMMON" ENV_LDFLAGS="$LINK"

OBJECTS=()
for obj in "$SRC"/*.o; do
  [[ -f "$obj" ]] || continue
  OBJECTS+=("$obj")
done
[[ ${#OBJECTS[@]} -gt 0 ]] || { echo "No Pikafish object files produced" >&2; exit 3; }

xcrun --sdk iphoneos libtool -static -o "$OUT_DIR/libPikafishEngine.a" "${OBJECTS[@]}"
"$CXX" -target arm64-apple-ios15.0 -isysroot "$SDK" -std=c++17 -stdlib=libc++ \
  -fobjc-arc -fPIC -O2 -c "$ROOT/ASXPikafishBridge.mm" -o "$OUT_DIR/ASXPikafishBridge.o"

"$CXX" -dynamiclib -target arm64-apple-ios15.0 -isysroot "$SDK" \
  -stdlib=libc++ -framework Foundation -pthread \
  -Wl,-install_name,@rpath/libASXPikafish.dylib \
  "$OUT_DIR/ASXPikafishBridge.o" -Wl,-force_load,"$OUT_DIR/libPikafishEngine.a" \
  -o "$OUT_DIR/libASXPikafish.dylib"

NET="$(find "$SRC" -maxdepth 1 -type f -name '*.nnue' | head -n 1)"
[[ -n "$NET" && -s "$NET" ]] || { echo "Pikafish NNUE network not found" >&2; exit 4; }
cp "$NET" "$OUT_DIR/pikafish.nnue"
cp "$PIKA_SRC/Copying.txt" "$OUT_DIR/Pikafish-Copying.txt"
cp "$PIKA_SRC/AUTHORS" "$OUT_DIR/Pikafish-AUTHORS.txt"
rm -f "$OUT_DIR/libPikafishEngine.a" "$OUT_DIR/ASXPikafishBridge.o"

file "$OUT_DIR/libASXPikafish.dylib"
xcrun --sdk iphoneos lipo -info "$OUT_DIR/libASXPikafish.dylib"
xcrun --sdk iphoneos nm -gU "$OUT_DIR/libASXPikafish.dylib" | grep -q "_OBJC_CLASS_\$_ASXPikafishBridge"
[[ -s "$OUT_DIR/pikafish.nnue" ]]
echo "Built standalone iOS dylib package at: $OUT_DIR"
