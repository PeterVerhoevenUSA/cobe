#!/bin/bash
# Usage: build-arm64.sh <ffmpeg Git checkout> <Media3 1.5.1 Git checkout> <NDK r27c> <Fire worktree>
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
exec "$4/third_party/ffmpeg/build.sh" "$1" "$2" "$3" arm64-v8a "$ROOT/app/src/main/jniLibs/arm64-v8a"
