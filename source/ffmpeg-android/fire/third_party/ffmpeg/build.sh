#!/bin/bash
# Usage: build.sh <ffmpeg Git checkout> <Media3 1.5.1 Git checkout> <NDK r27c> [ABI [output directory]]
set -euo pipefail

FF="$(cd "$1" && pwd)"
M3="$(cd "$2" && pwd)"
NDK="$(cd "$3" && pwd)"
HERE="$(cd "$(dirname "$0")" && pwd)"
ABI="${4:-armeabi-v7a}"
OUT="${5:-$HERE/../../app/src/main/jniLibs/$ABI}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
API=21
BIN="$NDK/toolchains/llvm/prebuilt/darwin-x86_64/bin"
export PATH="$BIN:$PATH"

ARCH_FLAGS=()
case "$ABI" in
  armeabi-v7a)
    ARCH=arm
    CPU=armv7-a
    TARGET="armv7a-linux-androideabi$API"
    ARCH_FLAGS=(--extra-ldflags=-Wl,--fix-cortex-a8)
    CFLAGS_FOR_ABI=" -march=armv7-a -mfloat-abi=softfp"
    ;;
  arm64-v8a)
    ARCH=aarch64
    CPU=armv8-a
    TARGET="aarch64-linux-android$API"
    CFLAGS_FOR_ABI=""
    ;;
  *)
    echo "Unsupported ABI: $ABI" >&2
    exit 1
    ;;
esac

WORK="$(mktemp -d /private/tmp/cobe-ffmpeg.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/ffmpeg"
FFMPEG_REV=573f2b81ebd97da81def2ba762e81b0328547004
git -C "$FF" archive "$FFMPEG_REV" | tar -xf - -C "$WORK/ffmpeg"
git -C "$M3" show 1.5.1:libraries/decoder_ffmpeg/src/main/jni/ffmpeg_jni.cc > "$WORK/ffmpeg_jni.cc"
patch -s -F 0 "$WORK/ffmpeg_jni.cc" "$HERE/truehd-channel-count.patch"

cd "$WORK/ffmpeg"
./configure --arch="$ARCH" --cpu="$CPU" \
  --cross-prefix="$TARGET-" --nm=llvm-nm --ar=llvm-ar --ranlib=llvm-ranlib --strip=llvm-strip \
  --extra-cflags="-ffile-prefix-map=$WORK=. -fdebug-prefix-map=$NDK=/android-ndk$CFLAGS_FOR_ABI" \
  ${ARCH_FLAGS[@]+"${ARCH_FLAGS[@]}"} \
  --target-os=android --enable-static --disable-shared --disable-doc --disable-programs --disable-everything \
  --disable-avdevice --disable-avformat --disable-swscale --disable-postproc --disable-avfilter --disable-symver \
  --enable-swresample --disable-v4l2-m2m --disable-vulkan \
  --enable-decoder=dca --enable-decoder=truehd --enable-decoder=mlp --enable-decoder=ac3 --enable-decoder=eac3
make -j"$(sysctl -n hw.ncpu)"

"$TARGET-clang++" -shared -fPIC -std=c++11 -O2 -g -static-libstdc++ \
  -ffile-prefix-map="$WORK=." -fdebug-prefix-map="$NDK=/android-ndk" -I. ../ffmpeg_jni.cc \
  libswresample/libswresample.a libavcodec/libavcodec.a libavutil/libavutil.a -landroid -llog -lm \
  -Wl,--gc-sections -Wl,-z,max-page-size=16384 -Wl,-Bsymbolic -o libffmpegJNI.so

# Gradle strips the packaged library and extracts full debug symbols.
llvm-objcopy --remove-section=.comment libffmpegJNI.so
install -m 755 libffmpegJNI.so "$OUT/libffmpegJNI.so"
