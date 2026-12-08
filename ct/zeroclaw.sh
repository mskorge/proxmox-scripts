#!/usr/bin/env bash
# Where install/ and the container's `update` command fetch these scripts from.
export COMMUNITY_SCRIPTS_URL="${COMMUNITY_SCRIPTS_URL:-https://raw.githubusercontent.com/mskorge/proxmox-scripts/main}"
_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")
# Copyright (c) 2021-2026 community-scripts ORG
# Author: skorge
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://github.com/zeroclaw-labs/zeroclaw

APP="ZeroClaw"
var_tags="${var_tags:-ai;assistant}"
var_cpu="${var_cpu:-2}"
var_ram="${var_ram:-2048}"
var_disk="${var_disk:-15}"
var_os="${var_os:-ubuntu}"
var_version="${var_version:-24.04}"
var_arm64="${var_arm64:-yes}"
var_unprivileged="${var_unprivileged:-1}"

header_info "$APP"
variables
color
catch_errors

update_deb_based() {
  if [[ ! -x /opt/zeroclaw/zeroclaw ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi
  if check_for_gh_release "zeroclaw" "zeroclaw-labs/zeroclaw"; then
    msg_info "Stopping Service"
    systemctl stop zeroclaw
    msg_ok "Stopped Service"

    # All state lives in /var/lib/zeroclaw, so /opt/zeroclaw can be wiped.
    CLEAN_INSTALL=1 fetch_and_deploy_gh_release "zeroclaw" "zeroclaw-labs/zeroclaw" "prebuild" "latest" "/opt/zeroclaw" "zeroclaw-$(arch_resolve "x86_64" "aarch64")-unknown-linux-gnu.tar.gz"

    msg_info "Starting Service"
    systemctl start zeroclaw
    msg_ok "Started Service"
    msg_ok "Updated successfully!"
  fi
}

function update_script() {
  header_info
  check_container_storage
  check_container_resources
  run_os_update
}

start
build_container
description

msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Access it using the following URL:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}:42617${CL}"
echo -e "${INFO}${YW}Get the pairing code from the Proxmox host:${CL}"
echo -e "${TAB}${BGN}pct exec ${CTID} -- /usr/local/bin/zeroclaw gateway get-paircode${CL}"
