#!/usr/bin/env bash
# Phase P3 - verify, from the lab machine, that a pipeline image is signed
# and has an SBOM attestation.  Usage: bash scripts/05-verify-image.sh <image@sha256:...>
set -euo pipefail
cd "$(dirname "$0")/.."
REF="${1:?usage: $0 ghcr.io/<owner>/demo-app@sha256:<digest>}"
REPO="${GITHUB_REPO:-zahriqudsi/container-security-framework}"
ID="^https://github.com/${REPO}/"
ISSUER="https://token.actions.githubusercontent.com"
OUT="results/pipeline/verify-$(date +%Y-%m-%d_%H%M).txt"

{
  echo "# Signature verification - $(date)"
  echo "Image: $REF"
  echo
  echo "== cosign verify =="
  cosign verify "$REF" --certificate-identity-regexp "$ID" --certificate-oidc-issuer "$ISSUER" \
    | jq '.[0].optional | {Issuer, Subject, githubWorkflowRef, githubWorkflowSha}'
  echo
  echo "== cosign verify-attestation (SBOM) =="
  cosign verify-attestation "$REF" --type spdxjson \
    --certificate-identity-regexp "$ID" --certificate-oidc-issuer "$ISSUER" \
    | jq -r '.payload' | base64 -d | jq '{predicateType, packages: (.predicate.packages | length)}'
} 2>&1 | tee "$OUT"
echo; echo "Saved to $OUT"
