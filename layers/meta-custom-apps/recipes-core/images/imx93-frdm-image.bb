# Custom image recipe for FRDM-i.MX93
# This is your production image — start here and add/remove packages.
#
# Build: bitbake imx93-frdm-image
# Or via KAS: kas-container build kas/machines/imx93-frdm-walnascar.yaml:kas/images/full.yaml

SUMMARY = "Full-featured image for FRDM-i.MX93 board"
DESCRIPTION = "Production image: WiFi/BT, Camera, Wayland/Weston, LVDS->HDMI, CAN, USB, eIQ/NPU"
LICENSE = "MIT"

# ── Start from a proven NXP base image ────────────────────────────────────
# Stage the custom image on top of the validated `imx-image-core` baseline.
# This keeps the custom flow buildable without re-enabling `meta-imx-ml` and
# the current TensorFlow Lite / nxp-afe dependency chain.
require recipes-fsl/images/imx-image-core.bb

# Override the basename inherited from `imx-image-core` so image artifacts and
# SPDX output are emitted under the custom image name instead of colliding with
# the baseline image artifacts.
export IMAGE_BASENAME = "imx93-frdm-image"

# ── Image features ────────────────────────────────────────────────────────
# Remove "debug-tweaks" for production builds!
IMAGE_FEATURES += " \
    ssh-server-dropbear \
    package-management \
    tools-debug \
"
# For production, use:
# IMAGE_FEATURES = "ssh-server-dropbear"

# ── Remove optional container runtime from inherited NXP image stack ─────
# The upstream imx-image-* recipes can pull in `docker` for mx9 BSPs, but this
# project does not include meta-virtualization and does not need Docker on the
# target image.
# meta-imx-ml is also temporarily disabled in this build, so remove its
# packagegroup until the upstream neutron dependency chain is fixed.
IMAGE_INSTALL:remove = "docker packagegroup-imx-ml"

# ── Package groups ────────────────────────────────────────────────────────
IMAGE_INSTALL:append = " \
    packagegroup-imx93-frdm-connectivity \
    packagegroup-imx93-frdm-multimedia \
    packagegroup-imx93-frdm-apps \
"


# ── Image size ────────────────────────────────────────────────────────────
# 1 GB rootfs (in KB) -- full stack needs the space
IMAGE_ROOTFS_SIZE ?= "1048576"
IMAGE_ROOTFS_EXTRA_SPACE ?= "0"
