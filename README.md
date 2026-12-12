# PetHub — Engineering and Deployment Handbook

Go REST API · Flutter · PostgreSQL · Docker · Kubernetes · GitHub Actions · GHCR · OpenTofu · Azure · OIDC

Repository: https://github.com/KendiJ/pets-go

## 1. Project and architecture

PetHub Explorer lets users register, authenticate and browse six pet categories with six records per category. The Go API uses PostgreSQL and JWT authentication. Flutter is the client. The backend has domain, repository, service and HTTP transport layers.

```mermaid
flowchart TD
  G[Git push] --> T[GitHub Actions: test and vet]
  T --> B[Build and publish SHA-tagged image]
  B --> R[GHCR]
  R --> K[Local kind Kubernetes: API replicas]
  R --> A[Azure VM: Docker API]
  K --> P[PostgreSQL StatefulSet and PVC]
  A --> D[PostgreSQL container and volume]
  I[OpenTofu] --> A
  O[GitHub production gate and OIDC] --> A
  F[Flutter client] --> K
  F -. optional configured cloud connection .-> A
```

Kubernetes is local, not AKS. Azure runs Docker directly. This keeps the student project inexpensive and demonstrates two deployment environments. The cloud backend is verified; the screenshots do not independently establish which backend Flutter uses.

## 2. Five-to-ten-minute oral demonstration

| Time | Show | Explain |
|---|---|---|
| 0–1 min | Flutter categories and breed screen | Client, API, database, authentication |
| 1–2 min | Dockerfile and Compose | Image vs container, multi-stage build, network and volume |
| 2–4 min | Kubernetes pods, services, PVC | Desired state, replicas, readiness, persistence |
| 4–5 min | OpenTofu files and Azure VM | Declarative infrastructure, cloud-init, networking |
| 5–7 min | GitHub Actions successful run | Tests, GHCR, approval, OIDC, deployment verification |
| 7–8 min | Compare local commit with cloud version | Evidence of successful release |
| Optional | Scale or delete one API pod | Reconciliation and availability |

Opening: “PetHub is a Flutter application backed by a Go REST API and PostgreSQL. My objective was to make the application reproducible, deployable and verifiable across local and cloud environments.”

## 3. Local development and Docker

Run from the backend repository root unless stated otherwise.

```bash
go mod download             # Download Go dependencies
go test -v ./...            # Execute all Go tests
go vet ./...                # Static checks

docker compose up -d --build # Build and start API and PostgreSQL
docker compose ps            # Inspect service status
docker compose logs --tail=50 api # Inspect API logs
curl -fsS http://localhost:8080/healthz
curl -fsS http://localhost:8080/readyz
curl -fsS http://localhost:8080/version
```

Dockerfile: Go 1.26 Alpine builder compiles a static executable; distroless nonroot runtime contains the executable. APP_VERSION is injected at build time. Compose starts PostgreSQL 16 Alpine and the API, uses a named database volume and mounts migrations for initialisation. The database health check gates API startup.

```bash
docker compose down # Stop local services; retain named volumes
```

Do not use `down -v` unless deliberately deleting local database data. Never reuse development passwords in cloud environments.

## 4. Kubernetes with kind

```bash
brew install kind kubectl
kind create cluster --name pethub
kubectl config use-context kind-pethub
kubectl apply -f k8s/namespace.yaml
```

For a NEW namespace only, create runtime secrets and migration ConfigMap:

```bash
DB_PASSWORD=$(openssl rand -hex 24)
JWT_SECRET=$(openssl rand -hex 32)
kubectl create secret generic pethub-secrets -n pethub \
  --from-literal=POSTGRES_PASSWORD="$DB_PASSWORD" \
  --from-literal=JWT_SECRET="$JWT_SECRET" \
  --from-literal=DATABASE_URL="postgres://postgres:${DB_PASSWORD}@postgres:5432/pethub?sslmode=disable"
kubectl create configmap postgres-migrations --from-file=migrations/ -n pethub
kubectl apply -f k8s/postgres.yaml
kubectl apply -f k8s/api.yaml
```

Confirm the API manifest filename with `ls k8s` if different. Do not regenerate credentials for an existing database without coordinating password rotation. Kubernetes Secrets are not inherently encrypted at rest; do not print their values during the exam.

