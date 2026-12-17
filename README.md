# tdarr-ffmpeg

A `FROM scratch` container image holding a single, pinned ffmpeg binary: a
BtbN GPL build with `av1_nvenc` and its `-tune uhq` option, which the
ffmpeg bundled with Tdarr (jellyfin-ffmpeg, 8.1.3 checked 2026-12-14) lacks
because it is built against an older NVENC SDK.

BtbN deletes its dated autobuilds after a couple of weeks (only the
month-end builds stay), so the exact build is kept in this repository and
published as an image instead of being downloaded from BtbN at run time.

## Using the image

The image contains one file, `/ffmpeg`, checked against its SHA-256 at build time and
linked dynamically against glibc only, so it runs on any glibc-based host or
container that has the NVIDIA driver libraries available.

Mount it as a read-only image volume (Kubernetes) and point the application
at the path:

```yaml
volumes:
  - name: ffmpeg
    image:
      reference: ghcr.io/alexmohr/tdarr-ffmpeg:<version>@sha256:<digest>
      pullPolicy: IfNotPresent
# ...
volumeMounts:
  - name: ffmpeg
    mountPath: /opt/ffmpeg
```

or copy it into another image:

```dockerfile
COPY --from=ghcr.io/alexmohr/tdarr-ffmpeg:<version>@sha256:<digest> /ffmpeg /usr/local/bin/ffmpeg
```

Pin the digest; the workflow prints it in its job summary.

## The binary

`ffmpeg.xz` is `bin/ffmpeg` from BtbN's
`autobuild-2026-10-06-13-06/ffmpeg-n8.1.3-14-g330caae0c1-linux64-gpl-8.1.tar.xz`
(tarball SHA-256 `c8ec1a43526b5fadd83f5fc31d779026ce0a19c3bcab0ce9a7cd7daba6c2e410`,
binary SHA-256 in `ffmpeg.sha256`).

Source: FFmpeg `n8.1.3-14-g330caae0c1`
(<https://github.com/FFmpeg/FFmpeg/commit/330caae0c1>), built with
<https://github.com/BtbN/FFmpeg-Builds>. License: GPL-3.0-or-later (the
`gpl` variant includes GPL libraries such as x264 and x265); see `LICENSE`.

## Publishing

`.github/workflows/publish.yml` unpacks the binary, checks it against
`ffmpeg.sha256` and pushes `ghcr.io/alexmohr/tdarr-ffmpeg:<VERSION>` on every
change to `main`. The image tag is the content of `VERSION`.

## Updating

1. Pick a dated BtbN `autobuild-*` release (not `latest`, which moves) and
   download its `linux64-gpl-<ffmpeg branch>` tarball. Not the `-shared`
   one: that needs its libraries next to the binary, and this image holds
   only the single file. Month-end builds stay on BtbN's releases page,
   the daily ones are removed after a couple of weeks.
2. Check the tarball's SHA-256 against the release's `checksums.sha256`.
3. Extract `bin/ffmpeg`, compress it with `xz -9e` to `ffmpeg.xz` and write
   its SHA-256 to `ffmpeg.sha256` (`sha256sum ffmpeg > ffmpeg.sha256`).
4. Write the new version (the `ffmpeg-n...` part of the tarball name) to
   `VERSION` and update the tarball line under "The binary".
5. Commit and push to `main`; the workflow publishes the new image.
