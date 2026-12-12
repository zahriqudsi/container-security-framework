#!/usr/bin/env bash
# Phase P4 - replace the insecure baseline with the framework deployment:
#  namespace with Pod Security "restricted", Kyverno Gate 2 policy,
#  hardened app (signed image, least privilege, seccomp), default-deny network policies.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "==> Removing the baseline deployment (incl. the cluster-admin binding)"
kubectl delete -f k8s/baseline/app.yaml --ignore-not-found --wait=true
kubectl wait --for=delete namespace/demo --timeout=180s 2>/dev/null || true

echo "==> Creating the hardened namespace (Pod Security: restricted)"
kubectl apply -f k8s/framework/00-namespace.yaml

echo "==> Applying the Gate 2 Kyverno policy"
kubectl apply -f k8s/policies/
sleep 15
kubectl get imagevalidatingpolicies

echo "==> Deploying the hardened application and network policies"
kubectl apply -f k8s/framework/10-app.yaml -f k8s/framework/20-network-policies.yaml
kubectl -n demo rollout status deployment/demo-app --timeout=300s

echo
kubectl -n demo get pods,svc,networkpolicies
echo
echo "Running image (Kyverno rewrites tags to digests):"
kubectl -n demo get pod -l app=demo-app -o jsonpath='{.items[0].spec.containers[0].image}{"\n"}'
echo
echo "Framework deployed. Take a screenshot of the output above for the report."
