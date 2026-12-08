#!/usr/bin/env bash
set -euo pipefail

# Keep pacman's mutable database under /usr so it survives bootc's read-only root.
grep "= */var" /etc/pacman.conf | sed "/= *\/var/s/.*=// ; s/ //" |
    xargs -n1 sh -c \
        'mkdir -p "/usr/lib/sysimage/$(dirname $(echo $1 | sed "s@/var/@@"))" && \
        mv -v "$1" "/usr/lib/sysimage/$(echo "$1" | sed "s@/var/@@")"' '' >/dev/null

sed -i -e "/= *\/var/ s/^#//" -e "s@= */var@= /usr/lib/sysimage@g" -e "/DownloadUser/d" /etc/pacman.conf
# The runner's pacman cache is mounted here during builds; do not relocate it.
sed -i -e 's|^CacheDir = .*|CacheDir = /var/cache/pacman/pkg|' /etc/pacman.conf
sed -i '/^#\[multilib\]/,+1 s/^#//' /etc/pacman.conf
mkdir -p /var/cache/pacman/pkg

pacman-key --init
pacman-key --populate archlinux

for _ in 1 2 3; do
    pacman-key --recv-keys F3B607488DB35A47 --keyserver keyserver.ubuntu.com && break
    sleep 3
done
pacman-key --lsign-key F3B607488DB35A47

# Bootstrap keyring and mirrorlists with an isolated config, then put the
# CachyOS repos ahead of core/extra so their versioned dependencies resolve.
bootstrap_conf=$(mktemp)
cat > "$bootstrap_conf" <<'EOF'
[options]
DBPath = /usr/lib/sysimage/lib/pacman
CacheDir = /var/cache/pacman/pkg
SigLevel = Required DatabaseOptional

[cachyos]
Server = https://mirror.cachyos.org/repo/$arch/cachyos

[core]
Include = /etc/pacman.d/mirrorlist
[extra]
Include = /etc/pacman.d/mirrorlist
EOF
pacman --config "$bootstrap_conf" -Sy --noconfirm archlinux-keyring cachyos-keyring cachyos-mirrorlist cachyos-v3-mirrorlist
rm -f "$bootstrap_conf"

sed -i '/^\[options\]/a DisableSandboxNetwork' /etc/pacman.conf

pacman_conf=$(mktemp)
cat > "$pacman_conf" <<'EOF'
[cachyos-v3]
Include = /etc/pacman.d/cachyos-v3-mirrorlist
[cachyos-core-v3]
Include = /etc/pacman.d/cachyos-v3-mirrorlist
[cachyos-extra-v3]
Include = /etc/pacman.d/cachyos-v3-mirrorlist
[cachyos]
Include = /etc/pacman.d/cachyos-mirrorlist

EOF
cat /etc/pacman.conf >> "$pacman_conf"
mv "$pacman_conf" /etc/pacman.conf

pacman -Syu --noconfirm
