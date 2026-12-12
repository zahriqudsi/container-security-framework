#!/usr/bin/env bash
# Phase P4 - apply the k3s CIS hardening settings and restart k3s.
set -euo pipefail
cd "$(dirname "$0")/.."
sudo mkdir -p /etc/rancher/k3s/config.yaml.d
sudo cp k8s/hardening/k3s-cis.yaml /etc/rancher/k3s/config.yaml.d/90-cis.yaml
echo "==> Restarting k3s with the CIS settings"
sudo systemctl restart k3s
sleep 20
kubectl wait --for=condition=Ready node --all --timeout=180s
kubectl -n kube-system get pods
kubectl -n kyverno get pods
kubectl -n demo get pods
echo "k3s hardened. Re-run kube-bench to confirm 1.2.30 and 4.2.4 now PASS."
