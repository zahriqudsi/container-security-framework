# CIS 4.2.4 manual verification (2026-12-12 20:05)

kube-bench reports 4.2.4 as FAIL, but the control is in place:

```
$ sudo cat /etc/rancher/k3s/config.yaml.d/90-cis.yaml
# k3s CIS hardening (phase P4) - fixes the two applicable kube-bench FAILs
#  1.2.30 --service-account-extend-token-expiration=false
#  4.2.4  kubelet --read-only-port=0
# (1.2.26 --etcd-cafile is not applicable: this k3s server uses SQLite, not etcd)
# Installed as /etc/rancher/k3s/config.yaml.d/90-cis.yaml by scripts/08-k3s-hardening.sh
kube-apiserver-arg:
  - "service-account-extend-token-expiration=false"
kubelet-arg:
  - "read-only-port=0"

$ kubelet arguments (k3s journal):
--read-only-port=0"

$ curl http://127.0.0.1:10255/healthz
port 10255 closed (connection refused)
```

Conclusion: read-only port disabled; kube-bench automated audit does not detect it (false positive).
