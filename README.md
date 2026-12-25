# Argo CD in Practice: the GitOps repository

Everything Argo CD reconciles in the course *Argo CD in Practice: Everything-as-Code GitOps on
Kubernetes* lives here. The repository starts empty and grows lecture by lecture, one commit per
step, so the history reads like the course.

| Folder | What it will hold |
|---|---|
| `bootstrap/` | The pinned Argo CD install and the root application. The only things applied by hand. |
| `clusters/hub/` | One `Application` per file: what this cluster runs. |
| `platform/` | Cluster services (cert-manager issuers, the shared Gateway). Cloud-neutral. |
| `cloud/gke/` | The only GKE-specific manifests (health check and edge policies). |
| `apps/` | The demo applications. |

Fork this repository to follow along, then replace the repository URL in the `Application`
manifests and the hostnames (they contain your own Gateway address).
