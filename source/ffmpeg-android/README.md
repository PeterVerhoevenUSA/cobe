# FFmpeg in Cobe for Google TV

Cobe for Google TV uses FFmpeg to decode DTS, Dolby TrueHD, MLP, Dolby Digital (AC-3) and Dolby Digital Plus (E-AC-3) sound.

- FFmpeg release/6.0, commit `573f2b81ebd97da81def2ba762e81b0328547004`, unchanged, under LGPL 2.1 or later. Source: https://git.ffmpeg.org/ffmpeg.git (mirror: https://github.com/FFmpeg/FFmpeg/commit/573f2b81ebd97da81def2ba762e81b0328547004)
- The Media3 1.5.1 JNI wrapper (`ffmpeg_jni.cc`), under Apache 2.0, changed by Cobe with [truehd-channel-count.patch](fire/third_party/ffmpeg/truehd-channel-count.patch). Source: https://github.com/androidx/media/tree/1.5.1

## Rebuilding

The scripts are written for a Mac. You need Git checkouts of FFmpeg and Media3 (with tag 1.5.1), and Android NDK r27c (27.2.12479018). From this folder run:

```sh
googletv/third_party/ffmpeg/build-arm64.sh <ffmpeg checkout> <Media3 checkout> <NDK r27c> "$PWD/fire"
googletv/third_party/ffmpeg/build-armv7.sh <ffmpeg checkout> <Media3 checkout> <NDK r27c> "$PWD/fire"
```

The arm64-v8a library goes into `googletv/app/src/main/jniLibs`, and the armeabi-v7a library goes into `fire/app/src/main/jniLibs`. Both are named `libffmpegJNI.so`, a separate library inside the app.

Questions: peter.verhoeven@xlamediagroup.com
