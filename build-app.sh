#!/bin/bash
set -e

APP_NAME="Pomodoro"
EXECUTABLE_NAME="pomodoro"
BUNDLE_ID="com.local.pomodoro"
VERSION="1.0.0"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$SCRIPT_DIR/.build/release"
APP_BUNDLE="$SCRIPT_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

echo "🍅 Building $APP_NAME..."

# Release ビルド
swift build -c release

# 既存のバンドルを削除
rm -rf "$APP_BUNDLE"

# ディレクトリ構造を作成
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# 実行ファイルをコピー
cp "$BUILD_DIR/$EXECUTABLE_NAME" "$MACOS_DIR/"

# Info.plist をコピー
cp "$SCRIPT_DIR/Resources/Info.plist" "$CONTENTS_DIR/"

# entitlements があればコピー
if [ -f "$SCRIPT_DIR/Resources/pomodoro.entitlements" ]; then
    cp "$SCRIPT_DIR/Resources/pomodoro.entitlements" "$RESOURCES_DIR/"
fi

echo "✅ Build complete: $APP_BUNDLE"
