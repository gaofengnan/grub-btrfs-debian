FROM debian:bookworm

ARG grub_btrfs_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG GRUB_BTRFS_SRC

RUN mkdir -p /output/usr/bin /output/usr/lib/grub-btrfs /output/usr/lib/systemd/system \
    /output/etc/grub.d /output/etc/default/grub-btrfs \
    /output/usr/share/man/man8 /output/usr/share/doc/grub-btrfs /output/DEBIAN

# The same layout debian/rules installs (see the comments there):
# upstream's generator in /usr/lib/grub-btrfs, a wrapper conffile in
# /etc/grub.d, upstream's config and unit, the daemon, man pages and docs.
COPY ${GRUB_BTRFS_SRC}/41_snapshots-btrfs /output/usr/lib/grub-btrfs/41_snapshots-btrfs
COPY debian/41_snapshots-btrfs /output/etc/grub.d/41_snapshots-btrfs
COPY ${GRUB_BTRFS_SRC}/config /output/etc/default/grub-btrfs/config
COPY ${GRUB_BTRFS_SRC}/grub-btrfsd /output/usr/bin/grub-btrfsd
COPY ${GRUB_BTRFS_SRC}/grub-btrfsd.service /output/usr/lib/systemd/system/grub-btrfsd.service
COPY ${GRUB_BTRFS_SRC}/manpages/grub-btrfs.8.man /output/usr/share/man/man8/grub-btrfs.8
COPY ${GRUB_BTRFS_SRC}/manpages/grub-btrfsd.8.man /output/usr/share/man/man8/grub-btrfsd.8
COPY ${GRUB_BTRFS_SRC}/README.md /output/usr/share/doc/grub-btrfs/README.md
COPY ${GRUB_BTRFS_SRC}/initramfs/readme.md /output/usr/share/doc/grub-btrfs/initramfs-overlayfs.md
COPY debian/grub-btrfs.README.Debian /output/usr/share/doc/grub-btrfs/README.Debian

# Maintainer scripts: update-grub on install/upgrade/removal plus
# dh_installsystemd's snippets for the disabled unit (what the source
# package's debhelper generates).
COPY output/DEBIAN/control output/DEBIAN/conffiles /output/DEBIAN/
COPY output/DEBIAN/postinst output/DEBIAN/prerm output/DEBIAN/postrm /output/DEBIAN/
COPY output/copyright /output/usr/share/doc/grub-btrfs/
COPY output/changelog.Debian /output/usr/share/doc/grub-btrfs/

# COPY keeps the host's file modes; normalise them (a 002 umask would leave
# group-writable files), then restore the executables.
RUN chmod -R u=rwX,go=rX /output \
 && chmod 755 /output/usr/bin/grub-btrfsd /output/usr/lib/grub-btrfs/41_snapshots-btrfs \
    /output/etc/grub.d/41_snapshots-btrfs \
    /output/DEBIAN/postinst /output/DEBIAN/prerm /output/DEBIAN/postrm \
 && chmod 644 /output/DEBIAN/control /output/DEBIAN/conffiles

# Upstream's config carries a stale GRUB_BTRFS_VERSION at some tags (4.14
# says 4.13-...), and both scripts print it. The file is only ever sourced,
# so its "#!" line goes (as in Kali's package).
RUN sed -i -e "s/^GRUB_BTRFS_VERSION=.*/GRUB_BTRFS_VERSION=$grub_btrfs_VERSION/" \
    -e '1 s/^#!.*//' /output/etc/default/grub-btrfs/config

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/grub-btrfs/changelog.Debian
RUN sed -i "s/grub_btrfs_VERSION/$grub_btrfs_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

# Debian compresses man pages, the changelog and docs over 4 KiB.
RUN gzip -9n /output/usr/share/man/man8/grub-btrfs.8 /output/usr/share/man/man8/grub-btrfsd.8 \
    /output/usr/share/doc/grub-btrfs/changelog.Debian \
 && find /output/usr/share/doc/grub-btrfs -type f -size +4k ! -name copyright ! -name '*.gz' -exec gzip -9n {} +

RUN dpkg-deb -Zxz --build /output /grub-btrfs_${FULL_VERSION}.deb
