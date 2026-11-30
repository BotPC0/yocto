#!/usr/bin/env bash
# Isolated STM32MP257F-DK entry point using the workspace's existing wrapper.
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${PROJECT_ROOT}"

action="${1:-build}"
if [[ $# -gt 0 ]]; then shift; fi
config="kas/builds/stm32mp257f-dk-scarthgap-weston.yaml"
build_subdir="stm32mp257f-dk"
while [[ $# -gt 0 ]]; do
    case "$1" in
        --gpu)
            # Selecting --gpu explicitly accepts the ST license in the docs.
            config+=":kas/overlays/stm32mp257f-dk-gpu.yaml"
            ;;
        --emmc)
            config+=":kas/overlays/stm32mp257f-dk-emmc.yaml"
            build_subdir="stm32mp257f-dk-emmc"
            ;;
        *) break ;;
    esac
    shift
done
case "${action}" in
    build|checkout|dump|shell) ;;
    *) echo "Usage: $0 {build|checkout|dump|shell} [--emmc] [--gpu] [kas options]" >&2; exit 2 ;;
esac

export KAS_BUILD_DIR="${KAS_BUILD_DIR:-${PROJECT_ROOT}/build/${build_subdir}}"
export KAS_IMAGE="${KAS_IMAGE:-yocto-scarthgap-kas:4.8}"
# The local Ubuntu image has no kas-container user-switching entrypoint.
# Force the calling UID so BitBake never runs as root or creates root-owned files.
export KAS_DOCKER_EXTRA_ARGS="${KAS_DOCKER_EXTRA_ARGS:-} --user $(id -u):$(id -g)"
exec "${PROJECT_ROOT}/scripts/kas-docker.sh" "${action}" "${config}" "$@"
