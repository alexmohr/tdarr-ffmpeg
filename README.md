# tdarr-ffmpeg

A container image holding one ffmpeg binary, for the Tdarr node in
[alexmohr/infra](https://github.com/alexmohr/infra). The pod mounts it as a
read-only image volume and Tdarr encodes with it.

Why not a stock ffmpeg: the AV1 flow uses `av1_nvenc -tune uhq`, which
jellyfin-ffmpeg lacks (8.1.3 checked 2026-12-14; it builds against an older
NVENC SDK). BtbN's builds have it, but BtbN deletes old autobuilds, so the
pinned build is kept here.

## The binary

`ffmpeg.xz` is `bin/ffmpeg` from BtbN's
`autobuild-2026-10-06-13-06/ffmpeg-n8.1.3-14-g330caae0c1-linux64-gpl-8.1.tar.xz`
(tarball SHA-256 `c8ec1a43526b5fadd83f5fc31d779026ce0a19c3bcab0ce9a7cd7daba6c2e410`,
binary SHA-256 in `ffmpeg.sha256`). It links dynamically against glibc only.

Source: FFmpeg `n8.1.3-14-g330caae0c1`
(<https://github.com/FFmpeg/FFmpeg/commit/330caae0c1>), built with
<https://github.com/BtbN/FFmpeg-Builds>. License: GPL-3.0-or-later (the
`gpl` variant includes GPL libraries such as x264 and x265).

## Publishing

`.github/workflows/publish.yml` unpacks the binary, checks its hash and pushes
`ghcr.io/alexmohr/tdarr-ffmpeg:<VERSION>` on every change to `main`. Its job
summary names the digest to pin in infra's `cluster/tdarr/deployment.yaml`.

To move to a newer build: download a dated BtbN `autobuild-*` release (not
`latest`, which moves) that is at least two weeks old, check the tarball's
SHA-256 against the release, then replace `ffmpeg.xz` (`xz -9e`),
`ffmpeg.sha256` and `VERSION`, and update the tarball line above.
