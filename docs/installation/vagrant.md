# Local VM (Vagrant)

The `vagrant/` folder boots an Ubuntu 22.04 VM that runs the whole platform with Docker Compose. Use it to try IMAGIN on Windows or macOS without installing Docker on your machine.

## Requirements

- [Vagrant](https://www.vagrantup.com/)
- [VirtualBox](https://www.virtualbox.org/) (the default provider in the `Vagrantfile`)

## Quick start

From the repository root:

```bash
cd vagrant
vagrant up
```

`vagrant up`:

1. Boots a `bento/ubuntu-22.04` VM (2 vCPU / 4 GB RAM by default).
2. Installs Docker Engine and the Compose plugin.
3. Mounts the repository at `/imagin` inside the VM.
4. Generates a self-signed TLS certificate into `traefik/certs/`, unless one is already there.
5. Writes a `.env` at the repository root, unless you already have one.
6. Builds `imagin-fl-worker` and runs `docker compose up -d --build`.

## Open the platform

| Guest port | Host port (default) | Purpose |
|---|---|---|
| 80 | 8080 | Traefik HTTP (redirects to HTTPS) |
| 443 | 8443 | Traefik HTTPS |

The VM also gets the private IP `192.168.56.10`. You can reach the platform at either address:

- `https://imagin.local:8443/`. Add `127.0.0.1 imagin.local` to your hosts file first (Windows: `C:\Windows\System32\drivers\etc\hosts`).
- `https://192.168.56.10/`. No hosts-file change needed, but the certificate is issued for `imagin.local`, so the browser shows an extra warning.

The certificate is self-signed, so the browser warns you on the first visit. Accept the warning to continue.

## Settings

Set these environment variables before `vagrant up` to change the defaults:

```bash
IMAGIN_DOMAIN=imagin.test IMAGIN_HTTPS_PORT=9443 IMAGIN_VM_MEMORY=6144 vagrant up
```

| Variable | Default | Meaning |
|---|---|---|
| `IMAGIN_DOMAIN` | `imagin.local` | `DOMAIN_NAME` written into `.env` |
| `IMAGIN_HTTP_PORT` | `8080` | Host port mapped to guest port 80 |
| `IMAGIN_HTTPS_PORT` | `8443` | Host port mapped to guest port 443 |
| `IMAGIN_VM_CPUS` | `2` | VirtualBox vCPUs |
| `IMAGIN_VM_MEMORY` | `4096` | VirtualBox RAM (MB) |

## Day-to-day commands

```bash
# Re-run the provisioner (rebuilds images, restarts the stack)
vagrant reload --provision

# Inspect the stack
vagrant ssh -c 'cd /imagin && sudo docker compose ps'
vagrant ssh -c 'cd /imagin && sudo docker compose logs -f'

# Suspend, resume, destroy
vagrant halt
vagrant up
vagrant destroy -f
```

To use a real certificate, put `fullchain.pem` and `privkey.pem` in `traefik/certs/` before `vagrant up`. The provisioner keeps existing files.

!!! info "Limits"
    - The VM does not build the `gtp5g` kernel module, so it cannot run the [5G core provision](../user-guide/5g-core.md).
    - Everything the platform creates (clusters, registries, FL containers) runs inside the VM, not on your machine.
