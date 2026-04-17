# Package group: FRDM-i.MX93 connectivity (WiFi, BT, Ethernet tools)

SUMMARY = "Connectivity packages for FRDM-i.MX93"
LICENSE = "MIT"

inherit packagegroup

# This group is board-specific because it includes the FRDM i.MX93 Wi-Fi
# firmware package.
PACKAGE_ARCH = "${MACHINE_ARCH}"

# ── WiFi: IW612 (Firecrest 802.11ax) ─────────────────────────────────────
# The IW612 uses the mwifiex driver (in kernel) and binary firmware blobs
# Firmware comes from NXP's firmware-imx recipe or linux-firmware
RDEPENDS:${PN} = " \
    iw \
    wpa-supplicant \
    linux-firmware-nxpiw612-sdio \
"

# ── Bluetooth: IW612 BT5.4 ────────────────────────────────────────────────
RDEPENDS:${PN}:append = " \
    bluez5 \
    bluez5-testtools \
"

# ── Ethernet tools ────────────────────────────────────────────────────────
RDEPENDS:${PN}:append = " \
    ethtool \
    iproute2 \
    bridge-utils \
    iperf3 \
"

# ── General network utilities ─────────────────────────────────────────────
RDEPENDS:${PN}:append = " \
    curl \
    wget \
    openssh-sftp-server \
    tcpdump \
    tailscale \
"
