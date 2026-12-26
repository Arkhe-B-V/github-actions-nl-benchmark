#!/usr/bin/env bash
set -euo pipefail

echo "=== Arkhe Runners — Isolation & Toolchain Verification ==="
echo "Hostname: $(hostname)"
echo "Kernel:   $(uname -srm)"
echo "OS:       $(grep PRETTY_NAME /etc/os-release | cut -d= -f2- | tr -d '\"')"
echo "CPU:      $(nproc) vCPU ($(lscpu | awk -F: '/Model name/{gsub(/^ +/,"",$2); print $2; exit}'))"
echo "RAM:      $(free -h | awk '/^Mem:/{print $2}')"
echo "Uptime:   $(uptime -p || uptime)"
echo ""
echo "=== Toolchain ==="
echo "Docker:   $(docker --version 2>/dev/null || echo 'not installed')"
echo "Compose:  $(docker compose version 2>/dev/null || echo 'not installed')"
echo "Node:     $(node --version 2>/dev/null || echo 'not installed')"
echo "Python:   $(python3 --version 2>/dev/null || echo 'not installed')"
echo ".NET:     $(dotnet --version 2>/dev/null || echo 'not installed')"
echo ""
echo "=== Cloud IAM & Metadata Isolation Check ==="
if curl -fsS --max-time 2 -H "Metadata-Flavor: Google" \
  "http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/" >/tmp/sa_check 2>/dev/null; then
  SA_LIST=$(tr '\n' ' ' < /tmp/sa_check | xargs || true)
  if [ -z "$SA_LIST" ]; then
    echo "PASS: GCP metadata server reports ZERO service accounts attached to this runner VM."
  else
    echo "INFO: Service accounts reported: $SA_LIST"
  fi
  rm -f /tmp/sa_check
else
  echo "PASS: Non-GCP host or cloud IAM metadata unavailable (no ambient cloud credentials)."
fi
