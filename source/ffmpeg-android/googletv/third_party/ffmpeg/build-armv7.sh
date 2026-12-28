#!/bin/bash
# Usage: build-armv7.sh <ffmpeg Git checkout> <Media3 1.5.1 Git checkout> <NDK r27c> <Fire worktree>
set -eu
exec "$4/third_party/ffmpeg/build.sh" "$1" "$2" "$3"
