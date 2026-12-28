The FFmpeg library provides DTS (dca), TrueHD (truehd), MLP (mlp), AC-3 (ac3) and E-AC-3 (eac3) decoders.

- FFmpeg release/6.0, commit `573f2b81ebd97da81def2ba762e81b0328547004`, is built unchanged under LGPL 2.1 or later.
- The Media3 1.5.1 JNI wrapper (Apache 2.0) is built with `truehd-channel-count.patch`. It passes the audio track's channel count to FFmpeg for TrueHD and carries the count through seek resets. The Java wrapper is in `app/src/main/java/androidx/media3/decoder/ffmpeg`.
- From this Fire worktree run `third_party/ffmpeg/build.sh <ffmpeg Git checkout> <Media3 1.5.1 Git checkout> <NDK 27.2.12479018>` to reproduce the armeabi-v7a library. The Google TV wrapper uses this same script for both ABIs.
- The script builds under `/private/tmp` with API 21 and 16 KB ELF load alignment. It removes `.comment` and retains the symbols so Gradle can strip the packaged library and extract debug symbols.
