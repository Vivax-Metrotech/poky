BPN = "qemu"

DEPENDS += "glib-2.0-native zlib-native"

require qemu-native.inc

EXTRA_OECONF:append = " --target-list=${@get_qemu_usermode_target_list(d)} --disable-tools --disable-install-blobs --disable-guest-agent"

# Linux user-mode tests must preserve xattrs instead of returning ENOSYS when
# guest applications atomically replace existing configuration files.
PACKAGECONFIG ??= "pie ${@bb.utils.contains('BUILD_OS', 'linux', 'attr', '', d)}"

# These findings concern AHCI and eepro100 system-device emulation, not
# Linux-user binaries. Scope this to qemu-native and check the actual build.
python () {
    targets = get_qemu_usermode_target_list(d).split(',')
    if targets and all(target.endswith('-linux-user') for target in targets):
        for cve, device in (('CVE-2019-12067', 'AHCI'), ('CVE-2021-20255', 'eepro100')):
            d.setVarFlag('CVE_STATUS', cve,
                'not-applicable-config: qemu-native builds only Linux-user targets, '
                'not %s system-device emulation; checked in do_configure' % device)
}

do_configure:append() {
    targets=$(sed -n 's/^TARGET_DIRS=//p' ${B}/config-host.mak)
    test -n "$targets" || bbfatal "Missing QEMU target list for CVE applicability guard"
    for target in $targets; do
        case "$target" in
            *-linux-user) ;;
            *) bbfatal "System emulation enabled: recheck AHCI/eepro100 CVE exclusions" ;;
        esac
    done
}
