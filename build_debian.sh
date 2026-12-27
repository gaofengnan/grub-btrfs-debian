grub_btrfs_VERSION=$1
BUILD_VERSION=$2

if [ -z "$grub_btrfs_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <grub_btrfs_version> <build_version>"
    echo "Example: $0 4.14 1"
    exit 1
fi

# grub-btrfs is shell scripts (bash), so a single Architecture: all package
# covers every Debian and Ubuntu architecture GRUB runs on.
ARCH="all"

# Upstream (Antynea/grub-btrfs) tags carry a "v" prefix (v4.14) and publish
# no release assets: the package is made from the source tree at the tag,
# the same archive the source package uses as its orig tarball. It extracts
# as grub-btrfs-<ver>/.
GRUB_BTRFS_SRC="grub-btrfs-${grub_btrfs_VERSION}"

download_upstream() {
    rm -rf "$GRUB_BTRFS_SRC" || true
    rm -f "${GRUB_BTRFS_SRC}.tar.gz" || true

    if ! wget -q "https://github.com/Antynea/grub-btrfs/archive/refs/tags/v${grub_btrfs_VERSION}.tar.gz" -O "${GRUB_BTRFS_SRC}.tar.gz"; then
        echo "❌ Failed to download grub-btrfs $grub_btrfs_VERSION"
        return 1
    fi

    if ! tar -xzf "${GRUB_BTRFS_SRC}.tar.gz"; then
        echo "❌ Failed to extract grub-btrfs $grub_btrfs_VERSION"
        return 1
    fi
    rm -f "${GRUB_BTRFS_SRC}.tar.gz"

    for f in 41_snapshots-btrfs grub-btrfsd config grub-btrfsd.service \
             manpages/grub-btrfs.8.man manpages/grub-btrfsd.8.man \
             initramfs/readme.md README.md; do
        if [ ! -f "$GRUB_BTRFS_SRC/$f" ]; then
            echo "❌ Unexpected source layout: $GRUB_BTRFS_SRC/$f not found"
            return 1
        fi
    done
    if ! grep -q '^GRUB_BTRFS_VERSION=' "$GRUB_BTRFS_SRC/config"; then
        echo "❌ Unexpected config: no GRUB_BTRFS_VERSION line"
        return 1
    fi
    return 0
}

build_package() {
    echo "Building for architecture: $ARCH"

    if ! download_upstream; then
        return 1
    fi

    # One package for every suite. The fixed ~griffo keeps it below a
    # distro's own build of the same version.
    FULL_VERSION="$grub_btrfs_VERSION-${BUILD_VERSION}~griffo_${ARCH}"
    echo "  Building $FULL_VERSION"

    if ! docker build . -t "grub-btrfs-$ARCH" \
        --build-arg grub_btrfs_VERSION="$grub_btrfs_VERSION" \
        --build-arg BUILD_VERSION="$BUILD_VERSION" \
        --build-arg FULL_VERSION="$FULL_VERSION" \
        --build-arg ARCH="$ARCH" \
        --build-arg GRUB_BTRFS_SRC="$GRUB_BTRFS_SRC"; then
        echo "❌ Failed to build Docker image"
        return 1
    fi

    id="$(docker create "grub-btrfs-$ARCH")"
    if ! docker cp "$id:/grub-btrfs_$FULL_VERSION.deb" - > "./grub-btrfs_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb package"
        return 1
    fi
    docker rm "$id" >/dev/null || true

    if ! tar -xf "./grub-btrfs_$FULL_VERSION.deb"; then
        echo "❌ Failed to extract .deb contents"
        return 1
    fi

    rm -rf "$GRUB_BTRFS_SRC" || true

    echo "✅ Successfully built for $ARCH"
    return 0
}

echo "🚀 Building grub-btrfs $grub_btrfs_VERSION-$BUILD_VERSION..."
echo ""

if ! build_package; then
    exit 1
fi

echo ""
echo "🎉 Package built successfully!"
echo "Generated packages:"
ls -la grub-btrfs_*~griffo_all.deb
