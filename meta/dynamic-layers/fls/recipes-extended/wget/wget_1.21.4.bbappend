FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

PV = "1.25.0"

SRC_URI = "${GNU_MIRROR}/wget/wget-${PV}.tar.gz \
           file://0002-improve-reproducibility.patch \
           file://0003-fix-clean_metalink_string-buffer-underflow.patch \
           file://0004-fix-parse_content_range-integer-overflow.patch \
           file://0005-fix-convert_fname-buffer-size-handling.patch \
           file://0006-fix-html_quote_string-integer-buffer-overflow.patch \
          "

SRC_URI[sha256sum] = "766e48423e79359ea31e41db9e5c289675947a7fcf2efdcedb726ac9d0da3784"
