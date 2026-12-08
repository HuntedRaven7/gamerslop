# Reboot once into the Easy Anti-Cheat boot entry.
eac-boot:
    #!/usr/bin/bash
    sudo /usr/bin/eac-setup boot

# Check the Easy Anti-Cheat boot requirements.
eac-status:
    #!/usr/bin/bash
    sudo /usr/bin/eac-status

# Install ProtonPlus from Flathub for managing Proton builds.
get-protonplus:
    #!/usr/bin/bash
    flatpak install -y flathub com.vysp3r.ProtonPlus

# Upgrade the bootc image and installed Flatpaks.
update:
    #!/usr/bin/bash
    set -euo pipefail
    sudo bootc upgrade
    flatpak update --system --noninteractive
    flatpak update --user --noninteractive || true
