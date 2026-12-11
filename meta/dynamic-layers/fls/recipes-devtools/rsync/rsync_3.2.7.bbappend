PV = "3.5.2"

SRC_URI = "https://download.samba.org/pub/${BPN}/src/${BPN}-${PV}.tar.gz \
           file://rsyncd.conf \
           file://determism.patch \
           "

SRC_URI[sha256sum] = "a10d591825251e070f74c98df3daad195def4ed81b4a2de16169026aea33f6c8"

# New in 3.5: make IDN opt-in and dependency-tracked, not host autodetection.
PACKAGECONFIG[idn] = "--enable-idn,--disable-idn,libidn2"