```bash
kubectl get pods,svc,pvc -n pethub
kubectl rollout status deployment/pethub-api -n pethub
kubectl get deployment,statefulset -n pethub
kubectl port-forward service/pethub-api 8080:8080 -n pethub
```

Keep port-forward running in one terminal; use another for curl or Flutter. Stop Compose first if port 8080 is occupied. Android emulator typically reaches host via 10.0.2.2; Flutter web uses localhost. Confirm the configured base URL.

Deployment maintains two API replicas; Service supplies stable access; StatefulSet manages PostgreSQL; PVC persists data; ConfigMap supplies initial SQL; Secret supplies credentials. Liveness checks whether a restart is needed; readiness controls traffic eligibility. Rolling update uses maxSurge 1 and maxUnavailable 0.

Optional live demonstration (local cluster only):

```bash
kubectl scale deployment pethub-api --replicas=3 -n pethub
kubectl get pods -n pethub -w
# In another terminal, select an actual API pod name from the listing:
kubectl delete pod <API_POD_NAME> -n pethub
kubectl scale deployment pethub-api --replicas=2 -n pethub
```

Replace the placeholder before executing. Stop watch with Ctrl+C. Port-forward may disconnect when its selected pod is deleted; restart it. Kubernetes restores desired state, not correctness of business logic.

To update the local Kubernetes release after CI publishes a new image:

```bash
SHA=$(git rev-parse HEAD)
kubectl set image deployment/pethub-api api=ghcr.io/kendij/pets-go:sha-$SHA -n pethub
kubectl rollout status deployment/pethub-api -n pethub
kubectl rollout history deployment/pethub-api -n pethub
# Optional rollback after at least two revisions:
kubectl rollout undo deployment/pethub-api -n pethub
```

Update the declarative manifest too if the new version should remain the desired configuration. Cloud CI does not automatically update the local cluster.

## 5. CI and GHCR

Workflow: `.github/workflows/pipeline.yml`. Pull requests test and build without publishing or deploying; main pushes test, publish and deploy. Jobs depend on earlier successful jobs. The image job publishes linux/amd64 and linux/arm64 images. GHCR tags use `sha-<commit>`; tags are version identifiers, not intrinsically immutable (digests provide stronger identity).

```bash
git status --short
git diff --check
bash -n scripts/deploy.sh
git add <reviewed-files>
git diff --cached --stat
git diff --cached --name-only
git commit -m "Describe the change"
git push origin main
```

Replace placeholders. Never commit actual tfvars, state, saved plans, .env files, private keys or credentials. Review staged content as well as filenames. Actions: https://github.com/KendiJ/pets-go/actions

## 6. OpenTofu and Azure

```bash
brew install azure-cli opentofu jq
az login
az account show -o table
cd infra
tofu init                 # Initialise providers and backend
tofu fmt                  # Format HCL
tofu validate             # Validate configuration
echo 'var.location' | tofu console
```

Files: providers.tf (AzureRM provider), variables.tf (inputs), main.tf (resources), outputs.tf (addresses), cloud-init.yaml (Docker installation), terraform.tfvars (local values, not committed). Commit the provider lock file. Configure subscription ID, public SSH key, VM size Standard_B2ats_v2 and location swedencentral in local tfvars. No public SSH ingress was configured.

```bash
tofu plan -var='location=swedencentral' -out=pethub-sweden.tfplan
tofu show -json pethub-sweden.tfplan | jq -r '.resource_changes[] | select(.change.after.location != null) | [.address,.change.after.location] | @tsv'
# Review changes before applying; do not blindly replace existing resources.
tofu apply pethub-sweden.tfplan
tofu output
az vm list -d --resource-group pethub-rg -o table
az vm run-command invoke --resource-group pethub-rg --name pethub-vm \
  --command-id RunShellScript \
  --scripts 'cloud-init status --wait && docker --version && systemctl is-active docker' \
  --query 'value[0].message' -o tsv
```

Confirmed: VM running in Sweden Central; cloud-init done; Docker 29.1.3 active. Azure resources include resource group, VNet, subnet, NSG, public IP, NIC, NSG association and VM. NSG permits HTTP port 80. Database port is not published externally.

