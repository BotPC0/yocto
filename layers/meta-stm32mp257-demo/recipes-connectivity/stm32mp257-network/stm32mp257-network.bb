SUMMARY = "DHCP networking for the STM32MP257F-DK development image"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://20-stm32mp257-wired.network file://25-stm32mp257-wireless.network"
S = "${WORKDIR}"

inherit allarch features_check
REQUIRED_DISTRO_FEATURES = "systemd"

do_install() {
    install -d ${D}${sysconfdir}/systemd/network
    install -m 0644 ${WORKDIR}/*.network ${D}${sysconfdir}/systemd/network/
}

FILES:${PN} = "${sysconfdir}/systemd/network/*.network"
