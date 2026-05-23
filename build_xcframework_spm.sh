#!/bin/bash
set -e

# 빌드 디렉토리 클린업 및 설정
BUILD_DIR="./build_spm"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# 1. iOS Simulator 빌드 (Dynamic Framework)
echo "🚀 Building VerovioToolkit for iOS Simulator..."
xcodebuild archive \
    -workspace . \
    -scheme VerovioToolkit \
    -sdk iphonesimulator \
    -archivePath "$BUILD_DIR/VerovioToolkit-iphonesimulator.xcarchive" \
    BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
    SKIP_INSTALL=NO

# 2. iOS Device 빌드 (Dynamic Framework)
echo "🚀 Building VerovioToolkit for iOS Device..."
xcodebuild archive \
    -workspace . \
    -scheme VerovioToolkit \
    -sdk iphoneos \
    -archivePath "$BUILD_DIR/VerovioToolkit-iphoneos.xcarchive" \
    BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
    SKIP_INSTALL=NO

# 3. XCFramework 생성
echo "📦 Creating XCFramework..."

# SPM 빌드 시 아카이브 내 프레임워크 위치를 동적으로 파악하기 위한 변수
SIM_FRAMEWORK_PATH=$(find "$BUILD_DIR/VerovioToolkit-iphonesimulator.xcarchive" -name "VerovioToolkit.framework" -type d)
DEV_FRAMEWORK_PATH=$(find "$BUILD_DIR/VerovioToolkit-iphoneos.xcarchive" -name "VerovioToolkit.framework" -type d)

echo "Simulator Framework Path: $SIM_FRAMEWORK_PATH"
echo "Device Framework Path: $DEV_FRAMEWORK_PATH"

xcodebuild -create-xcframework \
    -framework "$SIM_FRAMEWORK_PATH" \
    -framework "$DEV_FRAMEWORK_PATH" \
    -output "$BUILD_DIR/VerovioToolkit.xcframework"

echo "✅ VerovioToolkit.xcframework successfully built at $BUILD_DIR/VerovioToolkit.xcframework"
