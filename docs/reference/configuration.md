# Configuration

## `.env` file (repository root)

Docker Compose reads these values. Copy `.env.example` to `.env` to get started.

| Variable | Required | Default | Description |
|---|---|---|---|
| `DOMAIN_NAME` | yes | – | Public host name of the instance, for example `imagin.example.edu`. Traefik routes the app, the API and the dashboards on this host. |
| `ENDPOINT_PATH_BASE` | no | `/endpoints` | URL path under which cluster web UIs are published: `https://<DOMAIN_NAME><ENDPOINT_PATH_BASE>/<endpoint-id>/`. Must not be `/`. |
| `MINIO_ROOT_USER` | no | `minioadmin` | MinIO administrator user. Used by MinIO and by the backend. |
| `MINIO_ROOT_PASSWORD` | no | `minioadmin` | MinIO administrator password. **Change it in production.** |

## Backend environment

`docker-compose.yaml` already sets these. You only need them when you run the backend outside Compose.

| Variable | Default | Description |
|---|---|---|
| `DOMAIN_NAME` | – | Same as above. Used to build dashboard URLs. |
| `TRAEFIK_DYNAMIC_DIR` | `/app/traefik-dynamic` | Folder where the backend writes Traefik route files for dashboards. Mounted from `traefik/dynamic/`. |
| `ENDPOINT_TARGET_HOST` | `host.docker.internal` | Host Traefik forwards dashboard traffic to (where the k3d load balancers publish their ports). |
| `ENDPOINT_PATH_BASE` | `/endpoints` | Same as above. |
| `K8S_API_REWRITE_HOST` | – | Replaces `0.0.0.0`/`localhost` in k3d kubeconfigs so the backend container can reach cluster APIs (`host.docker.internal` in Compose). |
| `MINIO_ENDPOINT` | `minio:9000` | MinIO S3 endpoint. |
| `MINIO_ROOT_USER` / `MINIO_ROOT_PASSWORD` | `minioadmin` | MinIO credentials. |
| `PLATFORM_URL` | `http://backend:8000` | URL that FL server containers call to report metrics and completion. |
| `PLATFORM_NETWORK` | `platform_net` | Docker network the FL server joins to reach `PLATFORM_URL`. |

## TLS

Traefik loads one certificate from `traefik/certs/fullchain.pem` and `traefik/certs/privkey.pem` (declared in `traefik/dynamic/tls.yaml`). Replace the files and Traefik picks up the change. To be safe, restart it: `docker compose restart traefik`.

## Persistent data

| What | Where |
|---|---|
| Database (users, sessions, projects, infrastructure, experiments, runs, metrics) | `index.db` (DuckDB) in the backend working directory, `/app/index.db` in the container |
| Project files | MinIO, `minio_data` volume, one bucket per project |
| Dashboard routes | `traefik/dynamic/endpoint-*.yaml` |
| Clusters and registries | Docker containers managed by k3d on the host |