## 7. Manual cloud deployment (already completed)

From repository root:

```bash
SHA=0cf4ee258758651b6287246e26cdba2ed713b378
IMAGE="ghcr.io/kendij/pets-go:sha-$SHA"
MIGRATION_BASE64=$(base64 < migrations/001_init.sql | tr -d '\n')
DEPLOY_SCRIPT_BASE64=$(base64 < scripts/deploy.sh | tr -d '\n')
az vm run-command invoke --resource-group pethub-rg --name pethub-vm \
  --command-id RunShellScript \
  --scripts "printf '%s' '$DEPLOY_SCRIPT_BASE64' | base64 -d > /tmp/pethub-deploy.sh && /bin/bash /tmp/pethub-deploy.sh '$IMAGE' '$MIGRATION_BASE64'" \
  --query 'value[0].message' -o tsv
```

This is the historical first release; use the intended published SHA for future deployments. The script creates persistent secrets on the VM, network and volume, starts PostgreSQL, waits for readiness, pulls the image, replaces the API, checks three endpoints and attempts previous-image restoration on failure. Base64 is transport encoding, not encryption. Explicit Bash avoids Dash's unsupported pipefail option.

```bash
PUBLIC_IP=$(cd infra && tofu output -raw public_ip)
curl -fsS "http://$PUBLIC_IP/healthz"; echo
curl -fsS "http://$PUBLIC_IP/readyz"; echo
curl -fsS "http://$PUBLIC_IP/version"; echo
az vm run-command invoke --resource-group pethub-rg --name pethub-vm \
  --command-id RunShellScript --scripts 'docker ps && docker volume ls && docker network ls' \
  --query 'value[0].message' -o tsv
```

Observed manual deployment: health `{"status":"alive"}`, readiness `{"status":"ready"}`, version `0cf4ee258758651b6287246e26cdba2ed713b378`; API and PostgreSQL both running. Public HTTP is suitable for these non-sensitive checks only; use TLS before transmitting real credentials.

## 8. OIDC and continuous delivery

One-time setup (already completed; do not create duplicate identities):

```bash
APP_ID=$(az ad app create --display-name pethub-github-actions --query appId -o tsv)
SP_ID=$(az ad sp create --id "$APP_ID" --query id -o tsv)
VM_ID=$(az vm show -g pethub-rg -n pethub-vm --query id -o tsv)
az role assignment create --assignee-object-id "$SP_ID" \
  --assignee-principal-type ServicePrincipal --role 'Virtual Machine Contributor' --scope "$VM_ID"
```

Create a federated credential with issuer `https://token.actions.githubusercontent.com`, audience `api://AzureADTokenExchange`, and the EXACT subject from GitHub Actions OIDC logs. This repository's subject included immutable owner and repository IDs; do not assume the older name-only format.

```bash
# Set APP_ID to existing application client ID when inspecting:
az ad app federated-credential list --id "$APP_ID" --query '[].{Name:name,Subject:subject}' -o table
```

GitHub Settings → Environments → production: restrict to main and configure approval. Settings → Secrets and variables → Actions → Variables: AZURE_CLIENT_ID, AZURE_TENANT_ID, AZURE_SUBSCRIPTION_ID, AZURE_RESOURCE_GROUP, AZURE_VM_NAME, AZURE_PUBLIC_IP. No client secret required. OIDC exchanges GitHub identity for a short-lived Azure token; VM-scoped role authorises Run Command. The role is broader than a custom run-command-only role.

Workflow deploy job uses `id-token: write`, `environment: production`, concurrency control, Azure login and the Bash invocation above. External verification checks expected SHA, health and readiness. User reported all jobs green after correcting OIDC subject. Final SHA was not supplied in the conversation; verify live:

```bash
EXPECTED=$(git rev-parse HEAD)
PUBLIC_IP=$(cd infra && tofu output -raw public_ip)
ACTUAL=$(curl -fsS "http://$PUBLIC_IP/version")
printf 'Local: %s\nCloud: %s\n' "$EXPECTED" "$ACTUAL"
[ "$EXPECTED" = "$ACTUAL" ] && echo 'Version matches'
```

Run from main at the deployed commit. If approval is required, this is continuous delivery rather than fully automatic continuous deployment.

