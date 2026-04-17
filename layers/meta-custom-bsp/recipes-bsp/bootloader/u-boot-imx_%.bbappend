# u-boot-imx_%.bbappend
# Custom U-Boot configuration for FRDM-i.MX93
# The % wildcard matches any version of u-boot-imx
# This file extends the recipe from meta-imx WITHOUT modifying upstream.

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# ── Do NOT set UBOOT_MACHINE here ────────────────────────────────────────
# UBOOT_MACHINE / UBOOT_CONFIG must be set in the machine.conf, not here.
# Setting it in both places causes a conflict:
#   machine.conf : UBOOT_CONFIG[emmc] = "imx93_frdm_emmc_defconfig,,u-boot-dtb.imx"
#   bbappend     : UBOOT_MACHINE = "imx93_frdm_defconfig"   ← OVERRIDE (wrong)
# The machine.conf value wins in practice, but the conflict produces a warning
# during do_configure and can cause unexpected defconfig selection.
# Result: UBOOT_CONFIG[emmc] from imx93frdm-custom.conf is authoritative.

# ── Custom patches ────────────────────────────────────────────────────────
# Add out-of-tree U-Boot patches here:
# SRC_URI:append = " \
#     file://0001-imx93-frdm-custom-ethernet-config.patch \
# "

# ── Custom U-Boot environment (boot scripts) ──────────────────────────────
# Uncomment to deploy a custom uEnv.txt to the boot partition:
# UBOOT_ENV = "uEnv"
# SRC_URI:append = " file://uEnv.txt"

do_configure:append() {
    # Example: enable a specific U-Boot option via scripts/config:
    # ${S}/scripts/config --enable CONFIG_BOOTP_DNS
    :
}
