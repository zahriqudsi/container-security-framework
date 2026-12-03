# Container Security Framework (KU Top-up Project, E313136)

Automated, open-source DevSecOps framework that secures containerised
applications on Kubernetes from build to runtime.

> LAB USE ONLY. Every attack script in this repository targets only the
> local, isolated lab cluster. Never run them against any system you do not own.

## Repository layout

| Folder | Contents |
|---|---|
| `app/` | Sample Flask application and its (deliberately insecure) Dockerfile |
| `k8s/baseline/` | Baseline deployment with NO security controls |
| `attacks/` | Attack scenarios A1-A5 (MITRE ATT&CK Containers matrix) |
| `scripts/` | Setup, baseline run and clean-up scripts |
| `results/` | Generated results (baseline now, framework later) |
| `docs/` | Notes and screenshots for the reports |
| `.github/workflows/` | CI pipeline (added in phase P3) |

## Phase P2: lab set-up and baseline

Run these inside the Ubuntu 24.04 lab VM, from the repository root:

```bash
bash scripts/01-install-tools.sh      # Docker, k3s, kubectl, Helm (log out/in afterwards)
bash scripts/02-deploy-baseline.sh    # build image, deploy app with no controls
bash scripts/03-run-baseline-attacks.sh   # run A1-A5, write results/baseline-<date>.md
bash scripts/04-kube-bench.sh         # CIS benchmark baseline
bash scripts/99-cleanup-attacks.sh    # remove attack pods and namespace
```

## Attack scenarios

| ID | Scenario | MITRE ATT&CK technique |
|---|---|---|
| A1 | Privileged pod mounting the host file system | T1610, T1611 |
| A2 | Unsigned image with known vulnerabilities | T1204.003 |
| A3 | Interactive shell inside a running container | T1609 |
| A4 | Read secrets with an over-privileged service account token | T1552.007 |
| A5 | Access a service in another namespace | T1613 |
