SUMMARY = "Locked PM2 runtime without a host-global npm dependency"
HOMEPAGE = "https://github.com/Unitech/pm2"
RECIPE_MAINTAINER = "Johan Overby <johan.overby@vxmt.com>"
LICENSE = "AGPL-3.0-only & Apache-2.0 & ISC & MIT & Python-2.0"
LIC_FILES_CHKSUM = "file://node_modules/pm2/LICENSE;md5=a6581f7541364c7c688155e68c15fb98"
PR = "r1"

SRC_URI = "file://package.json;subdir=pm2-runtime \
           file://audit-runtime.cjs \
           npmsw://${THISDIR}/files/npm-shrinkwrap.json \
"
S = "${WORKDIR}/pm2-runtime"

inherit allarch

DEPENDS = "nodejs-prebuilt-native"
RDEPENDS:${PN} = "nodejs bash"
CVE_PRODUCT = "pm2"

do_configure[noexec] = "1"
do_compile[noexec] = "1"

do_install() {
    install -d ${D}${nonarch_libdir}/node_modules/fls-pm2-runtime
    cp -R --no-preserve=ownership ${S}/node_modules ${D}${nonarch_libdir}/node_modules/fls-pm2-runtime/
    # The only native optional dependency is a Darwin file watcher, not BBB code.
    rm -rf ${D}${nonarch_libdir}/node_modules/fls-pm2-runtime/node_modules/fsevents
    install -m 0644 ${S}/package.json ${S}/npm-shrinkwrap.json ${D}${nonarch_libdir}/node_modules/fls-pm2-runtime/
    ln -s fls-pm2-runtime/node_modules/pm2 ${D}${nonarch_libdir}/node_modules/pm2
    install -d ${D}${bindir}
    for command in pm2 pm2-dev pm2-docker pm2-runtime; do
        ln -s ../lib/node_modules/pm2/bin/$command ${D}${bindir}/$command
    done
}

do_pm2_security_audit() {
    export PATH="${STAGING_BINDIR_NATIVE}:$PATH"
    install -d ${DEPLOY_DIR}/security
    ${STAGING_BINDIR_NATIVE}/node ${WORKDIR}/audit-runtime.cjs ${S} ${DEPLOY_DIR}/security/pm2-npm.json
}
do_pm2_security_audit[network] = "1"
do_pm2_security_audit[nostamp] = "1"
addtask pm2_security_audit after do_unpack do_prepare_recipe_sysroot before do_build

FILES:${PN} = "${bindir}/pm2* ${nonarch_libdir}/node_modules"
