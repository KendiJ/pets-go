
# PetHub — Cloud-Native Application

PetHub is a mobile application built with Flutter, Go and PostgreSQL.

The project demonstrates containerization, Infrastructure as Code (IaC),
automated CI/CD and cloud deployment on Microsoft Azure.

## Repositories

- [Mobile Application — Flutter](https://github.com/KendiJ/pets-flutter)
- [Backend and Infrastructure — Go](https://github.com/KendiJ/pets-go)

## System Architecture

```mermaid
flowchart TD
    Mobile["Flutter Mobile App"]

    subgraph Azure["Microsoft Azure — Virtual Machine"]
        subgraph Docker["Docker Environment"]
            API["Go REST API"]
            DB[("PostgreSQL")]
            Volume[("Persistent Volume")]

            API <-->|SQL| DB
            DB --- Volume
        end
    end

    Mobile <-->|REST API / JSON| API

    Developer["Developer"] -->|Push to main| GitHub["GitHub Actions"]
    GitHub -->|Test and Build| GHCR["GitHub Container Registry"]
    GHCR -->|Pull Docker Image| API
    GitHub -->|OIDC / Deploy / Verify| Azure

    OpenTofu["OpenTofu — Infrastructure as Code"]
    OpenTofu -->|Provision Infrastructure| Azure
```

## Technology Stack

| Technology | Responsibility |
|---|---|
| Flutter | Mobile application |
| Go | REST API and business logic |
| PostgreSQL | Persistent data storage |
| Docker | Application containerization |
| Docker Compose | Local container management |
| OpenTofu | Infrastructure provisioning |
| GitHub Actions | CI/CD automation |
| GHCR | Container image registry |
| Microsoft Azure | Cloud hosting |
| OIDC | Secure deployment authentication |

## Local Development

### Backend

```bash
git clone https://github.com/KendiJ/pets-go.git
cd pets-go

go mod download
go test ./...
go vet ./...

docker compose up -d --build
docker compose ps
```

### Mobile Application

```bash
git clone https://github.com/KendiJ/pets-flutter.git
cd pets-flutter

flutter pub get
flutter run
```

Configure the mobile application's API base URL to point
to either the local backend or the deployed Azure API.

### Docker Commands

```bash
docker compose build api
docker compose up -d
docker compose down
docker compose logs api

docker ps
docker images
docker volume ls
docker network ls
docker stats
```

## Infrastructure as Code

Azure infrastructure is provisioned and managed using OpenTofu.

```bash
az login

cd infra

tofu init
tofu validate
tofu plan
tofu apply
tofu output
```

OpenTofu manages infrastructure independently of the
application deployment lifecycle.

Run `tofu apply` only when provisioning new infrastructure
or applying intentional infrastructure changes.

### Azure Configuration

| Resource | Configuration |
|---|---|
| Resource Group | pethub-rg |
| Virtual Machine | pethub-vm |
| Region | Sweden Central |
| Operating System | Ubuntu 24.04 |
| VM Size | Standard B2ats v2 |
| CPU | 2 vCPUs |
| Memory | 1 GiB |

## CI/CD Pipeline

```mermaid
flowchart LR
    A["Push to main"] --> B["Test"]
    B --> C["Build Image"]
    C --> D["Publish to GHCR"]
    D --> E["Deploy to Azure"]
    E --> F["Verify"]
    F --> G{"Healthy?"}
    G -->|Yes| H["Success"]
    G -->|No| I["Rollback Attempt"]
```

GitHub Actions automates backend testing, Docker image
building, publishing and deployment.

Images are tagged using Git commit SHAs to provide
deployment traceability and support rollback.

Azure authentication is handled through OIDC.

To trigger a new backend deployment:

```bash
git add -p
git commit -m "Update backend"
git push origin main
```

## Deployment Verification

```bash
PUBLIC_IP=$(az vm show -d \
  -g pethub-rg \
  -n pethub-vm \
  --query publicIps \
  -o tsv)

curl "http://$PUBLIC_IP/healthz"
curl "http://$PUBLIC_IP/readyz"
curl "http://$PUBLIC_IP/version"
```

## Data Persistence

PostgreSQL stores application data using persistent Docker
volumes, allowing data to survive container replacements.

Pet information and image URLs are retrieved through the
Go REST API.

Updating database records does not require rebuilding
the mobile application or backend.

Local database changes do not automatically synchronize
with the production database.

## Design Decisions

- Docker ensures portable and reproducible application environments.
- OpenTofu enables declarative infrastructure provisioning.
- GitHub Actions automates application delivery.
- PostgreSQL volumes separate persistent data from container lifecycles.
- Azure VM provides a lightweight deployment environment.
- Versioned container images support deployment traceability and rollback.

## Limitations

The current deployment uses a single Azure VM, which
introduces a single point of failure.

Future improvements include HTTPS, automated database
backups, centralized monitoring and horizontal scaling.
