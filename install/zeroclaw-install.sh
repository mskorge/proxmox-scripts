#!/usr/bin/env bash

# Copyright (c) 2021-2026 community-scripts ORG
# Author: skorge
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://github.com/zeroclaw-labs/zeroclaw

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

setup_deb_based() {
  fetch_and_deploy_gh_release "zeroclaw" "zeroclaw-labs/zeroclaw" "prebuild" "latest" "/opt/zeroclaw" "zeroclaw-$(arch_resolve "x86_64" "aarch64")-unknown-linux-gnu.tar.gz"

  msg_info "Creating Service User"
  # Needs a real shell: ZeroClaw's shell tool runs commands through the login
  # shell, so nologin would break it. The account has no password (locked).
  useradd --system --user-group --home-dir /var/lib/zeroclaw --shell /bin/bash zeroclaw
  install -d -o zeroclaw -g zeroclaw -m 0750 /var/lib/zeroclaw
  msg_ok "Created Service User"

  msg_info "Creating CLI Wrapper"
  # Always run the CLI as the service user: root would leave root-owned state
  # behind, and /root/.zeroclaw is the community-scripts version file.
  cat <<'EOF' >/usr/local/bin/zeroclaw
#!/usr/bin/env bash
bin="/opt/zeroclaw/$(basename "$0")"
if [[ "$(id -un)" == "zeroclaw" ]]; then
  exec "$bin" "$@"
elif [[ $EUID -ne 0 ]]; then
  echo "Run this as root or as the zeroclaw user." >&2
  exit 1
fi
cd /var/lib/zeroclaw || exit 1
exec runuser -u zeroclaw -- env HOME=/var/lib/zeroclaw "$bin" "$@"
EOF
  chmod 755 /usr/local/bin/zeroclaw
  ln -sf zeroclaw /usr/local/bin/zerocode
  msg_ok "Created CLI Wrapper"

  msg_info "Creating Service"
  cat <<'EOF' >/etc/systemd/system/zeroclaw.service
[Unit]
Description=ZeroClaw AI Agent
Documentation=https://github.com/zeroclaw-labs/zeroclaw
Wants=network-online.target
After=network-online.target

[Service]
Type=simple
User=zeroclaw
Group=zeroclaw
UMask=0077
WorkingDirectory=/var/lib/zeroclaw
Environment=HOME=/var/lib/zeroclaw
Environment=ZEROCLAW_gateway__allow_public_bind=true
ExecStart=/opt/zeroclaw/zeroclaw daemon --host 0.0.0.0
Restart=always
RestartSec=3
NoNewPrivileges=true

[Install]
WantedBy=multi-user.target
EOF
  systemctl enable -q --now zeroclaw
  msg_ok "Created Service"

  msg_info "Waiting for ZeroClaw"
  local healthy=""
  for _ in {1..60}; do
    if curl -fs --max-time 2 -o /dev/null http://127.0.0.1:42617/health; then
      healthy=1
      break
    fi
    sleep 1
  done
  if [[ -z "$healthy" ]]; then
    msg_warn "ZeroClaw is not answering yet, check: journalctl -u zeroclaw"
  else
    msg_ok "ZeroClaw is running"
  fi
}

run_os_setup

motd_ssh
customize
cleanup_lxc
