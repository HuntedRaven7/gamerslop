#!/usr/bin/env bash
set -euo pipefail

# Build the vendored PKGBUILDs into this image. No signed pacman repo,
# no release upload: the packages are installed straight from makepkg output.
build_deps=(
    base-devel cargo clang go go-md2man just meson rust sudo
    glib2 glibc libelf openssl-3 ostree skopeo zlib zstd
)
pacman -S --noconfirm --needed "${build_deps[@]}"

useradd -m builder
printf 'builder ALL=(ALL) NOPASSWD:ALL\n' > /etc/sudoers.d/builder
chmod 440 /etc/sudoers.d/builder
chown -R builder:builder /pkgs /var/cache/pacman/pkg

for name in bootc uupd homebrew brew-proxy bpfrag; do
    pkgdir="/pkgs/$name"
    (cd "$pkgdir" && sudo -u builder makepkg --noconfirm --clean)
    pacman -U --noconfirm --needed "$pkgdir"/*.pkg.tar.zst
done
