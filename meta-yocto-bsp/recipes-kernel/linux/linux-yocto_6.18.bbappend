FILESEXTRAPATHS:prepend:beaglebone-yocto := "${THISDIR}/fls/files:"
PR:beaglebone-yocto = "r6"

COMPATIBLE_MACHINE:beaglebone-yocto = "beaglebone-yocto"
KBRANCH:beaglebone-yocto = "v6.18/standard/beaglebone"
KMACHINE:beaglebone-yocto ?= "beaglebone"

SRC_URI:append:beaglebone-yocto = " \
    https://cdn.kernel.org/pub/linux/kernel/v6.x/incr/patch-6.18.65-66.xz;downloadfilename=linux-6.18.66.patch.xz;name=stable66;apply=yes \
    https://cdn.kernel.org/pub/linux/kernel/v6.x/incr/patch-6.18.66-67.xz;downloadfilename=linux-6.18.67.patch.xz;name=stable67;apply=yes \
    file://iptables.cfg \
    file://flsfragments.cfg \
    file://0001-am335x-bone-common-add-fls-devices-and-clkout-overrides.patch \
    file://0002-am335x-bone-enable-legacy-fls-uarts-and-spi.patch \
    file://0003-am335x-boneblack-enable-legacy-fls-uarts-and-spi.patch \
    file://0004-am335x-boneblack-preserve-fls-gpio-numbers.patch \
    file://0005-am335x-boneblack-disable-hdmi-for-fls.patch \
    file://0006-clkdev-allow-am335x-device-names.patch \
    file://0007-am335x-system-timer-post-init-providers.patch \
    file://0008-am335x-skip-unused-omap-voltage-layer.patch \
    file://0009-mfd-tps65217-use-parent-binding-for-legacy-children.patch \
    file://fls-production.scc \
"

KERNEL_CONFIG_FRAGMENTS:append:beaglebone-yocto = " \
    ${WORKDIR}/iptables.cfg \
    ${WORKDIR}/flsfragments.cfg \
"

KERNEL_FEATURES:remove:beaglebone-yocto = "features/debug/debug-kernel.scc features/scsi/scsi-debug.scc features/nf_tables/nft_test.scc features/gpio/mockup.scc features/gpio/sim.scc"
KERNEL_FEATURES:append:beaglebone-yocto = " features/gpio/sysfs.scc features/nf_tables/nf_tables.scc fls-production.scc"

SRCREV_machine:beaglebone-yocto = "e280c895274949f8e71b2fb1b738158597e1bfb7"
SRCREV_meta:beaglebone-yocto = "b8749a29aeeda8c68874c58fbc0f2df39d8c9e98"
LINUX_VERSION:beaglebone-yocto = "6.18.67"
SRC_URI[stable66.sha256sum] = "4339f9954239599460b99961d874a44a9dc7f1c4ff8e6d02863829267429c468"
SRC_URI[stable67.sha256sum] = "59d2edb60cd7e631efa2be9ff56e024e527322fb23d0948c74c47a6a1d5ce1bf"

# Kernel.org increment diffs have no mail header. Add provenance only after
# fetch checksum verification; do not disable patch-status QA for board patches.
python do_unpack:append:beaglebone-yocto() {
    from pathlib import Path
    for previous, version in (('65', '66'), ('66', '67')):
        patch = Path(d.getVar('WORKDIR')) / ('linux-6.18.%s.patch' % version)
        upstream = 'https://cdn.kernel.org/pub/linux/kernel/v6.x/incr/patch-6.18.%s-%s.xz' % (previous, version)
        header = 'Upstream-Status: Backport [%s]\n\n' % upstream
        content = patch.read_bytes()
        if not content.startswith(header.encode()):
            patch.write_bytes(header.encode() + content)
}

# The UART zero-length RX DMA fix is already in the maintained source as
# 2ecd118fb691; keep the backport file for older kernel recipes only.
# Four backports are present in the maintained Yocto source; stable .67 includes
# the stronger GSO fix. Do not apply the earlier .39 patches a second time.
SRC_URI:remove:beaglebone-yocto = " \
    file://0002-tcp-add-preempt-disable-enable-nested-in-reqsk_queue_hash_req.patch \
    file://0003-bpf-fix-same-register-dst-src-oob-read-and-pointer-leak-in-sock_ops.patch \
    file://0004-bpf-fix-use-after-free-in-offloaded-map-prog-info-fill.patch \
    file://0005-nsfs-tighten-permission-checks-for-handle-opening.patch \
    file://0006-net-pull-headers-in-qdisc-pkt-len-init.patch \
"
python () {
    if d.getVar('MACHINE') == 'beaglebone-yocto':
        for cve in ('CVE-2026-43391', 'CVE-2026-53078', 'CVE-2026-53089', 'CVE-2026-53260'):
            d.setVarFlag('CVE_STATUS', cve, 'fixed-version: present in maintained Yocto 6.18.65 sources')
        d.setVarFlag('CVE_STATUS', 'CVE-2026-53091',
            'fixed-version: fixed by upstream stable 6.18.67 GSO validation')
}

# symbol_why.py/kconfiglib in this scarthgap tree cannot parse newer 6.18
# Kconfig syntax like "transitional", so skip the audit-only config check.
do_kernel_configcheck[noexec] = "${@'1' if d.getVar('MACHINE') == 'beaglebone-yocto' else ''}"
