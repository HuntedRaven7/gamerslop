# gamerslop

An Arch Linux bootc image for gaming. It uses the CachyOS repositories and kernel, KDE Plasma with Plasma Login Manager (`plasmalogin`) instead of SDDM, and the CachyOS gaming stack. bpfrag is built into the base layer for per-match eBPF network tuning. Both variants carry the Easy Anti-Cheat Linux v2 kernel, the CachyOS-signed systemd-boot, and a first-boot unit that creates the EAC boot entry.

## Variants

| Tag | GPU |
| --- | --- |
| `base` | Mesa, Intel, AMD |
| `nvidia` | Adds `nvidia-open`, `linux-cachyos-nvidia-open`, `linux-cachyos-eac-nvidia-open`, `lib32-nvidia-utils` |

The image is a standard bootc image. Install it with `bootc install to-disk` or rebase an existing bootc system with `bootc switch ghcr.io/HuntedRaven7/gamerslop:base`. Install with the systemd-boot or composefs backend: CachyOS's `eac-setup` needs the EFI system partition mounted at `/boot`.

## Easy Anti-Cheat

Before the first boot, enable TPM 2.0 (fTPM or PTT) and IOMMU (AMD-Vi or VT-d) in firmware. Put Secure Boot into Setup Mode. `gamerslop-eac-setup.service` then runs `eac-setup -y`, which enrolls your own keys, Microsoft's keys and the CachyOS EAC CA, signs your normal kernels, installs the CachyOS-signed systemd-boot, and writes the `CachyOS (EAC)` boot entry. It is idempotent and runs on every boot so kernel updates are repaired.

Afterwards enable Secure Boot in firmware, reboot, and run:

```sh
sudo eac-setup boot    # reboot once into the EAC entry
sudo eac-status        # must end with "All checks passed"
```

Changing Secure Boot keys changes TPM measurements. Have BitLocker recovery keys and LUKS passphrases ready. EAC does not work on the Steam Deck, with DKMS modules in the EAC boot, or with a UKI signed only by your own key. Maxwell, Pascal and Volta GPUs need `linux-cachyos-eac-nvidia-580xx` instead of the open module shipped in the `nvidia` image.

## Power profiles

Bazzite's tuned profiles are ported as `balanced-gamerslop`, `throughput-performance-gamerslop`, `powersave-gamerslop` and two battery variants. `tuned-ppd` maps power profiles to them through `/etc/tuned/ppd.conf`, and the active profile starts at balanced. The performance profile switches sched-ext to gaming mode and powersave to powersave mode. `scx_loader.service` is held back in EAC boots, where lockdown blocks BPF schedulers. Switch profiles with `tuned-adm profile throughput-performance-gamerslop`.

## Flatpaks

Installing `flatpak` brings Arch's pinned Flathub descriptor from `/usr/share/flatpak/remotes.d/`. We also vendor projectbluefin/common's FlatPark descriptor and app filter. `flatpark-filter-copy.path` copies the filter into the system Flatpak repo once it exists, so sandboxed app stores can read it. FlatPark is a third-party remote with its own key; check its policy before relying on it.

## ujust and extras

`ujust --list` shows the image recipes. `ujust anime-game-launchers` installs DW Proton and the three an-anime-team launchers from pinned, checksum-verified release artifacts into `~/.local/share`, `~/.local/bin` and `~/.steam/root/compatibilitytools.d`. It never writes to `/usr`. Other recipes cover EAC boot and status, ProtonPlus, image updates, and boot journals.

The image also carries `obs-vkcapture` and its 32-bit plugin, `openrgb`, `dmemcg-booster` with the Plasma foreground booster, PipeWire and BlueZ, `fwupd`, and HORIPad, Wooting, and Via uinput rules from projectbluefin/common. TCP BBR and MTU probing are set in `/usr/lib/sysctl.d/70-networking.conf`. dmemcg boosting depends on the CachyOS kernel patch set and is a no-op on kernels without it.

`tailscale` is installed and `tailscaled.service` is enabled. Run `ujust tailscale-up` after boot to authenticate; no tailnet keys are baked into the image. The Amethyst Mod Manager remote descriptor is vendored at `/usr/share/flatpak/remotes.d/modmanager-origin.flatpakrepo` with a checksum, and `amethyst-setup.service` installs the app and its 32-bit compatibility runtimes on first boot.

The AUR sources skipped earlier are now vendored under `pkgs/` with Renovate pins: extest, lib32-extest, vkbasalt, bees-git, input-remapper, game-devices-udev, and asusctl with rog-control-center. They are source-only and are not installed by the image build. The two vendor-reset packages are not vendored because they install unsigned kernel modules that cannot load in the EAC boot.

32-bit gaming now has Mesa and the Radeon, Intel, and Mesa-layer Vulkan drivers alongside the existing loader. `sunshine`, `obs-studio`, and `scx-manager` are installed for streaming, capture, and sched-ext control. A `powerprofilesctl` shim maps CachyOS's `game-performance` wrapper to the tuned profiles, switching to throughput-performance-gamerslop for the game and restoring the prior profile afterwards.

## Building

```sh
just build          # base
just build-nvidia   # nvidia
just check          # shell syntax and Justfile parse
```

CI builds both flavors into `ghcr.io/<owner>/<repo>:<flavor>` and pushes on branches other than pull requests. `.github/actions/pacman-cache` restores and saves a runner-side pacman cache that is bind-mounted into the build at `/var/cache/pacman/pkg`. The key is scoped per flavor, so NVIDIA packages never warm the base image cache.

## Packaged in the base layer

`bootc`, `uupd`, `homebrew` and `brew-proxy` are built from the PKGBUILDs in `pkgs/` during the image build with `makepkg`, then installed with `pacman -U`. There is no signed pacman repository, no release upload and no GPG key to configure. `renovate.json5` bumps their `pkgver` pins, so a version change rebuilds the image instead of publishing a package update separately. The configs and PKGBUILDs come from hecknt/arch-bootc-pkgs and Lumaeris/homebrew-arch; the build method is vendored here and does not call their action.

## Caveats

The image has not been booted on hardware from this repository. Package names and CachyOS repo URLs come from the CachyOS wiki and package search and can drift. EAC still depends on firmware state and on Epic's verification, neither of which an image can guarantee.
