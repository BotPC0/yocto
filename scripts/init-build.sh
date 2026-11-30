#!/usr/bin/env bash
# =============================================================================
# init-build.sh — Initialize a native (non-Docker) Yocto build environment
# =============================================================================
# Use this ONLY on Ubuntu 22.04 hosts (Scarthgap) or Ubuntu 20.04 (Kirkstone).
# For Ubuntu 20.04 + Scarthgap → use kas-docker.sh instead.
#
# Usage (source this script, don't execute it!):
#   source scripts/init-build.sh kas/machines/imx93-frdm-scarthgap.yaml
#
# After sourcing, you'll have a working build environment with:
#   - kas having checked out all layers
#   - oe-init-build-env sourced
#   - bitbake available
# =============================================================================

# Guard: must be sourced, not executed
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    echo "ERROR: This script must be sourced, not executed."
    echo "  source scripts/init-build.sh kas/machines/imx93-frdm-scarthgap.yaml"
    exit 1
fi

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KAS_CONFIG="${1:-kas/machines/imx93-frdm-scarthgap.yaml}"

echo "================================================================"
echo "  Initializing native Yocto build environment"
echo "  Config: ${KAS_CONFIG}"
echo "================================================================"

# ── Check kas is available ────────────────────────────────────────────────
if ! command -v kas &>/dev/null; then
    echo "ERROR: kas not found. Install: pip3 install kas"
    return 1
fi

# ── Fetch/checkout all layers ─────────────────────────────────────────────
cd "${PROJECT_ROOT}"
echo "Checking out layers (kas checkout)..."
kas checkout "${KAS_CONFIG}"

# ── Find poky/oe-init-build-env ──────────────────────────────────────────
POKY_DIR="${PROJECT_ROOT}/build/kas-checkout/poky"
if [[ ! -f "${POKY_DIR}/oe-init-build-env" ]]; then
    # Try the default kas checkout location
    POKY_DIR=$(find "${PROJECT_ROOT}" -name "oe-init-build-env" -maxdepth 5 | head -1 | xargs dirname 2>/dev/null || true)
fi

if [[ -z "${POKY_DIR}" || ! -f "${POKY_DIR}/oe-init-build-env" ]]; then
    echo "ERROR: Cannot find oe-init-build-env. Did kas checkout succeed?"
    return 1
fi

# ── Source the build environment ─────────────────────────────────────────
BUILD_DIR="${PROJECT_ROOT}/build"
source "${POKY_DIR}/oe-init-build-env" "${BUILD_DIR}"

echo ""
echo "================================================================"
echo "  Build environment ready!"
echo "  Build dir: ${BUILD_DIR}"
echo ""
echo "  Common commands:"
echo "    bitbake imx-image-core           # build minimal image"
echo "    bitbake imx-image-full           # build full image with Wayland"
echo "    bitbake -c menuconfig virtual/kernel  # kernel menuconfig"
echo "    bitbake -c devshell <recipe>     # interactive shell for a recipe"
echo "    bitbake -g imx-image-core        # generate dependency graph"
echo "================================================================"
