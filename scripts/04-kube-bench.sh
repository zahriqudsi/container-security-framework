#!/usr/bin/env bash
# Run kube-bench (CIS Kubernetes Benchmark) and save the report.
# Usage: bash scripts/04-kube-bench.sh [label]   (default label: baseline)
set -euo pipefail
cd "$(dirname "$0")/.."
LABEL="${1:-baseline}"
OUT="results/kube-bench-${LABEL}-$(date '+%Y-%m-%d_%H%M').txt"

kubectl delete job kube-bench --ignore-not-found >/dev/null
kubectl apply -f https://raw.githubusercontent.com/aquasecurity/kube-bench/main/job.yaml
kubectl wait --for=condition=complete job/kube-bench --timeout=300s
kubectl logs job/kube-bench > "$OUT"
kubectl delete job kube-bench >/dev/null

echo "Report saved to $OUT"
echo "Summary:"
grep -E "checks (PASS|FAIL|WARN|INFO)" "$OUT" || tail -20 "$OUT"
echo
echo "Note: on k3s some checks may not apply. If the results look wrong, see the"
echo "kube-bench documentation for running it with the k3s benchmark."
