# Proxmox scripts

Container scripts built on the [community-scripts](https://github.com/community-scripts/ProxmoxVE) framework.

## ZeroClaw

Creates an unprivileged Ubuntu 24.04 container running [ZeroClaw](https://github.com/zeroclaw-labs/zeroclaw) as a non-root systemd service. Run on the Proxmox host as root:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/mskorge/proxmox-scripts/main/ct/zeroclaw.sh)"
```

Get the pairing code, then open `http://<container-ip>:42617`:

```bash
pct exec <CTID> -- /usr/local/bin/zeroclaw gateway get-paircode
```

Run `update` inside the container to upgrade.
