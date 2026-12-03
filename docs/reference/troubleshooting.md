# Troubleshooting

## Checking the logs

Most problems show up in the backend log:

```bash
docker compose logs -f backend
```

Traefik, the frontend and MinIO have their own logs: `docker compose logs -f traefik` and so on.

## Login

**"Invalid username or password" with `admin` / `admin`**
:   The default account is created only when the database is first initialised. If `index.db` came from another installation, use that installation's credentials.

**I'm sent back to the login page**
:   Sessions expire after 24 hours. Sign in again.

## The page stays blank or shows a loading circle forever

- The frontend is a WebAssembly application. Use a recent desktop browser (Chrome, Edge, Firefox) with WebGL enabled.
- Check that `https://<DOMAIN_NAME>/api/auth/verify` responds (a `401` or `422` means the API is reachable). If it doesn't, check the Traefik and backend logs.

## Clusters

**Creating a cluster fails with "Infra already exists"**
:   Cluster names must be unique. Choose another name or delete the old cluster.

**Creating a cluster fails with a `k3d` error about a port**
:   Each provision publishes a NodePort on the host (Headlamp `30080`, free5gc web console `30500`). Two clusters can't use the same host port, so give each cluster's provisions different ports through the [API](api.md), or delete the other cluster.

**The cluster shows "Stopped" or "Partially running"**
:   Some k3d node containers are not ready. Check them with `docker ps --filter name=k3d-<cluster-name>`. Nodes can take up to a minute to become ready after creation.

**The Headlamp link returns 404 or "Bad Gateway"**
:   - Check that `traefik/dynamic/endpoint-*.yaml` exists for the cluster.
    - Restart the backend (`docker compose restart backend`). At startup it reconciles all endpoint routes.
    - Traefik reaches dashboards through `host.docker.internal`. On Linux the Compose file maps it to the host gateway. Make sure no firewall blocks the NodePort from the Docker bridge.

## 5G core

**The 5G cluster creation fails or the UPF pod crashes**
:   The `gtp5g` module isn't loaded on the Docker host. Run `lsmod | grep gtp5g` on the host and follow [5G host prerequisites](../installation/5g-prerequisites.md). Docker Desktop and the Vagrant VM are not supported.

**The request takes several minutes**
:   This is expected. The backend waits for `helm install --wait` to finish (about 5–7 minutes).

## Experiments

**The run stays in "provisioning"**
:   The `imagin-fl-worker:latest` image is missing or still building. Build it with `docker build -t imagin-fl-worker:latest backend/fl_workers` and check the backend log.

**The run fails immediately**
:   - The client containers download MNIST on first use, so the host needs Internet access.
    - Very low memory limits (under about 256 MB) can get clients killed by the kernel (OOM). Raise the client memory limit.
    - Check the containers' logs: `docker logs fl-server-<run_id>` and `docker logs fl-client-<run_id>-0`.

**Nothing shows up in Weights & Biases**
:   Check the API key and entity. The run still completes and logs locally when W&B initialisation fails. The server log shows `warn: wandb init failed`.

## Storage

**Upload fails**
:   Check that the `minio` container is healthy (`docker compose ps`) and that the backend uses the same `MINIO_ROOT_USER`/`MINIO_ROOT_PASSWORD` values.
