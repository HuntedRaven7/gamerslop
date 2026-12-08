#!/usr/bin/env bash
set -euo pipefail

packages=(
    base linux-firmware linux-cachyos linux-cachyos-eac
    systemd-boot-cachyos-signed cachyos-eac-signing-key cachyos-settings
    sbctl sbsigntools tpm2-tools efibootmgr openssl
    dracut bubblewrap ostree skopeo podman flatpak
    pipewire pipewire-pulse wireplumber bluez bluez-utils fwupd steam-devices tailscale
    dbus polkit systemd ethtool iw
    tuned tuned-ppd scx-scheds scx-tools
    dmemcg-booster plasma-foreground-booster obs-vkcapture lib32-obs-vkcapture openrgb
    plasma plasma-login-manager konsole
    cachyos-gaming-meta cachyos-gaming-applications proton-cachyos-slr
    wine-cachyos-opt mangohud goverlay gamescope
    gtk4 libadwaita webp-pixbuf-loader libwebp xdg-desktop-portal p7zip
    gstreamer gst-plugins-base gst-plugins-good gst-plugins-bad gst-libav
    vulkan-icd-loader lib32-vulkan-icd-loader bzip2
    lib32-mesa lib32-vulkan-radeon lib32-vulkan-intel lib32-vulkan-mesa-layers
    sunshine obs-studio scx-manager
    libnotify git curl zstd
)

if [[ ${FLAVOR:-base} == nvidia ]]; then
    packages+=(
        nvidia-open nvidia-utils lib32-nvidia-utils
        linux-cachyos-nvidia-open linux-cachyos-eac-nvidia-open
        egl-wayland
    )
fi

pacman -Syu --noconfirm --needed "${packages[@]}"
