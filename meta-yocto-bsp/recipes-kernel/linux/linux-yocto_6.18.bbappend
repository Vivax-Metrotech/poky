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
        if bb.utils.vercmp_string(d.getVar('LINUX_VERSION'), '6.18.65') >= 0:
            for cve in ('CVE-2026-43391', 'CVE-2026-53078', 'CVE-2026-53089', 'CVE-2026-53260'):
                d.setVarFlag('CVE_STATUS', cve, 'fixed-version: present in maintained Yocto 6.18.65 sources')
        if bb.utils.vercmp_string(d.getVar('LINUX_VERSION'), '6.18.67') >= 0:
            d.setVarFlag('CVE_STATUS', 'CVE-2026-53091',
                'fixed-version: fixed by upstream stable 6.18.67 GSO validation')

        # Linux CNA records checked 2026-12-11 explicitly mark these ranges
        # unaffected through 6.18.*. NVD's CPE data has not caught up. The
        # selected maintained source plus verified stable increments includes
        # these fixes; do not turn this into a generic unpatched-CVE exclusion.
        fixed_in = {
            '6.18.40': ('CVE-2026-53005',),
            '6.18.42': ('CVE-2026-45897', 'CVE-2026-45901', 'CVE-2026-53090'),
            '6.18.49': ('CVE-2026-64082',),
            '6.18.50': ('CVE-2026-43009', 'CVE-2026-64068'),
            '6.18.52': ('CVE-2026-64210',),
            '6.18.57': (
                'CVE-2026-23374', 'CVE-2026-43115', 'CVE-2026-43228',
                'CVE-2026-43299', 'CVE-2026-43308', 'CVE-2026-53017',
                'CVE-2026-53257', 'CVE-2026-53401', 'CVE-2026-64013',
                'CVE-2026-64019', 'CVE-2026-64020', 'CVE-2026-64040',
                'CVE-2026-64057', 'CVE-2026-64067', 'CVE-2026-64079',
                'CVE-2026-64117', 'CVE-2026-64123', 'CVE-2026-64146',
                'CVE-2026-64154', 'CVE-2026-64159', 'CVE-2026-64283',
                'CVE-2026-64325', 'CVE-2026-64388', 'CVE-2026-64400',
                'CVE-2026-98049', 'CVE-2026-98131', 'CVE-2026-98134',
                'CVE-2026-98162',
            ),
            '6.18.58': ('CVE-2026-43053', 'CVE-2026-46008', 'CVE-2026-64341'),
            '6.18.66': ('CVE-2026-100072',),
            '6.18.67': ('CVE-2026-100073', 'CVE-2026-46153'),
        }
        for version, cves in fixed_in.items():
            if bb.utils.vercmp_string(d.getVar('LINUX_VERSION'), version) >= 0:
                for cve in cves:
                    d.setVarFlag('CVE_STATUS', cve,
                        'fixed-version: Linux CNA marks 6.18.* unaffected from %s; '
                        'https://www.cve.org/CVERecord?id=%s' % (version, cve))
}

# symbol_why.py/kconfiglib in this scarthgap tree cannot parse newer 6.18
# Kconfig syntax like "transitional", so skip the audit-only config check.
do_kernel_configcheck[noexec] = "${@'1' if d.getVar('MACHINE') == 'beaglebone-yocto' else ''}"
