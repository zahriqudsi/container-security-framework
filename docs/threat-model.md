# Threat model and control set (Objective 1)

| Lifecycle stage | Threat | Source | Planned control |
|---|---|---|---|
| Build | Vulnerable base images and dependencies | NIST SP 800-190; Shu, Gu and Enck (2017) | Trivy/Grype scan + severity gate |
| Build | Secrets committed to code | NIST SP 800-190 | Gitleaks |
| Supply chain | Tampered or unsigned images; compromised CI actions | McCarthy (2026); NIST SP 800-190 | Cosign signing, SBOM attestation, actions pinned to digests |
| Deployment | Insecure workload configuration (root, host mounts, privileged) | OWASP Kubernetes Top Ten | Pod Security Admission (restricted), Kyverno policies |
| Deployment | Over-privileged service accounts | OWASP Kubernetes Top Ten; NSA/CISA | Least-privilege RBAC, no token automount |
| Runtime | Lateral movement between namespaces | OWASP Kubernetes Top Ten; NSA/CISA | Default-deny network policies |
| Runtime | Undetected shells, token theft | OWASP Kubernetes Top Ten | Falco rules + Grafana dashboard |
| Cluster | Misconfigured components | CIS Kubernetes Benchmark | kube-bench checks and fixes |
