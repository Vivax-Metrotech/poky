# Retain the common packaging and distribution patches from the LTS recipe.
require e2fsprogs_1.47.0.bb

DEFAULT_PREFERENCE = "-1"
SRCREV = "7ee1d505ef3b37831215f490411f346fe57e9053"
PR = "r2"

# Included upstream as 49fd04d7; applying it again would reverse the fix.
SRC_URI:remove = "file://0001-libext2fs-fix-std-c23-build-failure.patch"
SRC_URI += "file://0001-mke2fs-use-preopened-fd-under-double-force.patch"
SRC_URI += "file://0002-populate-preserve-extended-inode-timestamps.patch"

# mke2fs -d can populate an ext filesystem from a compressed tar archive.
# Direct linking makes the runtime dependency explicit rather than relying on
# an untracked dlopen of libarchive.so.13.
# libarchive-native itself needs e2fsprogs-native while bootstrapping. Keep the
# native tools archive-free to avoid a dependency cycle.
PACKAGECONFIG:append:class-target = " libarchive"
PACKAGECONFIG[libarchive] = "--with-libarchive=direct,--without-libarchive,libarchive"
