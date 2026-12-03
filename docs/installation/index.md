# Installation

IMAGIN runs as a small set of Docker containers. Each instance is self-contained, so a professor or lab admin can host their own copy and give it to their students.

```mermaid
flowchart LR
    U[Browser] -- HTTPS :443 --> T[Traefik]
    T -- "/api/*" --> B[Backend<br/>FastAPI :8000]
    T -- "/*" --> F[Frontend<br/>Godot web app]
    T -- "/endpoints/&lt;id&gt;/" --> C[(Cluster web UIs<br/>e.g. Headlamp)]
    B -- docker.sock --> D[Docker Engine]
    D --> K[k3d clusters<br/>registries<br/>FL containers]
    B --> M[MinIO<br/>object storage]
```

| Service | Image | Role |
|---|---|---|
| `traefik` | `traefik:v3.6.9` | Reverse proxy and TLS termination. Routes `/api/` to the backend, everything else to the frontend, and cluster web UIs under `/endpoints/`. |
| `backend` | built from `backend/` | FastAPI REST API. Talks to the Docker socket to create k3d clusters, registries and federated learning containers. Stores its data in DuckDB. |
| `frontend` | built from `front-web/` | The exported Godot web application, served by nginx. |
| `minio` | `minio/minio` | S3-compatible object storage for project files. |

## Choose an installation method

<div class="grid cards" markdown>

-   :material-server: **[Production (Docker Compose)](docker-compose.md)**

    ---

    For a Linux VPS or lab server with a domain name and TLS certificate. Use this for an instance that students will connect to.

-   :material-laptop: **[Local VM (Vagrant)](vagrant.md)**

    ---

    One command boots an Ubuntu VM that runs the whole platform. Good for trying IMAGIN on Windows or macOS.

-   :material-code-braces: **[Development setup](development.md)**

    ---

    Run the backend with Python and the frontend in the Godot editor.

</div>

Before you start, check the [requirements](requirements.md). To deploy **5G cores**, the Docker host also needs the [5G host prerequisites](5g-prerequisites.md).
