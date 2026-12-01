#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "This script must be run as root." >&2
    exit 1
fi

cd "$(dirname "$0")"

ARCH="$(dpkg --print-architecture)"
# A BIOS-bootable hybrid image exists only for amd64; arm64 boots UEFI alone.
if [[ "$ARCH" == amd64 ]]; then
    IMAGE=iso-hybrid
    OPTIONS=()
    ISO="live-image-$ARCH.hybrid.iso"
    MIRROR="http://archive.ubuntu.com/ubuntu/"
    SECURITY_MIRROR="http://security.ubuntu.com/ubuntu/"
else
    IMAGE=iso
    OPTIONS=(--bootloaders grub-efi)
    ISO="live-image-$ARCH.iso"
    MIRROR="http://ports.ubuntu.com/ubuntu-ports/"
    SECURITY_MIRROR="http://ports.ubuntu.com/ubuntu-ports/"
fi

# Configure Ubuntu 26.10 (stonking) updates and security archives for this arch.
cat > config/archives/ubuntu-updates.list << EOF
deb $MIRROR stonking-updates main restricted universe multiverse
deb $SECURITY_MIRROR stonking-security main restricted universe multiverse
EOF

lb clean --purge || true

# Use Debian live-build mode with Ubuntu 26.10 mirrors so the image uses
# live-boot (/run/live/medium/live/filesystem.squashfs) which cutefish-installer expects.
lb config \
    --mode debian \
    --distribution stonking \
    --parent-distribution stonking \
    --architecture "$ARCH" \
    --binary-image "$IMAGE" \
    "${OPTIONS[@]}" \
    --mirror-bootstrap "$MIRROR" \
    --mirror-chroot "$MIRROR" \
    --mirror-binary "$MIRROR" \
    --security false \
    --updates false \
    --keyring-packages ubuntu-keyring \
    --linux-packages linux-image \
    --linux-flavours generic \
    --archive-areas "main restricted universe multiverse" \
    --apt-recommends false \
    --debootstrap-options "--include=ca-certificates" \
    --iso-application "UFish 26.10" \
    --iso-publisher "UFish" \
    --iso-volume "UFish 26.10" \
    --bootappend-live "boot=live components quiet loglevel=3 splash plymouth.force-scale=1 username=ufish hostname=ufish nouveau.atomic=1"

# Keep ISO well under GitHub Releases' 2 GiB single-file limit (linux-firmware is large).
export MKSQUASHFS_OPTIONS="${MKSQUASHFS_OPTIONS:--comp xz}"

lb build

if [[ ! -f "$ISO" ]]; then
    echo "Expected ISO was not produced: $ISO" >&2
    exit 1
fi

NAME="${1:-ufish-26.10-$ARCH}"
mv "$ISO" "$NAME.iso"
if [[ -f "live-image-$ARCH.packages" ]]; then
    mv "live-image-$ARCH.packages" "$NAME.packages"
fi
