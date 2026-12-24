# Argo CD in Practice: the GitOps repository

Everything Argo CD reconciles in the course *Argo CD in Practice: Everything-as-Code GitOps on
Kubernetes* lives here. Two commands bootstrap a cluster; after that, every change is a commit.

```bash
kubectl apply -k bootstrap/argocd      # Argo CD itself, pinned
kubectl apply -f bootstrap/root-app.yaml   # from here on, Git drives everything
```

| Folder | What it holds |
|---|---|
| `bootstrap/` | The pinned Argo CD install and the root application. The only things applied by hand. |
| `clusters/hub/` | One `Application` per file: what this cluster runs. |
| `platform/` | Cluster services (cert-manager issuers, the shared Gateway). Cloud-neutral. |
| `cloud/gke/` | The only GKE-specific manifests (health check and edge policies). |
| `apps/orders/` | The demo application. |

Fork this repository to follow along, then replace the repository URL in `bootstrap/root-app.yaml`
and `clusters/hub/*.yaml`, and the hostnames (they contain your own Gateway address).
