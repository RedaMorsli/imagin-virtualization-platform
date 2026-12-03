# Development setup

Use this setup to work on the platform itself.

## Backend

Requirements: Python 3.11+, Docker, and the `k3d`, `kubectl` and `helm` CLIs on your `PATH` (the backend calls them to manage clusters).

```bash
pip install -r backend/requirements.txt
cd backend
python main.py            # or: uvicorn main:app --reload
```

The API listens on `http://127.0.0.1:8000`. FastAPI serves interactive API docs at `http://127.0.0.1:8000/docs`.

On startup the backend:

1. Creates the DuckDB database `index.db` in the working directory if it doesn't exist, and adds the default `admin` account.
2. Builds the `imagin-fl-worker:latest` image if it is missing.
3. Reconciles the provisions (Headlamp routes, and so on) of existing clusters.

File storage needs a MinIO server. The simplest option is to start only that service from the Compose file:

```bash
docker compose up -d minio
```

Then set `MINIO_ENDPOINT`, `MINIO_ROOT_USER` and `MINIO_ROOT_PASSWORD` for the backend (see [Configuration](../reference/configuration.md)).

## Frontend

The frontend is a [Godot 4.6](https://godotengine.org/) project in `frontend/`, using the GL Compatibility renderer.

1. Install Godot 4.6.
2. Open `frontend/project.godot` in the editor.
3. Run the project (++f5++).

A desktop build talks to `http://127.0.0.1:8000/` by default. Set the `API_URL` environment variable to point it at another backend. A web build always uses `<page origin>/api/`.

### Exporting the web build

The `frontend` Docker service serves the static files in `front-web/`. To update them, use **Project → Export… → Web** in Godot (preset in `frontend/export_presets.cfg`) and export to `front-web/index.html`. Then rebuild the container:

```bash
docker compose up -d --build frontend
```

### Translations

The UI is available in English and French. Translation files are in `frontend/res/translations/`. Add every new UI string to both languages.
