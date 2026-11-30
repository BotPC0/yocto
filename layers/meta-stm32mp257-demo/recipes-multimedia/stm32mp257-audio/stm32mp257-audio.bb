SUMMARY = "Named microphone capture devices for the STM32MP257F-DK"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = " \
    file://95-stm32mp257-mics.conf \
    file://stm32mp257-mic-record \
"
S = "${WORKDIR}"

inherit allarch

# alsa-utils-aplay supplies both aplay and arecord. alsa-lib includes the
# multi/plug PCM implementations and depends on the base ALSA configuration.
RDEPENDS:${PN} = "alsa-utils-aplay alsa-lib"

do_install() {
    install -d ${D}${sysconfdir}/alsa/conf.d ${D}${bindir}
    install -m 0644 ${WORKDIR}/95-stm32mp257-mics.conf ${D}${sysconfdir}/alsa/conf.d/
    install -m 0755 ${WORKDIR}/stm32mp257-mic-record ${D}${bindir}/
}

FILES:${PN} = "${sysconfdir}/alsa/conf.d/95-stm32mp257-mics.conf ${bindir}/stm32mp257-mic-record"
CONFFILES:${PN} = "${sysconfdir}/alsa/conf.d/95-stm32mp257-mics.conf"
