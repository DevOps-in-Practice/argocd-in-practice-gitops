# Disaster recovery runbook

Git is the backup of this platform. A fresh cluster plus this repository gives back every
Application, AppProject, ApplicationSet, setting and platform service. This page lists the few
things Git does not hold, and the order of a rebuild.

## What Git restores

| Restored by the bootstrap | Where it lives |
|---|---|
| Argo CD itself, pinned | `bootstrap/argocd` |
| Applications and ApplicationSets | `clusters/`, `appsets/` |
| AppProjects, RBAC, SSO settings | `projects/`, `bootstrap/argocd/patches` |
| Platform services and the orders platform | `platform/`, `apps/` |

## What Git does not restore

| Item | Restore from |
|---|---|
| The SOPS age key (or access to the KMS key) | Your password manager, or cloud IAM |
| Repository and cluster credentials created outside Git | The encrypted export, or the secret manager |
| Passwords and tokens of local accounts | Re-issue them |
| Sync history and the cache | Not restored; they rebuild as applications sync |
| TLS certificates | Re-issued by cert-manager (mind the rate limits: staging first) |

## Taking an export

```
argocd admin export -n argocd > argocd-backup.yaml
```

The export contains Secrets in readable form. Encrypt it before it leaves the machine, store it
outside the cluster, and never commit it.

Scheduled variant: a CronJob that runs the same command with the Argo CD image, encrypts the
result and uploads it to object storage in another region.

## Rebuild order

1. Infrastructure: `make up` (cluster, reserved address, security policy).
2. Restore the decryption key Secret, if the platform uses SOPS with age.
3. Bootstrap: `kubectl apply -k bootstrap/argocd`, then `kubectl apply -f bootstrap/root-app.yaml`.
4. Wait: sync waves bring up cert-manager, the Gateway, Argo CD's own route, then the applications.
5. If the load balancer address changed, update the hostnames with one commit.
6. Only if needed: `argocd admin import - < argocd-backup.yaml` for objects that were not in Git.

## Drill

Run a drill every quarter on a scratch cluster. A runbook that was never executed is a guess.
