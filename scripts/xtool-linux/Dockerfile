# xtool's Linux build. Its Mac build needs macOS 14 from 1.21 on, and Apple rejects sign-ins from older ones.
FROM ubuntu:24.04
ARG VERSION=1.27.0
ARG SHA256=7cab2f13ae19225909b64b3a82db4018f360ce54dd75f59de6865e64ea025ef3
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl zip unzip tzdata \
 && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL -o /tmp/xtool "https://github.com/xtool-org/xtool/releases/download/$VERSION/xtool-x86_64.AppImage" \
 && echo "$SHA256  /tmp/xtool" | sha256sum -c - \
 && chmod +x /tmp/xtool && cd /opt && /tmp/xtool --appimage-extract >/dev/null && rm /tmp/xtool \
 && ln -s /usb/usbmuxd /var/run/usbmuxd
ENTRYPOINT ["/opt/squashfs-root/AppRun"]
