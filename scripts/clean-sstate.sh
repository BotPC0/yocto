#!/usr/bin/env bash
# =============================================================================
# clean-sstate.sh — Prune stale/corrupted sstate-cache entries
# =============================================================================
# The sstate-cache grows over time. Use this to:
#   1. Clean old entries for a specific package
#   2. Prune entries older than N days
#   3. Full wipe (nuclear option)
#
# Usage:
#   ./scripts/clean-sstate.sh            # interactive menu
#   ./scripts/clean-sstate.sh --prune 30 # prune entries older than 30 days
#   ./scripts/clean-sstate.sh --pkg udev # clean sstate for 'udev' package
#   ./scripts/clean-sstate.sh --full     # wipe entire sstate (rebuild everything)
#
# Note: You almost NEVER need --full. Yocto handles incremental builds well.
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SSTATE_DIR="${YOCTO_SHARED:-${PROJECT_ROOT}}/sstate-cache"
BUILD_DIR="${1:-$(pwd)/build}"

usage() {
    echo "Usage: $0 [--prune DAYS] [--pkg PACKAGE_NAME] [--full] [--size]"
    echo ""
    echo "  --prune DAYS     Remove sstate entries older than DAYS days"
    echo "  --pkg PACKAGE    Remove sstate entries for a specific package"
    echo "  --full           Remove entire sstate-cache (nuclear option!)"
    echo "  --size           Show current sstate-cache size"
    echo ""
    echo "  SSTATE_DIR = ${SSTATE_DIR}"
}

case "${1:-}" in
    --size)
        echo "sstate-cache size:"
        du -sh "${SSTATE_DIR}" 2>/dev/null || echo "  (not found)"
        echo ""
        echo "Top 20 largest entries:"
        du -sh "${SSTATE_DIR}"/*/* 2>/dev/null | sort -rh | head -20
        ;;
    --prune)
        DAYS="${2:?Usage: $0 --prune DAYS}"
        echo "Pruning sstate entries older than ${DAYS} days from ${SSTATE_DIR}..."
        BEFORE=$(du -sh "${SSTATE_DIR}" 2>/dev/null | cut -f1)
        find "${SSTATE_DIR}" -type f -mtime "+${DAYS}" -delete 2>/dev/null || true
        find "${SSTATE_DIR}" -type d -empty -delete 2>/dev/null || true
        AFTER=$(du -sh "${SSTATE_DIR}" 2>/dev/null | cut -f1)
        echo "  Before: ${BEFORE} → After: ${AFTER}"
        ;;
    --pkg)
        PKG="${2:?Usage: $0 --pkg PACKAGE_NAME}"
        echo "Removing sstate entries for: ${PKG}"
        find "${SSTATE_DIR}" -name "*${PKG}*" -delete 2>/dev/null || true
        # Also use bitbake to cleanall if build dir is available
        if [[ -d "${BUILD_DIR}" ]]; then
            echo "Running: bitbake -c cleansstate ${PKG}"
            (cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" && \
             kas-container shell kas/machines/imx93-frdm-scarthgap.yaml -- \
             bitbake -c cleansstate "${PKG}") || true
        fi
        ;;
    --full)
        echo "WARNING: This will delete the ENTIRE sstate-cache!"
        echo "All packages will need to be rebuilt from scratch."
        echo ""
        read -r -p "Are you sure? Type 'yes' to confirm: " CONFIRM
        if [[ "${CONFIRM}" == "yes" ]]; then
            rm -rf "${SSTATE_DIR:?}"/*
            echo "  ✓ sstate-cache cleared"
        else
            echo "  Aborted."
        fi
        ;;
    --help|-h|"")
        usage
        ;;
    *)
        usage
        exit 1
        ;;
esac
