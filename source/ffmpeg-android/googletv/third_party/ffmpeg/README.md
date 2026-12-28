Google TV shares Fire's LGPL 2.1-or-later FFmpeg build for DTS, TrueHD, MLP, AC-3 and E-AC-3. The build uses FFmpeg release/6.0 at `573f2b81ebd97da81def2ba762e81b0328547004`, the Media3 1.5.1 JNI wrapper with Fire's TrueHD channel-count patch, and Android NDK r27c (27.2.12479018).

Run both scripts with the same inputs.

```sh
third_party/ffmpeg/build-arm64.sh <ffmpeg Git checkout> <Media3 1.5.1 Git checkout> <NDK r27c> <Fire worktree>
third_party/ffmpeg/build-armv7.sh <ffmpeg Git checkout> <Media3 1.5.1 Git checkout> <NDK r27c> <Fire worktree>
```

Use the Fire worktree containing `third_party/ffmpeg/truehd-channel-count.patch`. The arm64-v8a library goes into this wrapper's `app/src/main/jniLibs`. The armeabi-v7a library goes into the Fire worktree's `app/src/main/jniLibs`. The libraries retain debug symbols for Gradle and have 16 KB ELF load alignment.
