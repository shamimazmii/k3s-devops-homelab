#!/usr/bin/env bash
set -euo pipefail

NODE_IP="${1:-}"
HOSTNAME="${2:-flask-demo.local}"

if [ -z "$NODE_IP" ]; then
  echo "Usage: $0 <k3s-node-ip> [ingress-hostname]"
  echo "Example: $0 192.168.1.31 flask-demo.local"
  exit 1
fi

for i in $(seq 1 20); do
  curl -s -H "Host: ${HOSTNAME}" "http://${NODE_IP}/api" | jq -r '.hostname'
done | sort | uniq -c
