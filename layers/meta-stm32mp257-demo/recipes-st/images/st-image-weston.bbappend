# The vendor image supplies Weston, Dropbear SSH/SFTP, Wi-Fi firmware and
# Bluetooth. Keep its boot chain, kernel and device-tree integration intact.
# The ST machine replaces WIC's default dependency list with boot components.
# Add the ext4 tools required by its SD-card layout to the image's sysroot.
WKS_FILE_DEPENDS:append:stm32mp25-disco = " e2fsprogs-native"

# ST's split-image task temporarily moves files out of the rootfs directories
# consumed by WIC. Wait until it has restored them before creating the SD image.
do_image_wic[depends] += "${PN}:do_image_stsplitpartitions"

IMAGE_INSTALL:append:stm32mp25-disco = " \
    stm32mp257-network stm32mp257-audio \
    iproute2 iputils ethtool iw util-linux-rfkill wpa-supplicant \
    usbutils i2c-tools libdrm-tests alsa-utils curl \
"
