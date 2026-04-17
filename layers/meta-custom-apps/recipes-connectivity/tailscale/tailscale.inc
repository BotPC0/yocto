SUMMARY = "Tailscale client and daemon for Linux from upstream pre-built binaries"
HOMEPAGE = "https://github.com/tailscale/tailscale"
SECTION = "net"

LICENSE = "CLOSED"

INHIBIT_DEFAULT_DEPS = "1"

ARCH_DIR ?= "Unsupported"
ARCH_DIR:i386 = "386"
ARCH_DIR:x86-64 = "amd64"
ARCH_DIR:aarch64 = "arm64"
ARCH_DIR:arm = "arm"

# Upstream static binaries are published per target architecture.
SRC_URI = "https://pkgs.tailscale.com/stable/tailscale_${PV}_${ARCH_DIR}.tgz;subdir=${P};name=${ARCH_DIR}"

inherit systemd

# Tailscale requires firewall tooling and the `ip` utility at runtime.
RDEPENDS:${PN} = " \
    iproute2 \
    iptables \
"

# These kernel features may be built-in or packaged as modules depending on
# the BSP/kernel config, so recommend them instead of hard depending on them.
RRECOMMENDS:${PN} = " \
    kernel-module-wireguard \
    kernel-module-tun \
    kernel-module-xt-mark \
    kernel-module-xt-tcpudp \
    kernel-module-xt-masquerade \
"

SYSTEMD_PACKAGES = "${PN}"
SYSTEMD_SERVICE:${PN} = "tailscaled.service"
SYSTEMD_AUTO_ENABLE = "enable"

S = "${WORKDIR}/${PN}-${PV}/${PN}_${PV}_${ARCH_DIR}"

INHIBIT_PACKAGE_DEBUG_SPLIT = "1"
INHIBIT_PACKAGE_STRIP = "1"
INSANE_SKIP:${PN} += "already-stripped"

do_install() {
    install -d ${D}${bindir}
    install -m 0755 ${S}/tailscale ${D}${bindir}/tailscale

    install -d ${D}${sbindir}
    install -m 0755 ${S}/tailscaled ${D}${sbindir}/tailscaled

    if ${@bb.utils.contains('DISTRO_FEATURES', 'systemd', 'true', 'false', d)}; then
        install -d ${D}${sysconfdir}/default
        install -m 0644 ${S}/systemd/tailscaled.defaults ${D}${sysconfdir}/default/tailscaled

        install -d ${D}${systemd_unitdir}/system
        install -m 0644 ${S}/systemd/tailscaled.service ${D}${systemd_unitdir}/system/tailscaled.service
    fi
}