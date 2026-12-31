#!/bin/zsh
# Author: Kuro Shion
# Applies recommended pmset power settings for S0ixStandby Deep Idle sleep.

set -euo pipefail

if [[ $(id -u) -ne 0 ]]; then
  echo "Run with sudo: sudo zsh $0"
  exit 1
fi

pmset -a hibernatemode 0 standby 0 powernap 0 tcpkeepalive 0
echo "Updated pmset settings:"
pmset -g custom | grep -E "hibernatemode|standby|powernap|tcpkeepalive" || true
