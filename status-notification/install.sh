#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo cp "${SCRIPT_DIR}/server-status-start.service" /etc/systemd/system/
sudo cp "${SCRIPT_DIR}/server-status-stop.service" /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable server-status-start.service server-status-stop.service
systemctl is-enabled server-status-start.service server-status-stop.service
