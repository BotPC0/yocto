SUMMARY = "ZeroClaw embedded application"
DESCRIPTION = "Official ZeroClaw upstream binary packaged for FRDM-i.MX93 from a pinned upstream release."
HOMEPAGE = "https://github.com/zeroclaw-labs/zeroclaw"
LICENSE = "MIT | Apache-2.0"

# Pinned to upstream release v0.6.2 / commit 5adf468491bbe822e725f3e5824bd69af8991b6f.
LIC_FILES_CHKSUM = " \
    file://LICENSE-MIT;md5=740d53855123ea36fc109a945a6b1537 \
    file://LICENSE-APACHE;md5=22a53954e4e0ec258dfce4391e905dac \
"

PV = "0.6.2"
SRCREV = "5adf468491bbe822e725f3e5824bd69af8991b6f"
SRCREV_FORMAT = "src"

SRC_URI = " \
    git://github.com/zeroclaw-labs/zeroclaw.git;branch=master;protocol=https;name=src \
    https://github.com/zeroclaw-labs/zeroclaw/releases/download/v${PV}/zeroclaw-aarch64-unknown-linux-gnu.tar.gz;name=bin;downloadfilename=zeroclaw-${PV}-aarch64-unknown-linux-gnu.tar.gz;unpack=0 \
"
SRC_URI[bin.sha256sum] = "dda1dc4747978fda99cf0cccc9bc9e4ce9340a951e0d718d79a27c626514c2bb"

S = "${WORKDIR}/git"

# Keep this package aligned with the official upstream release build. The
# release binary already contains the embedded dashboard assets and upstream's
# enabled feature set for Linux/aarch64.
COMPATIBLE_HOST = "aarch64.*-linux"

do_configure[noexec] = "1"
do_compile[noexec] = "1"

do_install() {
    install -d ${D}${bindir}
    tar -xzf ${DL_DIR}/zeroclaw-${PV}-aarch64-unknown-linux-gnu.tar.gz -C ${WORKDIR}
    install -m 0755 ${WORKDIR}/zeroclaw ${D}${bindir}/zeroclaw
}

INSANE_SKIP:${PN} += "already-stripped"
