#!/usr/bin/env bash
# Remove all attack-simulation resources from the lab cluster.
set -uo pipefail
cd "$(dirname "$0")/.."
kubectl delete -f attacks/a1-privileged-pod.yaml --ignore-not-found
kubectl delete -f attacks/a2-unsigned-pod.yaml --ignore-not-found
kubectl delete -f attacks/a5-probe-pod.yaml --ignore-not-found
echo "Attack resources removed."
