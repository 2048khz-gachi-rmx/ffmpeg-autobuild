# FFmpeg Latest Autobuilds for Windows and Linux
![Build FFmpeg](https://github.com/AnimMouse/ffmpeg-autobuild/workflows/Build%20FFmpeg/badge.svg)

[FFmpeg](https://ffmpeg.org) latest nonfree git/snapshot/development/master/nightly builds with additional libraries/dependencies.

[Downloads](https://github.com/2048khz-gachi-rmx/ffmpeg-autobuild/releases)

### Schedule
At 11:07 on Sunday weekly or if someone starred this repository.

#### Release Retention Policy
Release builds are kept for two years.

### Builds

All builds are static and include nonfree components.

- **Windows** (`win64`, `win32`): ffmpeg, ffprobe, and ffplay. Nonfree builds with Fraunhofer FDK AAC (libfdk_aac) & DeckLink. Powered by [ffmpeg-windows-build-helpers](https://github.com/rdp/ffmpeg-windows-build-helpers).
- **Linux** (`linux64`, `linuxarm64`): ffmpeg, ffprobe, and ffplay. Nonfree builds with Fraunhofer FDK AAC (libfdk_aac). Powered by [ffmpeg-build-script](https://github.com/markus-perl/ffmpeg-build-script).

Uses [GitHub Actions](https://github.com/features/actions) to automatically compile FFmpeg.

For latest bug fixes, new improvements, cutting edge, use git/snapshot/development/master/nightly builds.

For stable release builds for Windows, go to [ffmpeg-stable-autobuild](https://github.com/AnimMouse/ffmpeg-stable-autobuild)

For other builds of FFmpeg built by others, go to [My list of FFmpeg Binaries](https://www.animmouse.com/p/ffmpeg-binaries/).
