#!/usr/bin/env bash
# =============================================================================
# setup-host.sh — One-time host setup for Yocto development
# =============================================================================
# Run this once on a fresh Ubuntu host (this machine).
# After running: log out and back in to pick up group changes.
#
# Usage:
#   bash scripts/setup-host.sh
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
YOCTO_SHARED="${YOCTO_SHARED:-${PROJECT_ROOT}}"

echo "================================================================"
echo "  Yocto Host Setup — Ubuntu $(lsb_release -rs)"
echo "================================================================"

# ── 1. Apt packages ────────────────────────────────────────────────────────
echo "[1/7] Installing apt packages..."
sudo apt-get update -q
sudo apt-get install -y --no-install-recommends \
    gawk wget git diffstat unzip texinfo gcc build-essential \
    chrpath socat cpio python3 python3-pip python3-pexpect \
    python3-git python3-jinja2 python3-subunit \
    xz-utils zstd liblz4-tool debianutils iputils-ping \
    libegl1-mesa libsdl1.2-dev pylint xterm \
    mesa-common-dev file libacl1 locales \
    python3-setuptools python3-wheel \
    device-tree-compiler libssl-dev swig \
    libncurses5-dev libncursesw5-dev \
    picocom minicom screen cu \
    nfs-kernel-server nfs-common \
    tftpd-hpa tftp-hpa \
    can-utils \
    build-essential git autoconf bison flex texinfo help2man \
    gawk libtool-bin gettext rsync \
    libgnutls28-dev uuid-dev

echo "  ✓ apt packages installed"

# ── 2. Locale ──────────────────────────────────────────────────────────────
echo "[2/7] Setting up locale..."
sudo locale-gen en_US.UTF-8
sudo update-locale LANG=en_US.UTF-8
echo "  ✓ locale set to en_US.UTF-8"

# ── 3. KAS ────────────────────────────────────────────────────────────────
echo "[3/7] Installing KAS..."
pip3 install --user --upgrade kas
echo "  ✓ KAS $($HOME/.local/bin/kas --version 2>/dev/null || kas --version)"

echo "[3b/7] Installing kas-container..."
if ! command -v kas-container &>/dev/null; then
    wget -q https://raw.githubusercontent.com/siemens/kas/master/kas-container \
         -O /tmp/kas-container
    chmod +x /tmp/kas-container
    sudo mv /tmp/kas-container /usr/local/bin/kas-container
    echo "  ✓ kas-container installed to /usr/local/bin/"
else
    echo "  ✓ kas-container already present: $(which kas-container)"
fi

# ── 4. Docker group ────────────────────────────────────────────────────────
echo "[4/7] Docker group setup..."
if ! groups | grep -q docker; then
    sudo usermod -aG docker "$USER"
    echo "  ✓ Added $USER to docker group — REQUIRES LOG OUT/IN to take effect"
else
    echo "  ✓ $USER already in docker group"
fi

# ── 5. Dialout group (serial console) ─────────────────────────────────────
echo "[5/7] Dialout group setup (serial console)..."
if ! groups | grep -q dialout; then
    sudo usermod -aG dialout "$USER"
    echo "  ✓ Added $USER to dialout group — REQUIRES LOG OUT/IN"
else
    echo "  ✓ $USER already in dialout group"
fi

# ── 6. Shared Yocto directories ───────────────────────────────────────────
echo "[6/7] Creating shared Yocto directories..."
mkdir -p "${YOCTO_SHARED}/downloads"
mkdir -p "${YOCTO_SHARED}/sstate-cache"
mkdir -p "${YOCTO_SHARED}/sources"
echo "  ✓ ${YOCTO_SHARED}/downloads"
echo "  ✓ ${YOCTO_SHARED}/sstate-cache"
echo "  ✓ ${YOCTO_SHARED}/sources"

# ── 7. PATH / environment ─────────────────────────────────────────────────
echo "[7/7] Environment setup..."
BASHRC="$HOME/.bashrc"
if ! grep -q "YOCTO_SHARED" "$BASHRC"; then
    # Auto-detect project root from this script's location
    _SETUP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
    cat >> "$BASHRC" << EOF

# ── Yocto / Embedded Linux environment ──────────────────────────────────────
export YOCTO_SHARED="${_SETUP_DIR}"
export PATH="\$HOME/.local/bin:\$PATH"

# Shortcut to project
export YOCTO_PROJECT="${_SETUP_DIR}"

# NXP UUU tool (set UUU_DIR if installed elsewhere)
# export PATH="\${UUU_DIR:-\$HOME/.local/bin}:\$PATH"

# NXP toolchain (for Bootlin lab — aarch64 Linux target)
# export AARCH64_TOOLCHAIN="\$HOME/toolchains/aarch64-none-linux-gnu/bin"
# export PATH="\$AARCH64_TOOLCHAIN:\$PATH"  # uncomment when needed

# Serial console alias
alias serial='picocom -b 115200 /dev/ttyACM0'
EOF
    echo "  ✓ Added YOCTO_SHARED and helpers to $BASHRC"
else
    echo "  ✓ Environment already configured in $BASHRC"
fi

# ── TFTP setup for kernel booting via U-Boot ──────────────────────────────
TFTP_DIR="/srv/tftp"
if [[ ! -d "$TFTP_DIR" ]]; then
    sudo mkdir -p "$TFTP_DIR"
    sudo chown "$USER":"$USER" "$TFTP_DIR"
    # Configure tftpd-hpa
    sudo tee /etc/default/tftpd-hpa > /dev/null << EOF
TFTP_USERNAME="tftp"
TFTP_DIRECTORY="${TFTP_DIR}"
TFTP_ADDRESS=":69"
TFTP_OPTIONS="--secure"
EOF
    sudo systemctl restart tftpd-hpa 2>/dev/null || true
    echo "  ✓ TFTP server configured at ${TFTP_DIR}"
fi

# ── NFS setup for root filesystem ─────────────────────────────────────────
NFS_EXPORT_DIR="/srv/nfs"
if [[ ! -d "$NFS_EXPORT_DIR" ]]; then
    sudo mkdir -p "$NFS_EXPORT_DIR"
    sudo chown "$USER":"$USER" "$NFS_EXPORT_DIR"
    echo "  ✓ NFS export dir created: ${NFS_EXPORT_DIR}"
    echo "  → Add exports with: echo '${NFS_EXPORT_DIR} *(rw,sync,no_root_squash)' | sudo tee -a /etc/exports"
    echo "  → Then: sudo exportfs -ra"
fi

echo ""
echo "================================================================"
echo "  Setup complete!"
echo ""
echo "  REQUIRED: Log out and back in for group changes to take effect"
echo "  (docker, dialout groups)"
echo ""
echo "  Next steps:"
echo "  1. Log out and back in"
echo "  2. docker ps              # verify Docker works"
echo "  3. ls /dev/ttyACM0       # verify serial port (connect board first)"
echo "  4. ./scripts/kas-docker.sh build kas/machines/imx93-frdm-scarthgap.yaml"
echo "================================================================"
