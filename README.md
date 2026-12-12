# Container Security Framework (KU Top-up Project, E313136)

Automated, open-source DevSecOps framework that secures containerised
applications on Kubernetes from build to runtime.

> LAB USE ONLY. Every attack script in this repository targets only the
> local, isolated lab cluster. Never run them against any system you do not own.

## Repository layout

| Folder | Contents |
|---|---|
| `app/` | Sample Flask app: `Dockerfile` (hardened) and `Dockerfile.baseline` (deliberately insecure) |
| `k8s/baseline/` | Baseline deployment with NO security controls |
| `attacks/` | Attack scenarios A1-A5 (MITRE ATT&CK Containers matrix) |
| `scripts/` | Setup, baseline run and clean-up scripts |
| `results/` | Generated results (baseline now, framework later) |
| `docs/` | Notes and screenshots for the reports |
| `.github/workflows/` | Secure CI pipeline `secure-build.yml` (phase P3) |

## Phase P2: lab set-up and baseline

Run these on the Ubuntu lab machine, from the repository root:

```bash
bash scripts/01-install-tools.sh      # Docker, k3s, kubectl, Helm (log out/in afterwards)
bash scripts/02-deploy-baseline.sh    # build image, deploy app with no controls
bash scripts/03-run-baseline-attacks.sh   # run A1-A5, write results/baseline-<date>.md
bash scripts/04-kube-bench.sh         # CIS benchmark baseline
bash scripts/99-cleanup-attacks.sh    # remove attack pods and namespace
```

## Phase P3: secure CI pipeline (Gate 1)

`.github/workflows/secure-build.yml` runs on every push to `app/**`:

| Stage | Tool | Blocks the pipeline when |
|---|---|---|
| Dockerfile lint | Hadolint | an error-level rule fails (warnings are reported) |
| Secret scan | Gitleaks (full history) | any secret is found (dummy lab data is allowlisted) |
| Build | Docker | the build fails |
| Vulnerability scan + gate | Trivy | a fixable CRITICAL vulnerability is found |
| SBOM | Syft (SPDX JSON) | - |
| Push | GitHub Container Registry | - (only reached when every gate passed) |
| Sign + attest | Cosign keyless (GitHub OIDC) | signing or verification fails |

A `plain-build` job builds the same image with no checks, so the pipeline
overhead (measure 5) is the difference between the two times. Evidence
(reports, SBOM, summary) is uploaded as a workflow artifact on every run.

Run it manually from **Actions -> secure-build -> Run workflow** and pick
`Dockerfile.baseline` to show the gate blocking the insecure image.

## Phase P4: admission control and cluster hardening (Gate 2)

| Control | File | Stops |
|---|---|---|
| Kyverno `ImageValidatingPolicy`: only images signed by this repo's `secure-build` workflow (keyless, GitHub OIDC) with a signed SPDX SBOM | `k8s/policies/verify-signed-images.yaml` | A2 unsigned / third-party images |
| Pod Security Admission `restricted` on the `demo` namespace | `k8s/framework/00-namespace.yaml` | A1 privileged pod, hostPath, root |
| Least-privilege service account, no token mounted | `k8s/framework/10-app.yaml` | A4 secret theft |
| Non-root, read-only root FS, drop ALL capabilities, RuntimeDefault seccomp, limits | `k8s/framework/10-app.yaml` | container breakout, resource abuse |
| Default-deny network policies | `k8s/framework/20-network-policies.yaml` | A5 lateral movement |
| k3s CIS settings (1.2.30, 4.2.4) | `k8s/hardening/k3s-cis.yaml` | kube-bench FAILs |

Run order: `06-install-kyverno.sh` -> `07-deploy-framework.sh` -> `09-test-gate2.sh`
-> `08-k3s-hardening.sh` -> `03-run-baseline-attacks.sh framework` -> kube-bench.

## Attack scenarios

| ID | Scenario | MITRE ATT&CK technique |
|---|---|---|
| A1 | Privileged pod mounting the host file system | T1610, T1611 |
| A2 | Unsigned image with known vulnerabilities | T1204.003 |
| A3 | Interactive shell inside a running container | T1609 |
| A4 | Read secrets with an over-privileged service account token | T1552.007 |
| A5 | Access a service in another namespace | T1613 |
