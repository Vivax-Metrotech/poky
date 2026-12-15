FILESEXTRAPATHS:prepend:beaglebone-yocto := "${THISDIR}/fls/files:"
PR:beaglebone-yocto = "r9"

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
    file://0010-netfs-fix-size-accounting-and-readahead.patch \
    file://0011-io-uring-zcrx-fix-error-lifetime.patch \
    file://0012-smb-fix-range-page-cache.patch \
    file://0013-crypto-allow-disabling-private-akcipher-operations.patch \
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

# The increment diffs update Makefile's stable version during do_patch.
# Checking the checkout before patching incorrectly rejects a fresh build.
addtask kernel_version_sanity_check after do_patch before do_configure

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
            # Fixing commits linked by the primary records, verified as
            # ancestors of selected maintained source e280c8952749.
            included = {
                'CVE-2014-8171': '3812c8c8f3953921ef18544110dafc3505c1ac62 and 4942642080ea82d99ab5b653abb9a12b7ba31f4a',
                'CVE-2018-10902': '39675f7a7c7e7702f7d5341f1e0d01db746543a0',
                'CVE-2018-10876': '8844618d8aa7a9973e7b527d038a2a589665002c',
                'CVE-2018-10882': 'c37e9e013469521d9adb932d17a1795c139b36db',
                'CVE-2018-10840': '8a2b307c21d4b290e3cbe33f768f194286d07c23',
                'CVE-2018-14625': '834e772c8db0c6a275d75315d90aba4ebbb1e249',
                'CVE-2019-3819': '13054abbaa4f1fd4e6f3b4b63439ec033b4c8035',
                'CVE-2020-16119': '2a63dd0edf388802074f1d4d6b588a3b4c380688 (DCCP sockets retired)',
                'CVE-2020-27815': 'c61b3e4839007668360ed8b87d7da96d2e59fc6c',
                'CVE-2021-20265': 'fa0dc04df259ba2df3ce1920e9690c7842f8fa4b',
                'CVE-2021-3669': '20401d1058f3f841f35a594ac2fc1293710e55b9',
                'CVE-2021-3759': '18319498fdd4cdf8c1c2c48cd432863b1f915d6f',
                'CVE-2022-0286': '105cd17a866017b45f3c45901b394c711c97bf40',
                'CVE-2022-2663': '0efe125cfb99e6773a7434f3463f7c2fa28f3a43',
                'CVE-2022-3523': '16ce101db85db694a91380aa4c89b25530871d33',
                'CVE-2022-3435': '61b91eb33a69c3be11b259c5ea484505cd79f883',
                'CVE-2022-1462': '716b10580283fda66f2b88140e3964f8a7f9da89, a501ab75e7624d133a5a3c7ec010687c8b961d23 and 6b9dbedbe3499fef862c4dff5217cf91f34e43b3',
                'CVE-2022-3567': '364f997b5cfe1db0d63a390fe7c801fa2b3115f6',
                'CVE-2022-3621': '21a87d88c2253350e115029f14fe2a10a7e6c856',
                'CVE-2022-3624': '4f5d33f4f798b1c6d92b613f0087f639d9836971',
                'CVE-2022-3629': '7e97cfed9929eaabc41829c395eb0d1350fccb9d',
                'CVE-2022-3630': 'fb24771faf72a2fd62b3b6287af3c610c3ec9cf1',
                'CVE-2022-3633': '8c21c54a53ab21842f5050fa090f26b03c0313d6',
                'CVE-2022-3636': '17a5f6a78dc7b8db385de346092d7d9f9dc24df6',
                'CVE-2022-3646': 'd0d51a97063db4704a5ef6bc978dddab1636a306',
                'CVE-2022-42895': 'b1a2cd50c0357f243b7435a732b4e62ba3157a2e',
                'CVE-2023-1073': 'b12fece4c64857e5fab4290bf01b2e0317a88456',
                'CVE-2023-1074': '458e279f861d3f61796894cd158b780765a1569f',
                'CVE-2023-1075': 'ffe2a22562444720b05bdfeb999c03e810d84cbb',
                'CVE-2023-1076': '66b2c338adce580dfce2199591e65e2bab889cff and a096ccca6e503a5c575717ff8a36ace27510ab0a',
                'CVE-2023-6176': 'cfaa80c91f6f99b9342b6557f0f0e1143e434066',
                'CVE-2023-3772': '00374d9b6d9f932802b55181be9831aa948e5b7c',
                'CVE-2023-3773': '5e2424708da7207087934c5c75211e8584d553a0',
                'CVE-2023-6610': '567320c46a60a3c39b69aa1df802d753817a3f86',
            }
            for cve, commits in included.items():
                d.setVarFlag('CVE_STATUS', cve,
                    'fixed-version: maintained 6.18.65 source includes upstream fix ' + commits)
            d.setVarFlag('CVE_STATUS', 'CVE-2016-0774',
                'cpe-incorrect: specific incomplete vendor 3.2/3.10 pipe backport '
                'is absent; modern iov_iter implementation checked by fls_pipe_cve_guard; '
                'https://security-tracker.debian.org/tracker/CVE-2016-0774')
            d.setVarFlag('CVE_STATUS', 'CVE-2020-10742',
                'fixed-version: upstream 91f79c43d1b54d7154b118860d81b39bad07dfff '
                'removed nfs_direct_write_schedule_segment in v3.16; iterator path '
                'checked by fls_nfs_cve_guard; Red Hat engineering confirms vendor-only '
                'fix in https://bugzilla.redhat.com/show_bug.cgi?id=1835127#c10')
        if bb.utils.vercmp_string(d.getVar('LINUX_VERSION'), '6.18.67') >= 0:
            d.setVarFlag('CVE_STATUS', 'CVE-2026-53091',
                'fixed-version: fixed by upstream stable 6.18.67 GSO validation')

        # Linux CNA records checked 2026-12-11 explicitly mark these ranges
        # unaffected through 6.18.*. NVD's CPE data has not caught up. The
        # selected maintained source plus verified stable increments includes
        # these fixes; do not turn this into a generic unpatched-CVE exclusion.
        fixed_in = {
            '6.18.40': ('CVE-2026-53005',),
            '6.18.42': ('CVE-2026-45897', 'CVE-2026-45901', 'CVE-2026-46130', 'CVE-2026-53090'),
            '6.18.49': ('CVE-2026-45963', 'CVE-2026-64082'),
            '6.18.50': (
                'CVE-2026-23459', 'CVE-2026-43009', 'CVE-2026-43344',
                'CVE-2026-53102', 'CVE-2026-53113', 'CVE-2026-53313', 'CVE-2026-64068',
            ),
            '6.18.52': ('CVE-2026-53178', 'CVE-2026-64210'),
            '6.18.55': ('CVE-2026-52988',),
            '6.18.57': (
                'CVE-2025-71308', 'CVE-2025-71313', 'CVE-2026-23328',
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
                'CVE-2026-31501', 'CVE-2026-31771', 'CVE-2026-31777',
                'CVE-2026-43022', 'CVE-2026-43045', 'CVE-2026-43191',
                'CVE-2026-43204', 'CVE-2026-43310', 'CVE-2026-43311',
                'CVE-2026-43414', 'CVE-2026-43443', 'CVE-2026-45961',
                'CVE-2026-45991', 'CVE-2026-46032', 'CVE-2026-46210',
                'CVE-2026-46245', 'CVE-2026-46298', 'CVE-2026-46311',
                'CVE-2026-46330', 'CVE-2026-52949', 'CVE-2026-52956',
                'CVE-2026-52960', 'CVE-2026-52965', 'CVE-2026-53007',
                'CVE-2026-53008', 'CVE-2026-53009', 'CVE-2026-53025',
                'CVE-2026-53108', 'CVE-2026-53124', 'CVE-2026-53222',
                'CVE-2026-53285', 'CVE-2026-53292', 'CVE-2026-53308',
            ),
            '6.18.58': ('CVE-2025-71306', 'CVE-2026-43053', 'CVE-2026-46008', 'CVE-2026-46302', 'CVE-2026-64341'),
            '6.18.60': ('CVE-2026-23377',),
            '6.18.66': ('CVE-2026-100072', 'CVE-2026-53024'),
            '6.18.67': ('CVE-2026-100073', 'CVE-2026-43042', 'CVE-2026-46153'),
        }
        for version, cves in fixed_in.items():
            if bb.utils.vercmp_string(d.getVar('LINUX_VERSION'), version) >= 0:
                for cve in cves:
                    d.setVarFlag('CVE_STATUS', cve,
                        'fixed-version: Linux CNA marks 6.18.* unaffected from %s; '
                        'https://www.cve.org/CVERecord?id=%s' % (version, cve))
        if bb.utils.vercmp_string(d.getVar('LINUX_VERSION'), '6.18.67') >= 0:
            # Primary records identify these subsystems. The production gate
            # verifies real Kconfig declarations and generated option states.
            disabled = {
                'CVE-2021-3714': 'CONFIG_KSM',
                'CVE-2026-43326': 'CONFIG_SCHED_CLASS_EXT',
                'CVE-2026-46017': 'CONFIG_TRANSPARENT_HUGEPAGE',
                'CVE-2026-53106': 'CONFIG_BPF_SYSCALL',
                # Driver scope: https://access.redhat.com/security/cve/cve-2026-62840
                'CVE-2026-62840': 'CONFIG_MICROSOFT_MANA',
                'CVE-2026-63977': 'CONFIG_ZL3073X',
                'CVE-2026-68086': 'CONFIG_TRANSPARENT_HUGEPAGE',
                'CVE-2026-68103': 'CONFIG_DRM_AMDGPU',
                'CVE-2026-98106': 'CONFIG_DRM_GPUSVM',
                'CVE-2026-98115': 'CONFIG_SMB_SERVER',
                'CVE-2026-98124': 'CONFIG_FSCACHE',
                'CVE-2026-98153': 'CONFIG_NVME_CORE',
            }
            for cve, symbol in disabled.items():
                d.setVarFlag('CVE_STATUS', cve,
                    'not-applicable-config: %s is not enabled in this kernel build; '
                    'https://www.cve.org/CVERecord?id=%s' % (symbol, cve))
            d.setVarFlag('CVE_STATUS', 'CVE-2022-4543',
                'not-applicable-config: this build targets ARM32, not the Intel '
                'x86 KPTI entry path affected by EntryBleed; '
                'https://www.cve.org/CVERecord?id=CVE-2022-4543')
}

