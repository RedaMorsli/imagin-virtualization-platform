# Vagrant — local platform VM

Spins up a small Ubuntu 22.04 VM that runs the whole platform via Docker
Compose. Useful for trying the platform on Windows/macOS without
installing Docker on the host, and to keep host kernel surface clean.

## Requirements

- [Vagrant](https://www.vagrantup.com/)
- A Vagrant provider — [VirtualBox](https://www.virtualbox.org/) is the
  default in this Vagrantfile.

## Quick start

From the repo root:

```bash
cd vagrant
vagrant up
```

`vagrant up` will:

1. Boot a `bento/ubuntu-22.04` VM (2 vCPU / 4 GB RAM by default).
2. Install Docker Engine + the Compose plugin.
3. Mount the repo at `/imagin` inside the VM.
4. Generate a self-signed TLS cert into [traefik/certs/](../traefik/certs/) (skipped if one already exists).
5. Write a `.env` at the repo root (skipped if you already have one).
6. Run `docker build` for `imagin-fl-worker` and then `docker compose up -d --build` against [docker-compose.yaml](../docker-compose.yaml).

## Accessing the platform

The VM forwards:

| guest | host (default) | purpose                    |
|-------|----------------|----------------------------|
| 80    | 8080           | Traefik HTTP (redirects)   |
| 443   | 8443           | Traefik HTTPS (main entry) |

It also gets a private-network IP `192.168.56.10`, so the platform is reachable two ways:

- `https://imagin.local:8443/` — add `127.0.0.1 imagin.local` to your host hosts file first
  (Windows: `C:\Windows\System32\drivers\etc\hosts`)
- `https://192.168.56.10/` — works without editing hosts, but the cert CN
  is `imagin.local` so you'll get an extra browser warning.

The TLS certificate is self-signed, so browsers will warn on first
visit — that's expected.

## Tweaking

Override defaults with env vars before `vagrant up`:

```bash
IMAGIN_DOMAIN=imagin.test \
IMAGIN_HTTPS_PORT=9443 \
IMAGIN_VM_MEMORY=6144 \
vagrant up
```

| variable             | default        | meaning                                  |
|----------------------|----------------|------------------------------------------|
| `IMAGIN_DOMAIN`      | `imagin.local` | `DOMAIN_NAME` written into `.env`        |
| `IMAGIN_HTTP_PORT`   | `8080`         | host port mapped to guest 80             |
| `IMAGIN_HTTPS_PORT`  | `8443`         | host port mapped to guest 443            |
| `IMAGIN_VM_CPUS`     | `2`            | VirtualBox vCPUs                         |
| `IMAGIN_VM_MEMORY`   | `4096`         | VirtualBox RAM (MB)                      |

## Day-to-day

```bash
# Re-run the full provisioner (rebuilds images, restarts the stack)
vagrant reload --provision

# Inspect / tail the stack
vagrant ssh -c 'cd /imagin && sudo docker compose ps'
vagrant ssh -c 'cd /imagin && sudo docker compose logs -f'

# Use your own real TLS cert: drop fullchain.pem / privkey.pem into
# ../traefik/certs/ before `vagrant up` — the provisioner will keep them.

# Suspend / resume / nuke
vagrant halt
vagrant up
vagrant destroy -f
```

## Notes / limits

- The free5gc provision in [backend/infra/provisions/free5gc.py](../backend/infra/provisions/free5gc.py) needs the `gtp5g` kernel module on the **Docker host** (see the top-level [README.md](../README.md)). This VM does not build that module — it's only suitable for running the platform itself, not for spinning up 5G clusters from inside it.
- The backend bind-mounts `/var/run/docker.sock` so it can manage other containers. That socket is the VM's socket, not the host's, so anything the platform creates lives inside the VM.
