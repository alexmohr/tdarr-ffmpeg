# Only the binary: the pod mounts this image as a read-only image volume, and
# ffmpeg uses the glibc of the container it runs in (tdarr's).
FROM scratch
COPY --chmod=0755 ffmpeg /ffmpeg
