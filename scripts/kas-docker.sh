#!/usr/bin/env bash
# =============================================================================
# kas-docker.sh — Main build entry point
# =============================================================================
# Wraps kas-container with correct volume mounts for this project.
# All builds run inside Docker so the host OS doesn't matter.
#
# Usage:
#   ./scripts/kas-docker.sh build kas/builds/imx93-frdm-walnascar-full.yaml
#   ./scripts/kas-docker.sh shell kas/builds/imx93-frdm-walnascar-full.yaml
#   ./scripts/kas-docker.sh build kas/builds/imx95-frdm-walnascar-multimedia.yaml
#
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# ── Configuration ────────────────────────────────────────────────────────────
YOCTO_SHARED="${YOCTO_SHARED:-${PROJECT_ROOT}}"
KAS_IMAGE="${KAS_IMAGE:-ghcr.io/siemens/kas/kas:5.2}"
KAS_CONTAINER_IMAGE="${KAS_CONTAINER_IMAGE:-${KAS_IMAGE}}"
KAS_DOCKER_EXTRA_ARGS="${KAS_DOCKER_EXTRA_ARGS:-}"

# Detect Docker group ID for /var/run/docker.sock access inside container
DOCKER_GID=$(stat -c '%g' /var/run/docker.sock 2>/dev/null || echo "")

# ── Sanity checks ────────────────────────────────────────────────────────────
if ! command -v kas-container &>/dev/null; then
    echo "ERROR: kas-container not found. Install with:"
    echo "  wget https://raw.githubusercontent.com/siemens/kas/master/kas-container"
    echo "  chmod +x kas-container && sudo mv kas-container /usr/local/bin/"
    exit 1
fi

if ! docker info &>/dev/null; then
    echo "ERROR: Docker not running or user not in docker group."
    echo "  sudo usermod -aG docker \$USER  (then log out/in)"
    exit 1
fi

# Check shared dirs exist
for dir in "${YOCTO_SHARED}/downloads" "${YOCTO_SHARED}/sstate-cache"; do
    if [[ ! -d "$dir" ]]; then
        echo "Creating shared dir: $dir"
        mkdir -p "$dir"
    fi
done

# ── Run kas-container ────────────────────────────────────────────────────────
echo "================================================================"
echo "  KAS Build"
echo "  Project:  ${PROJECT_ROOT}"
echo "  Shared:   ${YOCTO_SHARED}"
echo "  Image:    ${KAS_IMAGE}"
echo "  Command:  kas $*"
echo "================================================================"

cd "${PROJECT_ROOT}"

# kas-container automatically handles:
# - mounting the workspace into /work inside the container
# - running as the correct user UID/GID
# - passing environment variables like KAS_PREMIRRORS
export KAS_IMAGE
export KAS_CONTAINER_IMAGE
export KAS_EXTRA_BITBAKE_ARGS="${KAS_EXTRA_BITBAKE_ARGS:-}"

# Mount the shared yocto directory into the container so DL_DIR and SSTATE_DIR
# from local.conf are valid inside the kas build environment.
#
# Some native build tools used by recent GLib/GNOME packages rely on syscalls
# such as close_range() that can be blocked by Docker's default seccomp policy
# on older host/container combinations. Relax seccomp for the kas container so
# native helper tools can run reliably.
kas-container --runtime-args "-v ${YOCTO_SHARED}:${YOCTO_SHARED}:rw --security-opt seccomp=unconfined ${KAS_DOCKER_EXTRA_ARGS}" "$@"
