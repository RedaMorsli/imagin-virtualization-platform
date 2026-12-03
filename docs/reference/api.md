# REST API

The web app talks to a REST API that you can also call yourself, for automation or for options the UI doesn't show yet.

- **Base URL:** `https://<DOMAIN_NAME>/api/`
- **Interactive docs:** the backend is a FastAPI app, so Swagger UI is available at `/docs` on the backend (`http://127.0.0.1:8000/docs` in a [development setup](../installation/development.md)).
- **Authentication:** send `Authorization: Bearer <token>` on every request except login.

## Authentication

### Log in

The UI sends the **SHA-256 hex digest** of the password, not the password itself. Do the same when you call the API.

```bash
PASS_HASH=$(printf '%s' 'admin' | sha256sum | cut -d' ' -f1)
curl -s https://imagin.example.edu/api/auth/login \
  -H 'Content-Type: application/json' \
  -d "{\"username\":\"admin\",\"password\":\"$PASS_HASH\"}"
```

```json
{"token": "…", "user_id": 1, "username": "admin", "role": "admin"}
```

Tokens are valid for **24 hours**.

### Verify a token

`GET /auth/verify` returns `{user_id, username, role}`, or `401` if the token is invalid or expired.

## Endpoints

| Method | Path | Body / query | Description |
|---|---|---|---|
| `POST` | `/auth/login` | `{username, password}` | Get a session token. |
| `GET` | `/auth/verify` | – | Check the current token. |
| `POST` | `/projects/create` | `{project_name}` | Create a project. You are added as its admin. |
| `GET` | `/projects/fetch` | – | List your projects. |
| `POST` | `/infra/create` | `{project_id, infra_type: "cluster", infra_config, provisions}` | Create a k3d cluster and run its provisions. Returns once everything is installed. |
| `GET` | `/infra/fetch` | `?project_id=` | List clusters with node status and provision state. |
| `GET` | `/infra/kubeconfig` | `?project_id=&infra_id=` | Get the cluster's kubeconfig. |
| `POST` | `/infra/delete` | `{project_id, infra_id}` | Remove the provisions and delete the cluster. |
| `POST` | `/registry/create` | `{project_id, infra_config: {name, port}}` | Create a k3d container registry. |
| `GET` | `/registry/fetch` | `?project_id=` | List registries. |
| `POST` | `/experiments/create` | `{project_id, experiment_type: "fl_flower", experiment_config}` | Create a federated learning experiment. |
| `GET` | `/experiments/fetch` | `?project_id=` | List experiments. |
| `POST` | `/experiments/delete` | `{project_id, experiment_id}` | Delete an experiment and its runs. |
| `POST` | `/experiments/runs/launch` | `{experiment_id}` | Start a new run. Returns `{run_id}` right away. |
| `GET` | `/experiments/runs/fetch` | `?experiment_id=` | List runs with status and final metrics. |
| `GET` | `/storage/files` | `?project_id=` | List the project's files. |
| `POST` | `/storage/upload` | multipart: `project_id`, `file` | Upload a file. |
| `DELETE` | `/storage/file` | `{project_id, object_name}` | Delete a file. |

FL server containers call `/experiments/runs/metrics`, `/runs/complete` and `/runs/manage-clients` internally. You don't need to call them.

## Example: cluster with Headlamp and a 5G core

```json title="POST /api/infra/create"
{
  "project_id": 1,
  "infra_type": "cluster",
  "infra_config": { "name": "my-5g", "node_count": 2, "ports": [] },
  "provisions": [
    { "type": "headlamp", "config": { "port": 30080 } },
    { "type": "free5gc",  "config": { "deploy_ueransim": true, "web_console_port": 30500 } }
  ]
}
```

### `infra_config`

| Key | Type | Description |
|---|---|---|
| `name` | string | Cluster name. Must be unique on the platform. Becomes the k3d cluster name and the `k3d-<name>` kube context. |
| `node_count` | int ≥ 1 | Total nodes: 1 server plus `node_count − 1` agents. |
| `ports` | int[] | Extra NodePorts to publish on the cluster load balancer (`<port>:<port>`). Provisions add their own ports. |
| `registry_infra_id` | int | Optional. ID of a project registry the cluster should use. |

### Provision types

=== "headlamp"

    | Key | Default | Description |
    |---|---|---|
    | `port` | `30080` | NodePort for the Headlamp service. |

    State: `url`, `token`, `endpoint_id`, `path_prefix`, …

=== "free5gc"

    | Key | Default | Description |
    |---|---|---|
    | `namespace` | `free5gc` | Namespace for the charts. |
    | `deploy_ueransim` | `true` | Also deploy the UERANSIM gNB + UE simulator. |
    | `web_console` | `true` | Publish the free5gc web console through Traefik. |
    | `web_console_port` | `30500` | NodePort of the web console. |
    | `free5gc_chart_version` | `1.1.7` | `towards5gs/free5gc` chart version. |
    | `ueransim_chart_version` | `2.0.17` | `towards5gs/ueransim` chart version. |
    | `free5gc_values` / `ueransim_values` | – | Helm values overrides (objects). |

    State: `web_console.url`, `namespace`, chart versions, …

### `experiment_config` (`fl_flower`)

| Key | Type | Description |
|---|---|---|
| `name` | string | Experiment name. Must be unique. |
| `num_clients` | int | Number of Flower client containers. |
| `num_rounds` | int | Federated rounds (the UI uses `3`). |
| `cpu_limit` | string | CPU limit per client, for example `"500m"`. |
| `memory_limit_mb` | int | Memory limit per client in MB. |
| `metric_logging` | `"local"` \| `"wandb"` | Where metrics are logged. |
| `wandb_api_key`, `wandb_entity` | string | Required when `metric_logging` is `wandb`. |
| `client_selection.algorithm` | `"all"` \| `"random"` | Which clients train each round. |
| `client_selection.params.num_selected` | int | Clients per round for `random`. |
