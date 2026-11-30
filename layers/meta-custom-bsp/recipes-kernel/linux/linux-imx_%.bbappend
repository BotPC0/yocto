# linux-imx_%.bbappend
# Custom kernel configuration for FRDM-i.MX93
# Adds config fragments and patches on top of the NXP kernel recipe.

# All kernel config fragments live in the layer-level files/ directory:
#   meta-custom-bsp/recipes-kernel/linux/files/imx93-frdm-*.cfg
# Use the standard bbappend-local files/ directory so BitBake finds the
# fragments reliably for linux-imx regardless of upstream override expansion.
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# ── Kernel config fragments ───────────────────────────────────────────────
# Config fragments are merged on top of the defconfig.
# Each fragment is a .cfg file with CONFIG_* lines.
# All fragments for this board:
#   debug    — printk, dynamic debug, devmem2, jtag
#   wifi     — mwifiex/SDIO (IW612 WiFi 6E), CFG80211, BT HCI UART
#   camera   — V4L2 core, i.MX CSI2 bridge, OV5640 sensor, DMABUF
#   lvds-hdmi — LCDIFv3, LDB, LVDS PHY, IT6263 bridge, DRM
#   emmc     — eMMC/SD tuning, UHS, HS400
#   can      — FLEXCAN CAN/CAN-FD (CAN1+CAN2 on i.MX93)
#   usb      — ChipIdea OTG, FUSB302 Type-C, gadget, host class drivers
IMX93_FRDM_KERNEL_FRAGMENTS = " \
    file://imx93-frdm-debug.cfg \
    file://imx93-frdm-wifi.cfg \
    file://imx93-frdm-camera.cfg \
    file://imx93-frdm-lvds-hdmi.cfg \
    file://imx93-frdm-emmc.cfg \
    file://imx93-frdm-can.cfg \
    file://imx93-frdm-usb.cfg \
"

python __anonymous() {
    if d.getVar("MACHINE") in ("imx93-11x11-lpddr4x-frdm", "imx93frdm-custom"):
        d.appendVar("SRC_URI", d.getVar("IMX93_FRDM_KERNEL_FRAGMENTS"))
}

# ── Custom patches ────────────────────────────────────────────────────────
# Add out-of-tree patches here:
# SRC_URI:append = " \
#     file://0001-imx93-custom-dts-overlay.patch \
# "

# ── Custom DTS (Device Tree Source) ──────────────────────────────────────
# If you have a modified board DTS, add it here:
# SRC_URI:append = " file://imx93-11x11-frdm-custom.dts"
# do_configure:append() {
#     cp ${WORKDIR}/imx93-11x11-frdm-custom.dts ${S}/arch/arm64/boot/dts/freescale/
# }
