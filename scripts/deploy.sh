
#!/usr/bin/env bash

set -euo pipefail

IMAGE="${1:?Docker image is required}"
MIGRATION_BASE64="${2:?Database migration is required}"

APP_DIR="/opt/pethub"

echo "Deploying PetHub image: $IMAGE"

# 1. Prepare application directory
mkdir -p "$APP_DIR/migrations"
chmod 700 "$APP_DIR"

# 2. Generate persistent runtime secrets
if [ ! -f "$APP_DIR/.env" ]; then
    umask 077

    DB_PASSWORD=$(openssl rand -hex 24)
    JWT_SECRET=$(openssl rand -hex 32)

    cat > "$APP_DIR/.env" <<EOF
POSTGRES_PASSWORD=$DB_PASSWORD
JWT_SECRET=$JWT_SECRET
DATABASE_URL=postgres://postgres:$DB_PASSWORD@pethub-db:5432/pethub?sslmode=disable
PORT=8080
EOF
fi

chmod 600 "$APP_DIR/.env"

# 3. Prepare database migration
printf '%s' "$MIGRATION_BASE64" | base64 -d \
    > "$APP_DIR/migrations/001_init.sql"

chmod 755 "$APP_DIR/migrations"
chmod 644 "$APP_DIR/migrations/001_init.sql"

# 4. Create Docker network
docker network inspect pethub-network >/dev/null 2>&1 ||
    docker network create pethub-network

# 5. Create persistent database volume
docker volume create pethub-postgres-data

# 6. Start PostgreSQL if necessary
if ! docker container inspect pethub-db >/dev/null 2>&1; then
    docker run -d \
        --name pethub-db \
        --network pethub-network \
        --restart unless-stopped \
        --env-file "$APP_DIR/.env" \
        -e POSTGRES_USER=postgres \
        -e POSTGRES_DB=pethub \
        -v pethub-postgres-data:/var/lib/postgresql/data \
        -v "$APP_DIR/migrations:/docker-entrypoint-initdb.d:ro" \
        postgres:16-alpine
else
    docker start pethub-db >/dev/null
fi

# 7. Wait for PostgreSQL
echo "Waiting for PostgreSQL..."

for i in $(seq 1 30); do
    if docker exec pethub-db \
        pg_isready -h 127.0.0.1 -U postgres -d pethub; then
        break
    fi

    sleep 2
done

docker exec pethub-db \
    pg_isready -h 127.0.0.1 -U postgres -d pethub

# 8. Pull the application image
docker pull "$IMAGE"

# 9. Remember the previously deployed image
PREVIOUS_IMAGE=$(docker inspect \
    --format '{{.Config.Image}}' \
    pethub-api 2>/dev/null || true)

# 10. Replace the API container
docker rm -f pethub-api 2>/dev/null || true

start_api() {
    docker run -d \
        --name pethub-api \
        --network pethub-network \
        --restart unless-stopped \
        --env-file "$APP_DIR/.env" \
        -p 80:8080 \
        "$1"
}

verify_api() {
    local expected="${1##*:sha-}"

    for i in $(seq 1 30); do
        if curl -fsS http://localhost/healthz >/dev/null &&
           curl -fsS http://localhost/readyz >/dev/null &&
           [ "$(curl -fsS http://localhost/version)" = "$expected" ]; then
            return 0
        fi

        sleep 2
    done

    return 1
}

# 11. Verify deployment or restore previous image
if start_api "$IMAGE" && verify_api "$IMAGE"; then
    echo "Deployment successful"
    curl -fsS http://localhost/version
    echo
else
    echo "Deployment failed"

    docker logs --tail 30 pethub-api 2>/dev/null || true
    docker rm -f pethub-api 2>/dev/null || true

    if [ -n "$PREVIOUS_IMAGE" ]; then
        echo "Restoring previous image: $PREVIOUS_IMAGE"

        start_api "$PREVIOUS_IMAGE"
        verify_api "$PREVIOUS_IMAGE"

        echo "Previous version restored"
    fi

    exit 1
fi

docker ps
