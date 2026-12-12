#!/usr/bin/env bash
# Phase P4 - test Gate 2 (Kyverno) directly.
# Three pods that all comply with Pod Security "restricted", so only the image
# signature decides whether they are admitted.
set -uo pipefail
cd "$(dirname "$0")/.."
STAMP="$(date '+%Y-%m-%d_%H%M')"
mkdir -p results/framework
OUT="results/framework/gate2-test-${STAMP}.md"
LOG="results/framework/gate2-test-${STAMP}.log"
: > "$LOG"
SIGNED="ghcr.io/zahriqudsi/demo-app@sha256:65bd19e2950a58fd512786f1ab5db1a0676498e4e21820f677ccca7e3d9fe8bb"
ROWS=()

try_pod() {  # name image pullPolicy expected
  local name="$1" image="$2" pull="$3" expected="$4" result
  echo -e "\n===== $name ($image) =====" | tee -a "$LOG"
  if cat <<YAML | kubectl apply -f - >>"$LOG" 2>&1
apiVersion: v1
kind: Pod
metadata:
  name: $name
  namespace: demo
  labels: {purpose: gate2-test}
spec:
  automountServiceAccountToken: false
  securityContext:
    runAsNonRoot: true
    runAsUser: 10001
    seccompProfile: {type: RuntimeDefault}
  containers:
    - name: c
      image: $image
      imagePullPolicy: $pull
      command: ["sleep", "3600"]
      securityContext:
        allowPrivilegeEscalation: false
        capabilities: {drop: ["ALL"]}
YAML
  then result="Admitted"; else result="Denied"; fi
  local mark="as expected"; [ "$result" = "$expected" ] || mark="UNEXPECTED"
  ROWS+=("| $name | \`$image\` | $result | $expected | $mark |")
  kubectl -n demo delete pod "$name" --ignore-not-found --wait=false >/dev/null 2>&1
}

try_pod g2-unsigned-baseline "demo-app:baseline" Never  Denied
try_pod g2-third-party       "busybox:1.36"      IfNotPresent Denied
try_pod g2-signed-pipeline   "$SIGNED"           IfNotPresent Admitted

{
  echo "# Gate 2 admission test (${STAMP})"
  echo
  echo "| Test pod | Image | Result | Expected | Check |"
  echo "|---|---|---|---|---|"
  printf '%s\n' "${ROWS[@]}"
  echo
  echo "Denial messages: \`${LOG}\`"
} > "$OUT"
echo; cat "$OUT"
echo; echo "Denial messages:"; grep -iE "denied|gate 2|signature|forbidden" "$LOG" | head -20
echo; echo "Results written to $OUT"
