PV = "2.78"

SRC_URI = "${KERNELORG_MIRROR}/linux/libs/security/linux-privs/${BPN}2/${BPN}-${PV}.tar.xz \
           file://0001-ensure-the-XATTR_NAME_CAPS-is-defined-when-it-is-use.patch \
           file://0002-tests-do-not-run-target-executables.patch \
           "

SRC_URI:append:class-nativesdk = " \
           file://0001-nativesdk-libcap-Raise-the-size-of-arrays-containing.patch \
           "

SRC_URI[sha256sum] = "0d621e562fd932ccf67b9660fb018e468a683d7b827541df27813228c996bb11"

# Both cap_file.c and quicktest.sh pass a reverse check of the upstream fix.
CVE_STATUS[CVE-2026-4878] = "fixed-version: libcap 2.78 includes upstream 286ace1259992bd0c5d9016715833f2e148ac596 (cap_set_file TOCTOU fix)"
