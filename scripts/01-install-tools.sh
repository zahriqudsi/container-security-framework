#!/usr/bin/env bash
# Phase P2 - install Docker, k3s, kubectl and Helm on Ubuntu 24.04 (lab VM only)
set -euo pipefail

echo "==> Updating system packages"
sudo apt-get update -y
sudo apt-get install -y curl git jq ca-certificates

if ! command -v docker >/dev/null 2>&1; then
  echo "==> Installing Docker"
  curl -fsSL https://get.docker.com | sudo sh
  sudo usermod -aG docker "$USER"
fi

if ! command -v k3s >/dev/null 2>&1; then
  echo "==> Installing k3s (includes kubectl and a NetworkPolicy controller)"
  curl -sfL https://get.k3s.io | sh -s - --write-kubeconfig-mode 644 --disable traefik --disable servicelb --kubelet-arg=fail-swap-on=false
fi
mkdir -p "$HOME/.kube"
cp /etc/rancher/k3s/k3s.yaml "$HOME/.kube/config"
chmod 600 "$HOME/.kube/config"

if ! command -v helm >/dev/null 2>&1; then
  echo "==> Installing Helm"
  curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
fi

echo "==> Waiting for the node to be Ready"
kubectl wait --for=condition=Ready node --all --timeout=180s

mkdir -p results
{
  echo "# Tool versions (recorded $(date '+%Y-%m-%d %H:%M'))"
  echo
  echo '```'
  echo "OS:      $(. /etc/os-release && echo "$PRETTY_NAME")"
  echo "Kernel:  $(uname -r)"
  echo "Docker:  $(sudo docker --version)"
  echo "k3s:     $(k3s --version | head -1)"
  echo "kubectl: $(kubectl version --client 2>/dev/null | head -1)"
  echo "Helm:    $(helm version --short)"
  echo '```'
} > results/tool-versions.md

cat results/tool-versions.md
echo
echo "Done. Log out and log back in (or run 'newgrp docker') so Docker works without sudo."
