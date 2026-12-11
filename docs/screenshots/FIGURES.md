# Phase P3 – Secure CI pipeline (Gate 1) – screenshot captions

| File | Figure title (caption) | Report section |
|---|---|---|
| fig1-p3-baseline-pipeline-summary.png | Figure 1: Secure pipeline result for the baseline image (python:3.8) – the severity gate failed, so the image was not pushed or signed | 5 Validation |
| fig2-p3-baseline-gate-trivy-212.png | Figure 2: Trivy severity gate blocking the baseline image – 212 fixable critical vulnerabilities in Debian 12.7 OS packages (e.g. CVE-2025-53014, ImageMagick heap buffer overflow) | 5 Validation |
| fig3-p3-baseline-skipped-steps.png | Figure 3: After the gate failed, the SBOM, push, signing, attestation and verification stages were skipped | 4 Implementation / 5 Validation |
| fig4-p3-hardened-pipeline-summary.png | Figure 4: Secure pipeline result for the hardened image (python:3.13-slim) – 0 critical vulnerabilities; the image was pushed, signed and verified in 53 s | 5 Validation |
| fig5-p3-hardened-gate-passed.png | Figure 5: All pipeline stages passed for the hardened image; the severity gate found no fixable critical vulnerabilities (Debian 13.8, 87 OS packages) | 4 Implementation / 5 Validation |
| fig6-p3-hardened-cosign-verified.png | Figure 6: Cosign keyless signature verified for the hardened image (claims validated, transparency log entry checked, certificate verified) | 5 Validation |
| appendix-p3-baseline-run-fullpage.png | Figure A1: Full GitHub Actions run page for the baseline image (run #4) | Appendix |

Note: renumber the figures to match the order they appear in your report.
| fig7-p3-cosign-verify-laptop.png | Figure 7: Independent verification of the image signature and SBOM attestation on the lab machine using Cosign v3.1.6 | 5 Validation |
