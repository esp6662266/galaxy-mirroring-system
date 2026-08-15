#!/bin/zsh

set -euo pipefail

SCRIPT_DIR=${0:A:h}
PROJECT_DIR=${SCRIPT_DIR:h}
BUILD_DIR="$PROJECT_DIR/build"
DOWNLOAD_DIR="$BUILD_DIR/downloads"
EXTRACT_DIR="$BUILD_DIR/extracted"
PAYLOAD_DIR="$BUILD_DIR/payload"
SCRIPTS_DIR="$BUILD_DIR/scripts"
APP_DIR="$PAYLOAD_DIR/Applications/Scrcpy Mirror Modes.app"
INSTALL_ROOT="$PAYLOAD_DIR/Library/Application Support/Galaxy Mirror"
OUTPUT="$BUILD_DIR/Galaxy-Mirroring-System-Installer-1.0.0.pkg"

SCRCPY_VERSION="4.1"
ARM_ARCHIVE="scrcpy-macos-aarch64-v${SCRCPY_VERSION}.tar.gz"
INTEL_ARCHIVE="scrcpy-macos-x86_64-v${SCRCPY_VERSION}.tar.gz"
ARM_SHA256="20fd47c9014dd5e0fa77091f3cb7adbda8445a360c4584aeaa0150b5b3988ff3"
INTEL_SHA256="ee2a7223bc8dbdc4f482db1134bcf441178dafb833492b71ca4c22090c58ce72"
RELEASE_BASE="https://github.com/Genymobile/scrcpy/releases/download/v${SCRCPY_VERSION}"

for tool in curl tar xcrun lipo codesign pkgbuild; do
  command -v "$tool" >/dev/null || { print -u2 "필수 도구가 없습니다: $tool"; exit 1; }
done

/bin/rm -rf "$BUILD_DIR"
/bin/mkdir -p "$DOWNLOAD_DIR" "$EXTRACT_DIR" "$SCRIPTS_DIR" \
  "$APP_DIR/Contents/MacOS" "$INSTALL_ROOT/runtime/arm64" \
  "$INSTALL_ROOT/runtime/x86_64" "$INSTALL_ROOT/templates"

/usr/bin/curl -fL "$RELEASE_BASE/$ARM_ARCHIVE" -o "$DOWNLOAD_DIR/$ARM_ARCHIVE"
/usr/bin/curl -fL "$RELEASE_BASE/$INTEL_ARCHIVE" -o "$DOWNLOAD_DIR/$INTEL_ARCHIVE"

print "$ARM_SHA256  $DOWNLOAD_DIR/$ARM_ARCHIVE" | /usr/bin/shasum -a 256 -c -
print "$INTEL_SHA256  $DOWNLOAD_DIR/$INTEL_ARCHIVE" | /usr/bin/shasum -a 256 -c -

/usr/bin/tar -xzf "$DOWNLOAD_DIR/$ARM_ARCHIVE" -C "$EXTRACT_DIR"
/usr/bin/tar -xzf "$DOWNLOAD_DIR/$INTEL_ARCHIVE" -C "$EXTRACT_DIR"

ARM_RUNTIME="$EXTRACT_DIR/scrcpy-macos-aarch64-v${SCRCPY_VERSION}"
INTEL_RUNTIME="$EXTRACT_DIR/scrcpy-macos-x86_64-v${SCRCPY_VERSION}"

/usr/bin/ditto --norsrc --noextattr "$ARM_RUNTIME" "$INSTALL_ROOT/runtime/arm64"
/usr/bin/ditto --norsrc --noextattr "$INTEL_RUNTIME" "$INSTALL_ROOT/runtime/x86_64"

/usr/bin/xcrun swiftc -O -target arm64-apple-macos13.0 \
  "$PROJECT_DIR/Sources/ScrcpyModeMenu.swift" -o "$BUILD_DIR/ScrcpyModeMenu-arm64"
/usr/bin/xcrun swiftc -O -target x86_64-apple-macos13.0 \
  "$PROJECT_DIR/Sources/ScrcpyModeMenu.swift" -o "$BUILD_DIR/ScrcpyModeMenu-x86_64"
/usr/bin/lipo -create "$BUILD_DIR/ScrcpyModeMenu-arm64" "$BUILD_DIR/ScrcpyModeMenu-x86_64" \
  -output "$APP_DIR/Contents/MacOS/ScrcpyModeMenu"

/bin/cp "$SCRIPT_DIR/Info.plist" "$APP_DIR/Contents/Info.plist"
/usr/bin/codesign --force --deep --sign - "$APP_DIR"

/bin/cp "$PROJECT_DIR/Sources/scrcpy-auto.sh" "$INSTALL_ROOT/templates/scrcpy-auto.sh"
/bin/cp "$SCRIPT_DIR/com.kimbumjoo.scrcpy-auto.plist.in" "$INSTALL_ROOT/templates/"
/bin/cp "$SCRIPT_DIR/com.kimbumjoo.scrcpy-mode-menu.plist.in" "$INSTALL_ROOT/templates/"
/bin/cp "$SCRIPT_DIR/postinstall" "$SCRIPTS_DIR/postinstall"
/bin/chmod 755 "$INSTALL_ROOT/templates/scrcpy-auto.sh" "$SCRIPTS_DIR/postinstall"

COPYFILE_DISABLE=1 /usr/bin/pkgbuild \
  --root "$PAYLOAD_DIR" \
  --scripts "$SCRIPTS_DIR" \
  --identifier com.kimbumjoo.galaxy-mirror-system \
  --version 1.0.0 \
  --install-location / \
  "$OUTPUT"

/usr/bin/shasum -a 256 "$OUTPUT"
print "완료: $OUTPUT"
