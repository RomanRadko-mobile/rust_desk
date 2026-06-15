#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUST_TARGET="armv7-linux-androideabi"
ANDROID_ABI="armeabi-v7a"

cd "$SCRIPT_DIR"

cargo ndk --platform 21 --target "$RUST_TARGET" build --locked --release --features flutter,hwcodec

JNI_DIR="android/app/src/main/jniLibs/$ANDROID_ABI"
mkdir -p "$JNI_DIR"
cp "../target/$RUST_TARGET/release/liblibrustdesk.so" "$JNI_DIR/librustdesk.so"

NDK_HOME="${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}"
if [ -z "$NDK_HOME" ] && [ -f android/local.properties ]; then
  NDK_HOME="$(sed -n 's/^ndk.dir=//p' android/local.properties | head -n 1)"
fi
if [ -z "$NDK_HOME" ]; then
  echo "Failed! Please set ANDROID_NDK_HOME or ndk.dir in android/local.properties"
  exit 1
fi

NDK_PREBUILT="$(find "$NDK_HOME/toolchains/llvm/prebuilt" -mindepth 1 -maxdepth 1 -type d -print -quit)"
cp "$NDK_PREBUILT/sysroot/usr/lib/arm-linux-androideabi/libc++_shared.so" "$JNI_DIR/libc++_shared.so"
