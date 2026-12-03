# Production install (Docker Compose + HTTPS)

This setup runs the frontend and backend behind Traefik with TLS termination. It is the recommended way to host IMAGIN for a class or a lab.

## 1. Get the code

```bash
git clone <repository-url> imagin-virtualization-platform
cd imagin-virtualization-platform
```

## 2. Configure the domain

Copy the example environment file and set your domain:

```bash
cp .env.example .env
sed -i 's/^DOMAIN_NAME=.*/DOMAIN_NAME=imagin.example.edu/' .env
cat .env
```

```ini title=".env"
DOMAIN_NAME=imagin.example.edu
ENDPOINT_PATH_BASE=/endpoints
MINIO_ROOT_USER=minioadmin
MINIO_ROOT_PASSWORD=minioadmin
```

!!! warning "Change the MinIO credentials"
    `minioadmin` / `minioadmin` are well-known defaults. Set your own `MINIO_ROOT_USER` and `MINIO_ROOT_PASSWORD` before the first start.

All variables are described in [Configuration](../reference/configuration.md).

## 3. Install the TLS certificate

Traefik reads the certificate from `traefik/certs/`:

| File | Content |
|---|---|
| `traefik/certs/fullchain.pem` | Certificate chain for `DOMAIN_NAME` |
| `traefik/certs/privkey.pem` | Private key |

??? tip "Testing without a real certificate"
    You can generate a self-signed certificate. Browsers will show a warning the first time you open the site.

    ```bash
    openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
      -keyout traefik/certs/privkey.pem -out traefik/certs/fullchain.pem \
      -subj "/CN=imagin.example.edu" \
      -addext "subjectAltName=DNS:imagin.example.edu"
    ```

## 4. Start the stack

The `start.sh` script builds the federated learning worker image, then builds and starts every service:

```bash
./start.sh
```

It is equivalent to:

```bash
docker build -t imagin-fl-worker:latest backend/fl_workers
docker compose up -d --build
```

!!! note "First start takes a while"
    The FL worker image installs PyTorch and Flower and is several gigabytes. Expect 10–20 minutes on the first build. Later starts are fast.

Check that the four containers are running:

```bash
docker compose ps
```

```text
NAME       IMAGE                       STATUS
backend    imagin-...-backend          Up
frontend   imagin-...-frontend         Up
minio      minio/minio:latest          Up (healthy)
traefik    traefik:v3.6.9              Up
```

## 5. Open the platform

Browse to `https://<DOMAIN_NAME>/` and sign in with the default administrator account (see [Signing in](../user-guide/sign-in.md)).

![Login page](../assets/screenshots/login.png)

!!! danger "Default administrator"
    A fresh database contains one account: **`admin` / `admin`**. The platform has no password-change screen yet. Restrict access to the instance (VPN, firewall, IP allow-list) until you can replace this account.

## How requests are routed

- `https://<DOMAIN_NAME>/api/...` → backend (the `/api` prefix is stripped).
- `https://<DOMAIN_NAME>/endpoints/<endpoint-id>/` → a cluster web UI such as Headlamp. The backend writes these routes into `traefik/dynamic/` and Traefik reloads them automatically.
- Everything else → the frontend.
- HTTP on port 80 is permanently redirected to HTTPS.

When the backend container starts, it reconciles the existing cluster endpoints, so dashboards keep working after a restart.

## Upgrading

```bash
git pull
./start.sh
```

Where the platform keeps its data:

| Data | Location |
|---|---|
| Users, projects, infrastructure and experiment records | `/app/index.db` inside the `backend` container (DuckDB file) |
| Uploaded files | `minio_data` Docker volume |
| Cluster dashboard routes | `traefik/dynamic/endpoint-*.yaml` |

!!! warning "Back up `index.db`"
    The database lives in the backend container's working directory and is not on a volume, so recreating the container starts from an empty database. Back it up before rebuilding: `docker cp backend:/app/index.db ./index.db.bak`, then restore it afterwards with `docker cp ./index.db.bak backend:/app/index.db` and `docker restart backend`.

## Stopping

```bash
docker compose down
```

Clusters, registries and FL containers created by users are separate containers and keep running. Delete them from the UI first if you want a clean host.
