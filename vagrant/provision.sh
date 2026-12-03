#!/usr/bin/env bash
# Provisioning script for the imagin-virtualization-platform VM.
# Idempotent — safe to re-run via `vagrant provision`.
set -euo pipefail

PROJECT_DIR="/imagin"
DOMAIN_NAME="${DOMAIN_NAME:-imagin.local}"
HOST_HTTPS_PORT="${HOST_HTTPS_PORT:-8443}"

log() { echo "==> $*"; }

log "Updating apt index"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y

log "Installing prerequisites"
apt-get install -y \
  ca-certificates \
  curl \
  gnupg \
  lsb-release \
  openssl

# --- Docker Engine + Compose plugin ---------------------------------------
if ! command -v docker >/dev/null 2>&1; then
  log "Installing Docker Engine"
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
    | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  chmod a+r /etc/apt/keyrings/docker.gpg

  . /etc/os-release
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
https://download.docker.com/linux/ubuntu ${VERSION_CODENAME} stable" \
    > /etc/apt/sources.list.d/docker.list

  apt-get update -y
  apt-get install -y \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin

  systemctl enable --now docker

  # Let the vagrant user run docker without sudo.
  usermod -aG docker vagrant || true
else
  log "Docker already installed — skipping"
fi

# --- TLS certificates -----------------------------------------------------
# docker-compose.yaml mounts traefik/certs into the traefik container and
# tls.yaml references fullchain.pem + privkey.pem. Generate a self-signed
# pair if the user hasn't provided real certs.
CERT_DIR="${PROJECT_DIR}/traefik/certs"
mkdir -p "${CERT_DIR}"
if [[ ! -f "${CERT_DIR}/fullchain.pem" || ! -f "${CERT_DIR}/privkey.pem" ]]; then
  log "Generating self-signed TLS cert for ${DOMAIN_NAME}"
  openssl req -x509 -nodes -newkey rsa:2048 \
    -days 365 \
    -keyout "${CERT_DIR}/privkey.pem" \
    -out    "${CERT_DIR}/fullchain.pem" \
    -subj   "/CN=${DOMAIN_NAME}" \
    -addext "subjectAltName=DNS:${DOMAIN_NAME},DNS:localhost,IP:127.0.0.1,IP:192.168.56.10"
  chmod 644 "${CERT_DIR}/fullchain.pem"
  chmod 600 "${CERT_DIR}/privkey.pem"
else
  log "TLS cert already present — skipping generation"
fi

# --- .env -----------------------------------------------------------------
ENV_FILE="${PROJECT_DIR}/.env"
if [[ ! -f "${ENV_FILE}" ]]; then
  log "Writing ${ENV_FILE}"
  cat > "${ENV_FILE}" <<EOF
DOMAIN_NAME=${DOMAIN_NAME}
ENDPOINT_PATH_BASE=/endpoints
MINIO_ROOT_USER=minioadmin
MINIO_ROOT_PASSWORD=minioadmin
EOF
else
  log ".env already present — leaving untouched"
fi

# --- Launch the platform --------------------------------------------------
log "Building FL worker image"
docker build -t imagin-fl-worker:latest "${PROJECT_DIR}/backend/fl_workers"

log "Bringing up docker compose stack"
cd "${PROJECT_DIR}"
docker compose up --build -d

log "Stack status:"
docker compose ps

cat <<EOF

============================================================
Platform is up. From the host machine:

  https://${DOMAIN_NAME}:${HOST_HTTPS_PORT}/

(Make sure '${DOMAIN_NAME}' resolves to 127.0.0.1 in your
host /etc/hosts, or use https://192.168.56.10/ directly.)
============================================================
EOF
