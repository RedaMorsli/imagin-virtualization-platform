# Requirements

## Server

| Resource | Minimum | Recommended |
|---|---|---|
| CPU | 2 vCPU | 4+ vCPU |
| Memory | 4 GB | 8–16 GB (each cluster node and each FL client is a container) |
| Disk | 20 GB | 50 GB+ (the FL worker image includes PyTorch and is several GB) |
| OS | Any OS with Docker Engine | Ubuntu 22.04 / 24.04 LTS |

Clusters, registries and federated learning clients all run as containers on the **same Docker host** as the platform. Size the server for the workloads your users will create, not only for the platform.

## Software

- **Docker Engine** with the **Compose plugin** (`docker compose`).
- **Git**, to clone the repository.
- For HTTPS: a **domain name** with an A/AAAA record pointing to the server, plus a **TLS certificate** and private key for it (Let's Encrypt or your institution's CA).

You do **not** need to install `k3d`, `kubectl` or `helm` on the host. The backend image already includes them and drives the host's Docker engine through `/var/run/docker.sock`.

## Network

| Port | Purpose |
|---|---|
| `80/tcp` | HTTP. Redirects to HTTPS. |
| `443/tcp` | HTTPS. Main entry point for the web app, the API and cluster dashboards. |

Open these ports in your firewall or cloud security group.

## Optional features

| Feature | Extra requirement |
|---|---|
| 5G core (free5gc) provision | A **Linux** Docker host with the `gtp5g` and `sctp` kernel modules loaded. See [5G host prerequisites](5g-prerequisites.md). Docker Desktop is not supported. |
| Weights & Biases logging for experiments | A W&B account and API key. Each user enters it when creating an experiment. |
| Internet access from the server | Needed the first time to pull images, Helm charts and the MNIST dataset. |
