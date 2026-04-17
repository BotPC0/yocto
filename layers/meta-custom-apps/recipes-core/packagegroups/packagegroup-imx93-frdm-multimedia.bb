# Package group: FRDM-i.MX93 multimedia (camera, display, Wayland, audio)

SUMMARY = "Multimedia packages for FRDM-i.MX93 — camera, Wayland, audio, eIQ NPU"
LICENSE = "MIT"

inherit packagegroup

# This packagegroup pulls in runtime packages that may be dynamically renamed by
# the package backend (for example `alsa-lib` -> `libasound2`). Keep it machine
# specific instead of allarch to avoid `do_package_write_ipk` QA failures.
PACKAGE_ARCH = "${MACHINE_ARCH}"

# ── Wayland / Weston ─────────────────────────────────────────────────────
RDEPENDS:${PN} = " \
    weston \
    wayland \
    wayland-protocols \
    libdrm \
    libinput \
"

# ── GStreamer (full pipeline stack) ───────────────────────────────────────
RDEPENDS:${PN}:append = " \
    gstreamer1.0 \
    gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-good \
    gstreamer1.0-libav \
    gstreamer1.0-meta-base \
    imx-gst1.0-plugin \
"

# NXP hw-accelerated GStreamer plugin comment:
# imx-gst1.0-plugin provides imxvpuenc_*/imxvpudec_* via V4L2 M2M (VPU HEVC/H264)
# Keep `gstreamer1.0-plugins-bad` out of the staged baseline-based flow for now;
# the current NXP fork fetch path is flaky in this environment and can be
# reintroduced after the rest of the custom image is validated.

# ── V4L2 tools (camera debugging) ────────────────────────────────────────
RDEPENDS:${PN}:append = " \
    v4l-utils \
    media-ctl \
"

# ── Audio (ALSA) ──────────────────────────────────────────────────────────
RDEPENDS:${PN}:append = " \
    alsa-utils \
    alsa-lib \
    alsa-plugins \
"

# ── Display debugging ──────────────────────────────────────────────────────
RDEPENDS:${PN}:append = " \
    evtest \
    strace \
    devmem2 \
    i2c-tools \
"

# ── eIQ / NPU (Arm Ethos-U65 @ 1 TOPS) ──────────────────────────────────
# packagegroup-imx-eiq from meta-imx:
#   TensorFlow Lite, Arm NN, PyArmNN, ethosu-driver-stack, eIQ Portal
# The Ethos-U65 kernel module is built-in to linux-imx for i.MX93.
# Re-enable once meta-imx-ml is enabled again.
# RDEPENDS:${PN}:append = " \
#     packagegroup-imx-eiq \
# "
