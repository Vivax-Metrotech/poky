HOMEPAGE = "http://www.denx.de/wiki/U-Boot/WebHome"
DESCRIPTION = "U-Boot, a boot loader for Embedded boards based on PowerPC, \
ARM, MIPS and several other processors, which can be installed in a boot \
ROM and used to initialize and test the hardware or to download and run \
application code."
SECTION = "bootloaders"
DEPENDS += "flex-native bison-native python3-setuptools-native"

LICENSE = "GPL-2.0-or-later"
LIC_FILES_CHKSUM = "file://Licenses/README;md5=2ca5f2c35c8cc335f0a19756634782f1"
PE = "1"

CVE_PRODUCT = "u-boot:u-boot denx:u-boot"

# Immutable upstream v2026.10 release, shared by firmware and host tools.
# The release contains the older security backports; do not reapply them.
SRCREV = "5508406582f6f7120dce0c4b3059819a41788db2"
SRC_URI = "https://git.u-boot-project.org/u-boot/u-boot/-/releases/v${PV}/downloads/u-boot-${PV}.tar.bz2"
SRC_URI[sha256sum] = "3f856da3cbbc93af51ff95fde18588a348b4a26723b01d9841e999d988481015"

S = "${WORKDIR}/u-boot-v${PV}"
B = "${WORKDIR}/build"

inherit pkgconfig

do_configure[cleandirs] = "${B}"
