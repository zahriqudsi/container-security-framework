#!/usr/bin/env bash
# Phase P4 - install Kyverno (admission controller for Gate 2).
# Only the admission controller is enabled to save memory on the 8 GB lab machine;
# the background, cleanup and reports controllers are not needed for validation.
set -euo pipefail
cd "$(dirname "$0")/.."
CHART_VERSION="${KYVERNO_CHART_VERSION:-3.10.0}"

helm repo add kyverno https://kyverno.github.io/kyverno/ >/dev/null 2>&1 || true
helm repo update kyverno
helm upgrade --install kyverno kyverno/kyverno \
  --namespace kyverno --create-namespace \
  --version "$CHART_VERSION" \
  --set admissionController.replicas=1 \
  --set backgroundController.enabled=false \
  --set cleanupController.enabled=false \
  --set reportsController.enabled=false \
  --wait --timeout 10m

kubectl -n kyverno get pods
mkdir -p results/framework
{
  echo "# Kyverno install ($(date '+%Y-%m-%d %H:%M'))"
  echo
  echo '```'
  helm list -n kyverno
  echo
  kubectl -n kyverno get pods
  echo '```'
} > results/framework/kyverno-install.md
echo "Kyverno installed. Recorded in results/framework/kyverno-install.md"
