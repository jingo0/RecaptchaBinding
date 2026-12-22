#!/usr/bin/env bash
# Builds RecaptchaWrapper.xcframework and generates the .NET bindings.
# Prerequisite (once): sudo /usr/local/share/dotnet/dotnet workload install ios

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
WRAPPER_DIR="$SCRIPT_DIR/RecaptchaWrapper"
BUILD_DIR="$SCRIPT_DIR/.build"
OUTPUT_XCF="$SCRIPT_DIR/RecaptchaWrapper.xcframework"
# Override with DOTNET=/path/to/dotnet; defaults to dotnet on PATH, then the macOS install path.
DOTNET="${DOTNET:-$(command -v dotnet || echo /usr/local/share/dotnet/dotnet)}"

# Each archive gets its own DerivedData dir — sharing one causes the second
# archive pass to overwrite the first's swiftmodule intermediates.
DEVICE_DD="$BUILD_DIR/derived/ios-device"
SIMULATOR_DD="$BUILD_DIR/derived/ios-simulator"

echo "==> Cleaning previous artifacts"
rm -rf "$BUILD_DIR" "$OUTPUT_XCF"
mkdir -p "$BUILD_DIR/archives"

echo "==> Resolving Swift packages"
cd "$WRAPPER_DIR"
swift package resolve

echo "==> Archiving for iOS device"
xcodebuild archive \
  -scheme RecaptchaWrapper \
  -destination "generic/platform=iOS" \
  -archivePath "$BUILD_DIR/archives/ios-device.xcarchive" \
  -derivedDataPath "$DEVICE_DD" \
  BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
  SKIP_INSTALL=NO \
  INSTALL_PATH="/Library/Frameworks" \
  -quiet

# xcodebuild doesn't copy the swiftmodule into the archive bundle — do it manually.
DEVICE_FW="$BUILD_DIR/archives/ios-device.xcarchive/Products/Library/Frameworks/RecaptchaWrapper.framework"
DEVICE_SWIFTMODULE="$DEVICE_DD/Build/Intermediates.noindex/ArchiveIntermediates/RecaptchaWrapper/BuildProductsPath/Release-iphoneos/RecaptchaWrapper.swiftmodule"
if [ -d "$DEVICE_SWIFTMODULE" ]; then
  mkdir -p "$DEVICE_FW/Modules"
  cp -r "$DEVICE_SWIFTMODULE" "$DEVICE_FW/Modules/"
else
  echo "ERROR: device swiftmodule not found at $DEVICE_SWIFTMODULE"
  exit 1
fi

echo "==> Archiving for iOS Simulator"
xcodebuild archive \
  -scheme RecaptchaWrapper \
  -destination "generic/platform=iOS Simulator" \
  -archivePath "$BUILD_DIR/archives/ios-simulator.xcarchive" \
  -derivedDataPath "$SIMULATOR_DD" \
  BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
  SKIP_INSTALL=NO \
  INSTALL_PATH="/Library/Frameworks" \
  -quiet

SIMULATOR_FW="$BUILD_DIR/archives/ios-simulator.xcarchive/Products/Library/Frameworks/RecaptchaWrapper.framework"
SIMULATOR_SWIFTMODULE="$SIMULATOR_DD/Build/Intermediates.noindex/ArchiveIntermediates/RecaptchaWrapper/BuildProductsPath/Release-iphonesimulator/RecaptchaWrapper.swiftmodule"
if [ -d "$SIMULATOR_SWIFTMODULE" ]; then
  mkdir -p "$SIMULATOR_FW/Modules"
  cp -r "$SIMULATOR_SWIFTMODULE" "$SIMULATOR_FW/Modules/"
else
  echo "ERROR: simulator swiftmodule not found at $SIMULATOR_SWIFTMODULE"
  exit 1
fi

echo "==> Creating xcframework"
xcodebuild -create-xcframework \
  -framework "$DEVICE_FW" \
  -framework "$SIMULATOR_FW" \
  -output "$OUTPUT_XCF"

# Sanity checks
DYLIB_COUNT=$(find "$OUTPUT_XCF" -type f | xargs file 2>/dev/null | grep -c "dynamically linked shared library" || true)
if [ "$DYLIB_COUNT" -eq 0 ]; then
  echo "ERROR: no dynamic slices found — check that Package.swift sets type: .dynamic"
  exit 1
fi

INTERFACE_COUNT=$(find "$OUTPUT_XCF" -name "*.swiftinterface" | wc -l | tr -d ' ')
if [ "$INTERFACE_COUNT" -eq 0 ]; then
  echo "ERROR: no .swiftinterface files found — SwiftBindings requires library evolution mode"
  exit 1
fi

echo "==> Generating C# bindings"
cd "$SCRIPT_DIR/Binding/RecaptchaWrapper.Swift.iOS"
"$DOTNET" build -c Release

echo ""
echo "Done. Binding DLL: $SCRIPT_DIR/Binding/RecaptchaWrapper.Swift.iOS/bin/Release/net10.0-ios/"
echo "To pack: (cd Binding/RecaptchaWrapper.Swift.iOS && $DOTNET pack -c Release -o ../../artifacts)"
