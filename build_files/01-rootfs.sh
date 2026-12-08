#!/usr/bin/env bash
set -euo pipefail

# Adapted from bootcrew/mono: only writable state belongs in /etc and /var.
rm -rf /boot /home /root /usr/local /srv /opt /mnt
find /var -mindepth 1 -maxdepth 1 ! -name cache -exec rm -rf {} +

mkdir -p /sysroot /boot /usr/lib/ostree \
    /var/cache/pacman/pkg /var/home /var/roothome /var/srv /var/opt /var/mnt /var/usrlocal

ln -sT sysroot/ostree /ostree
ln -sT var/roothome /root
ln -sT var/srv /srv
ln -sT var/opt /opt
ln -sT var/mnt /mnt
ln -sT var/home /home
ln -sT ../var/usrlocal /usr/local

printf "d /var/opt 0755 root root -\nd /var/home 0755 root root -\nd /var/srv 0755 root root -\nd /var/mnt 0755 root root -\nd /var/usrlocal 0755 root root -\nd /var/roothome 0700 root root -\nd /run/media 0755 root root -\n" \
    > /usr/lib/tmpfiles.d/gamerslop-base-dirs.conf
printf '[composefs]\nenabled = yes\n[sysroot]\nreadonly = true\n' > /usr/lib/ostree/prepare-root.conf

echo uninitialized > /etc/machine-id
ln -sf /usr/share/zoneinfo/UTC /etc/localtime

# systemd-networkd ignores every NIC without at least one .network file.
printf '[Match]\nType=ether\n\n[Network]\nDHCP=yes\n' > /usr/lib/systemd/network/20-wired.network
# /etc/resolv.conf is bind-mounted by container runtimes, so use tmpfiles.d.
printf 'L! /etc/resolv.conf - - - - /run/systemd/resolve/stub-resolv.conf\n' > /usr/lib/tmpfiles.d/resolv-conf.conf
