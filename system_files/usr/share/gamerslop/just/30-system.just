# Show journal entries from this boot.
logs-this-boot:
    #!/usr/bin/bash
    journalctl -b

# Show journal entries from the previous boot.
logs-last-boot:
    #!/usr/bin/bash
    journalctl -b -1

# Authenticate this machine with your tailnet.
tailscale-up:
    #!/usr/bin/bash
    sudo /usr/bin/tailscale up
