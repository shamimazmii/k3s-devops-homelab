# GitHub Actions Notes

## Runner labels

The deployment workflow uses:

```yaml
runs-on: [self-hosted, homelab, k3s]
```

Add labels `homelab` and `k3s` to your self-hosted runner in GitHub.

## Deployment access

The self-hosted runner needs `kubectl` and cluster access.

Use one of these:

1. `~/.kube/config` on the runner host
2. GitHub Actions secret `KUBECONFIG_B64`

Create secret value:

```bash
base64 -w0 kubeconfig
```

## GHCR

The workflow pushes images to:

```text
ghcr.io/YOUR_USERNAME/k3s-devops-homelab/flask-demo:<commit-sha>
```

For a public portfolio project, make the package public so k3s can pull it without an imagePullSecret.
