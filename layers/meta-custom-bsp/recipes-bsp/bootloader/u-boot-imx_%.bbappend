# u-boot-imx_%.bbappend
# Custom U-Boot configuration for FRDM-i.MX93
# The % wildcard matches any version of u-boot-imx
# This file extends the recipe from meta-imx WITHOUT modifying upstream.

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# ── U-Boot machine selection ──────────────────────────────────────────────
# UBOOT_MACHINE / UBOOT_CONFIG should normally be set in machine.conf.
# Setting it in both places causes a conflict:
#   machine.conf : UBOOT_CONFIG[emmc] = "imx93_frdm_emmc_defconfig,,u-boot-dtb.imx"
#   bbappend     : UBOOT_MACHINE = "imx93_frdm_defconfig"   ← OVERRIDE (wrong)
# The machine.conf value wins in practice, but the conflict produces a warning
# during do_configure and can cause unexpected defconfig selection.
# Result: UBOOT_CONFIG[emmc] from imx93frdm-custom.conf is authoritative.

python __anonymous() {
    if d.getVar("MACHINE") == "imx95-15x15-lpddr4x-frdm":
        d.setVarFlag("UBOOT_CONFIG", "sd", "imx95_15x15_frdm_defconfig,sdcard")
        d.setVar("UBOOT_MACHINE", "imx95_15x15_frdm_defconfig")
        d.setVar("KCONFIG_CONFIG_ROOTDIR", "${B}/imx95_15x15_frdm_defconfig")
        devicetree_basename = d.getVar("KERNEL_DEVICETREE_BASENAME") or "imx95-15x15-frdm"
        d.setVar("UBOOT_DTB_NAME", "%s.dtb" % devicetree_basename)
}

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
