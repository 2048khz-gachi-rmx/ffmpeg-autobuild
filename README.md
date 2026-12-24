# FFmpeg Latest Autobuilds for Windows and Linux
![Build FFmpeg](https://github.com/AnimMouse/ffmpeg-autobuild/workflows/Build%20FFmpeg/badge.svg)

[FFmpeg](https://ffmpeg.org) latest nonfree git/snapshot/development/master/nightly builds with additional libraries/dependencies.

[Downloads](https://github.com/2048khz-gachi-rmx/ffmpeg-autobuild/releases)

### Schedule
At 11:07 on Sunday weekly or if someone starred this repository.

#### Release Retention Policy
Release builds are kept for two years.

### Builds

All builds include nonfree components.

- **Windows** (`win64`, `win32`): static ffmpeg, ffprobe, and ffplay. Nonfree builds with Fraunhofer FDK AAC (libfdk_aac) & DeckLink. Powered by [ffmpeg-windows-build-helpers](https://github.com/rdp/ffmpeg-windows-build-helpers).
- **Linux** (`linux64`, `linuxarm64`): static and shared builds of ffmpeg, ffprobe, and ffplay. Nonfree builds with Fraunhofer FDK AAC (libfdk_aac). Powered by [ffmpeg-build-script](https://github.com/markus-perl/ffmpeg-build-script).

Linux release assets:

- `ffmpeg-<ffmpeg>-<helper>-<arch>-nonfree.tar.xz`: static executables in `bin/`.
- `ffmpeg-<ffmpeg>-<helper>-<arch>-nonfree-shared.tar.xz`: smaller executables in `bin/` and shared `libav*`/`libsw*` libraries in `lib/`. External codec libraries are linked into those shared libraries. The tree is relocatable; put it at `/opt/ffmpeg` or keep `bin/` and `lib/` together. It needs glibc, libstdc++, and `libxcb1` from the target system.

### Docker images

Linux builds are also published as images on GHCR (`ghcr.io/2048khz-gachi-rmx/ffmpeg-autobuild`) with amd64 and arm64 variants merged into multi-arch tags:

- `nonfree`, `<ffmpeg>-<helper>-nonfree`: static binaries at `/opt/ffmpeg` (`FROM scratch`, entrypoint is `ffmpeg`). Run with e.g. `docker run --rm ghcr.io/2048khz-gachi-rmx/ffmpeg-autobuild:nonfree -version`. Per-architecture tags are `linux64-nonfree` and `linuxarm64-nonfree`.
- `nonfree-shared`, `<ffmpeg>-<helper>-nonfree-shared`: shared binaries and libraries at `/opt/ffmpeg`, based on Ubuntu 24.04 so the image can be used as a base layer for other images. Per-architecture tags are `linux64-nonfree-shared` and `linuxarm64-nonfree-shared`.

Uses [GitHub Actions](https://github.com/features/actions) to automatically compile FFmpeg.

For latest bug fixes, new improvements, cutting edge, use git/snapshot/development/master/nightly builds.

For stable release builds for Windows, go to [ffmpeg-stable-autobuild](https://github.com/AnimMouse/ffmpeg-stable-autobuild)

For other builds of FFmpeg built by others, go to [My list of FFmpeg Binaries](https://www.animmouse.com/p/ffmpeg-binaries/).
