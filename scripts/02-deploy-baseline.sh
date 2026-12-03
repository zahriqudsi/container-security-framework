#!/usr/bin/env bash
# Phase P2 - build the baseline image and deploy it with NO security controls
set -euo pipefail
cd "$(dirname "$0")/.."

echo "==> Building baseline image demo-app:baseline"
docker build -t demo-app:baseline -f app/Dockerfile.baseline app/

echo "==> Importing image into k3s (containerd)"
docker save demo-app:baseline | sudo k3s ctr images import -

echo "==> Deploying baseline manifests"
kubectl apply -f k8s/baseline/app.yaml
kubectl -n demo rollout status deployment/demo-app --timeout=180s

echo
kubectl -n demo get pods,svc
echo
echo "Baseline deployed. Take a screenshot of the output above for the report."
