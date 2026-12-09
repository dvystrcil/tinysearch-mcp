#!/usr/bin/env bash
# Both renders (overlays/ = stock, fork/) must label their Service
# app.kubernetes.io/part-of=homelab-mcp. homelab bin/mcp-trust-audit.py finds
# MCP servers by that label, or by "mcp" in the Service or namespace name.
# tinysearch/tinysearch has neither name, so until this label the weekly
# audit never ran initialize + tools/list against it: a broken handshake
# here would go unnoticed (homelab#932 is that failure on other servers).
# Run from the repo root: tests/validate-mcp-discovery.sh
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
for dir in overlays fork; do
  label=$(kubectl kustomize "$dir" | python3 -c '
import sys, yaml
for d in yaml.safe_load_all(sys.stdin):
    if d and d["kind"] == "Service" and d["metadata"]["name"] == "tinysearch":
        print((d["metadata"].get("labels") or {}).get("app.kubernetes.io/part-of", ""))
')
  if [ "$label" = "homelab-mcp" ]; then
    echo "ok   $dir: Service tinysearch part-of=homelab-mcp"
  else
    echo "FAIL $dir: Service tinysearch part-of='$label', want homelab-mcp"; fail=1
  fi
done
exit $fail
