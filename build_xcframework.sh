#!/bin/bash
set -e

# 빌드 디렉토리 클린업 및 설정
BUILD_DIR="./build"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# 1. iOS Simulator 빌드 (Dynamic Framework)
echo "🚀 Building for iOS Simulator..."
xcodebuild archive \
    -project Verovio.xcodeproj \
    -scheme VerovioFramework \
    -sdk iphonesimulator \
    -archivePath "$BUILD_DIR/VerovioFramework-iphonesimulator.xcarchive" \
    BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
    SKIP_INSTALL=NO

# 2. iOS Device 빌드 (Dynamic Framework)
echo "🚀 Building for iOS Device..."
xcodebuild archive \
    -project Verovio.xcodeproj \
    -scheme VerovioFramework \
    -sdk iphoneos \
    -archivePath "$BUILD_DIR/VerovioFramework-iphoneos.xcarchive" \
    BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
    SKIP_INSTALL=NO

# 2.5. 누락된 헤더 복사 (offsetinterface.h 및 c_wrapper.h 등 컴파일 오류 우회)
echo "📂 Copying missing headers to framework Headers directory..."
cp -R include/vrv/*.h "$BUILD_DIR/VerovioFramework-iphonesimulator.xcarchive/Products/Library/Frameworks/VerovioFramework.framework/Headers/"
cp -R include/vrv/*.h "$BUILD_DIR/VerovioFramework-iphoneos.xcarchive/Products/Library/Frameworks/VerovioFramework.framework/Headers/"
cp tools/c_wrapper.h "$BUILD_DIR/VerovioFramework-iphonesimulator.xcarchive/Products/Library/Frameworks/VerovioFramework.framework/Headers/"
cp tools/c_wrapper.h "$BUILD_DIR/VerovioFramework-iphoneos.xcarchive/Products/Library/Frameworks/VerovioFramework.framework/Headers/"

# 3. XCFramework 생성
echo "📦 Creating XCFramework..."
xcodebuild -create-xcframework \
    -framework "$BUILD_DIR/VerovioFramework-iphonesimulator.xcarchive/Products/Library/Frameworks/VerovioFramework.framework" \
    -framework "$BUILD_DIR/VerovioFramework-iphoneos.xcarchive/Products/Library/Frameworks/VerovioFramework.framework" \
    -output "$BUILD_DIR/VerovioFramework.xcframework"

echo "✅ XCFramework successfully built at $BUILD_DIR/VerovioFramework.xcframework"
