#!/usr/bin/env bash
set -euo pipefail

for moddir in /usr/lib/modules/*; do
    [[ -d "$moddir/kernel" ]] || continue
    kver=$(basename "$moddir")
    pkgbase=$(cat "$moddir/pkgbase" 2>/dev/null || echo "$kver")
    dracut --force --no-hostonly --reproducible --zstd --kver "$kver" \
        "/boot/initramfs-$pkgbase.img"
done

systemctl enable systemd-networkd systemd-resolved systemd-timesyncd
systemctl disable sddm.service || true
systemctl enable --force plasmalogin.service
systemctl enable gamerslop-eac-setup.service
systemctl enable tuned.service tuned-ppd.service scx_loader.service
systemctl enable flatpark-filter-copy.path
systemctl enable dmemcg-booster-system.service
systemctl --global enable dmemcg-booster-user.service
systemctl enable tailscaled.service
systemctl enable amethyst-setup.service
systemctl mask systemd-firstboot.service
ldconfig
