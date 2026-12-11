require shadow.inc

# Build falsely assumes that if --enable-libpam is set, we don't need to link against
# libcrypt. This breaks chsh.
BUILD_LDFLAGS:append:class-target = " ${@bb.utils.contains('DISTRO_FEATURES', 'pam', '-lcrypt', '', d)}"

BBCLASSEXTEND = "native nativesdk"

# https://bugzilla.redhat.com/show_bug.cgi?id=884658
# The descriptor-relative copy/chown/remove fixes shipped in 4.12.2, with
# follow-up fixes in 4.13. This recipe already contains them; do not retain
# the pre-4.12 inherited wontfix classification.
CVE_STATUS[CVE-2013-4235] = "fixed-version: Fixed in 4.12.2 with regression fixes in 4.13; https://github.com/shadow-maint/shadow/pull/545"

python do_patch:append() {
    from pathlib import Path
    source = Path(d.getVar('S')) / 'lib'
    required = {
        'chowndir.c': ('openat (at_fd, path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW',
                       'fstatat (dirfd(dir), ent->d_name, &ent_sb, AT_SYMLINK_NOFOLLOW)'),
        'copydir.c': ('openat (src->dirfd, src->name, O_DIRECTORY | O_RDONLY | O_NOFOLLOW',
                      'openat (dst->dirfd, dst->name, O_DIRECTORY | O_RDONLY | O_NOFOLLOW',
                      'O_WRONLY | O_CREAT | O_EXCL | O_TRUNC | O_NOFOLLOW'),
        'remove_tree.c': ('openat (at_fd, path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW',
                          'unlinkat (dirfd(dir), ent->d_name, 0)',
                          'unlinkat (at_fd, path, AT_REMOVEDIR)'),
    }
    for name, fragments in required.items():
        text = (source / name).read_text()
        for fragment in fragments:
            if fragment not in text:
                bb.fatal('CVE-2013-4235 source guard failed: %s lacks %s' % (name, fragment))
}
