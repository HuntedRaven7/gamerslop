# Build locally with the same arguments CI uses.
build:
    podman build --build-arg FLAVOR=base -t gamerslop:base .

build-nvidia:
    podman build --build-arg FLAVOR=nvidia -t gamerslop:nvidia .

check:
    bash -n build_files/*.sh
    bash -n system_files/usr/libexec/gamerslop-anime-game-launchers system_files/usr/bin/ujust system_files/usr/bin/powerprofilesctl
    just --justfile system_files/usr/share/gamerslop/justfile --list >/dev/null
    bash -n pkgs/*/PKGBUILD
    sha256sum -c checksums/flatpak-remotes.sha256
    just --list >/dev/null