## 9. Changes, migrations and rollback

- Go source change: commit and push; CI builds a new image and cloud deployment replaces the API. No infrastructure rebuild.
- Existing pet image data: inspect schema first (`docker exec pethub-db psql -U postgres -d pethub -c '\\d pets'` on VM). Create a reviewed SQL migration with an UPDATE targeting the correct record. The current init script runs only for an empty database. Editing 001_init.sql alone will not update existing rows.
- Apply a reviewed incremental SQL file to the correct database, with a backup and transaction. Example on the VM after securely placing the file there: `docker exec -i pethub-db psql -v ON_ERROR_STOP=1 -U postgres -d pethub < 002_fix_pet_images.sql`. Local Kubernetes requires a separate application of the migration, e.g. `kubectl exec -i postgres-0 -n pethub -- psql -v ON_ERROR_STOP=1 -U postgres -d pethub < migrations/002_fix_pet_images.sql`. These are proposed future steps, not executed changes. Integrate a versioned migration runner later.
- Flutter change: separate frontend build/release; add image errorBuilder and correct direct image URLs. Do not send real credentials to the public HTTP endpoint.
- Cloud rollback: deployment script attempts restoration of previous API image if verification fails. Manual rollback can invoke the same script with a previously published SHA. It does not roll back database schema; brief downtime is possible. Rollback has not been demonstrated in the supplied results.

## 10. Troubleshooting story

| Symptom | Cause | Resolution |
|---|---|---|
| Azure 403 RequestDisallowedByAzure | West Europe prohibited by student policy | Inspect allowed regions; choose Sweden Central |
| Repeated 403 | terraform.tfvars still set to West Europe; saved plan retained it | Inspect var.location and plan JSON; generate new plan |
| Migration not found | Terminal inside infra | Return to repository root and check files |
| @scripts/deploy.sh not found | Remote received literal path | Pass script contents explicitly |
| Illegal option pipefail | Remote /bin/sh incompatible with Bash script | Encode script and explicitly invoke /bin/bash |
| Enable succeeded but curl failed | Remote invocation success not application success | Independently check endpoints |
| AADSTS700213 | Federated subject did not match actual GitHub token | Create exact matching credential, remove obsolete one, rerun failed job |

## 11. Questions to prepare for

**Why Docker?** Reproducible packaging and consistent runtime. **Why Kubernetes?** Declarative desired state, reconciliation, service discovery, scaling and rollout management. **Why cloud?** Remote compute and networking independent of laptop. **Why OpenTofu?** Repeatable, reviewable infrastructure changes and state tracking. **Why OIDC?** Short-lived credentials instead of stored cloud passwords. **Why SHA tags?** Traceability from running release to source commit. **Why persistent storage?** Containers can be replaced without losing database records. **Does Kubernetes prevent bad code?** No; CI, reviews and tests reduce that risk. **Is this production-ready?** Not fully: TLS, managed database/backups, monitoring, migration automation, stronger tests, frontend pipeline and high availability are future improvements.

## 12. Cleanup after the exam

Keep the VM only as long as needed and monitor credits. Deallocating stops compute billing but disks and public IP may still incur charges. Back up needed data first. Disable or pause cloud deployment workflows before deleting infrastructure.

```bash
az vm deallocate -g pethub-rg -n pethub-vm
# To resume before a later demo:
az vm start -g pethub-rg -n pethub-vm
# For final teardown, from infra, after reviewing and backing up:
tofu plan -destroy
tofu destroy
```

Verify resource deletion with `az group exists -n pethub-rg`. Remove the dedicated Entra application and any remaining role assignments only after confirming they are no longer used. Local cluster cleanup: `kind delete cluster --name pethub` (destroys local cluster data). Do not run teardown during the exam.

## 13. Evidence and scope

Confirmed in conversation: local Docker and Go tests, GHCR image, local Kubernetes pods and PVC, Azure VM and Docker, manual cloud deployment and three endpoints, user-reported green CI/CD. Not independently rechecked: final workflow logs, final deployed SHA, exact frontend backend URL, rollback, migration execution, benchmark targets, and exact API manifest filename. Commands are reconstructed from the implementation conversation; verify against the repository before executing. No credentials or account identifiers are embedded in this public README.