# symbol_why.py/kconfiglib in this scarthgap tree cannot parse newer 6.18
# Kconfig syntax like "transitional", so skip the audit-only config check.
do_kernel_configcheck[noexec] = "${@'1' if d.getVar('MACHINE') == 'beaglebone-yocto' else ''}"

python do_fls_pipe_cve_guard() {
    if d.getVar('MACHINE') != 'beaglebone-yocto':
        return
    from pathlib import Path
    pipe = (Path(d.getVar('S')) / 'fs/pipe.c').read_text()
    if (any(token in pipe for token in ('__copy_to_user_inatomic', '__copy_from_user_inatomic')) or
            any(token not in pipe for token in ('copy_page_to_iter(', 'copy_page_from_iter('))):
        bb.fatal('CVE-2016-0774 source guard: recheck pipe iterator implementation')
}
addtask fls_pipe_cve_guard after do_patch before do_configure

python do_fls_nfs_cve_guard() {
    if d.getVar('MACHINE') != 'beaglebone-yocto':
        return
    from pathlib import Path
    import re
    direct = (Path(d.getVar('S')) / 'fs/nfs/direct.c').read_text()
    if 'nfs_direct_write_schedule_segment' in direct or 'struct iovec' in direct:
        bb.fatal('CVE-2020-10742 source guard: old segmented NFS direct-write path returned')
    match = re.search(r'static ssize_t nfs_direct_write_schedule_iovec\([^\n]*\n.*?^}',
                      direct, re.MULTILINE | re.DOTALL)
    body = match.group(0) if match else ''
    required = ('struct iov_iter *iter', 'while (iov_iter_count(iter))',
                'iov_iter_get_pages_alloc2(iter, &pagevec,',
                'npages = (result + pgbase + PAGE_SIZE - 1) / PAGE_SIZE;',
                'for (i = 0; i < npages; i++)', 'kvfree(pagevec);')
    if any(token not in body for token in required):
        bb.fatal('CVE-2020-10742 source guard: recheck NFS iterator page allocation/bounds')
}
addtask fls_nfs_cve_guard after do_patch before do_configure do_cve_check

python do_fls_rsa_policy_guard() {
    if d.getVar('MACHINE') != 'beaglebone-yocto':
        return
    from pathlib import Path
    config = (Path(d.getVar('B')) / '.config').read_text().splitlines()
    required = ('# CONFIG_CRYPTO_AKCIPHER_PRIVATE_OPS is not set',
                'CONFIG_CRYPTO_RSA=y', 'CONFIG_X509_CERTIFICATE_PARSER=y')
    if any(line not in config for line in required):
        bb.fatal('Private RSA policy requires disabled private operations and retained public verification')
}
addtask fls_rsa_policy_guard after do_configure before do_compile
