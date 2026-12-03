# Kubernetes dashboard (Headlamp)

The **Web UI (Headlamp)** provision installs [Headlamp](https://headlamp.dev), a web-based Kubernetes dashboard, into a cluster and publishes it on the platform's own domain. You can inspect nodes, workloads, logs and events from the browser, without `kubectl`.

![Headlamp overview of a cluster](../assets/screenshots/headlamp-overview.jpg)

## Enable it

Tick **Web UI (Headlamp)** under **Provisions** when you [create a cluster](clusters.md#create-a-cluster).

![Headlamp provision selected](../assets/screenshots/infra-new-dialog.png)

When it creates the cluster, the platform:

1. Installs Headlamp in the `kube-system` namespace, exposed on NodePort **30080**.
2. Creates a `headlamp-admin` service account and a sign-in token for it.
3. Publishes the dashboard through Traefik at:

    ```text
    https://<DOMAIN_NAME>/endpoints/headlamp-p<project-id>-<cluster-name>-<hash>/
    ```

## Find the URL and the token

In the **Infrastructures** list:

- **Click the cluster card** to open the dashboard in a new tab.
- Click :material-dots-vertical: › **Copy WebUI token** to copy the sign-in token.

The URL and token are stored with the cluster's provision, so you can also get them from the [REST API](../reference/api.md):

```bash
curl -s "https://imagin.example.edu/api/infra/fetch?project_id=1" \
  -H "Authorization: Bearer $TOKEN" \
  | jq '.infras[] | select(.infra_config.name=="democluster")
        | .provisions[] | select(.type=="headlamp") | .state | {url, token}'
```

```json
{
  "url": "https://imagin.example.edu/endpoints/headlamp-p1-democluster-67700873/",
  "token": "eyJhbGciOiJSUzI1NiIsImtpZCI6..."
}
```

!!! warning "Treat the token like a password"
    The token gives **cluster-admin** access to the cluster. Don't share it outside your project.

## Sign in to Headlamp

1. Open the dashboard (click the cluster card).
2. Paste the token into **ID token**.
3. Click **Authenticate**.

![Headlamp authentication](../assets/screenshots/headlamp-login.jpg)

You land on the cluster overview: CPU, memory, pods, nodes and recent events. Use the left menu to browse **Nodes**, **Workloads**, **Storage**, **Network** and more.

![Headlamp nodes page](../assets/screenshots/headlamp-nodes.jpg)

!!! tip "\"Lost connection to the cluster\" right after creation"
    During the first minute after a cluster is created, Headlamp may show a red *Lost connection to the cluster* banner while system pods are still starting. Dismiss it or click **Try Again**.

## Removing the dashboard

The dashboard is removed together with the cluster. When you **Delete** the cluster, the platform also deletes its Traefik route.
