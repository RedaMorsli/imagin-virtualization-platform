# Clusters

The **Infrastructures** tab lists the Kubernetes clusters of the project. Each cluster is a [k3d](https://k3d.io) cluster (lightweight k3s nodes running as Docker containers) on the platform host.

![Infrastructure list](../assets/screenshots/infra-list.png)

Each card shows:

| Field | Meaning |
|---|---|
| Name | The cluster name. |
| Status | **Running**: all nodes are ready. **Partially running**: some nodes are ready. **Stopped**: no node is ready. |
| *n / m* Nodes | Ready nodes / total nodes. |
| :material-dots-vertical: | Actions menu. |

!!! note
    The project's [registries](registries.md) also appear in this list, shown as *Stopped · 0 / 0 Nodes*. This is expected: a registry has no nodes.

## Create a cluster

1. Click **+ New infrastructure**.
2. Fill in **Basic cluster configuration**:

    | Field | Description |
    |---|---|
    | **Infrastructure name** | Unique name. It becomes the k3d cluster name and the kube context `k3d-<name>`. Use lowercase letters, digits and dashes. |
    | **Infrastructure type** | **Cluster** (the only type for now). |
    | **Number of nodes** | Total nodes: 1 control-plane (server) node plus *n − 1* worker (agent) nodes. |
    | **Registry** | Optional. A project [registry](registries.md) the cluster can pull images from. |

3. Under **Provisions**, tick the services to install once the cluster is up:

    | Provision | What it installs |
    |---|---|
    | **Web UI (Headlamp)** | A [Headlamp](headlamp.md) Kubernetes dashboard published on the platform's domain. |
    | **5G core** | A [free5gc 5G core with UERANSIM](5g-core.md). Needs a prepared Linux host. |

4. Click **Create**.

![New infrastructure dialog](../assets/screenshots/infra-new-dialog.png)

The dialog shows a spinner while the platform creates the cluster and installs the provisions. A plain cluster takes about 20–60 seconds. With a 5G core it takes 5–7 minutes. When it's done, the dialog closes and the cluster appears in the list.

If something goes wrong, the error message appears in the dialog. See [Troubleshooting](../reference/troubleshooting.md#clusters).

## Cluster actions

Click :material-dots-vertical: on a cluster card:

![Cluster actions menu](../assets/screenshots/infra-card-menu.png)

| Action | Effect |
|---|---|
| **Copy kubeconfig** | Copies the cluster's kubeconfig to your clipboard. |
| **Copy WebUI token** | Meant to copy the Headlamp sign-in token. In the current version it copies nothing for clusters created with the Headlamp provision; get the token as described in [Headlamp](headlamp.md#find-the-url-and-the-token). |
| **Delete** | Removes the provisions and their routes, then deletes the cluster and all its nodes. **This cannot be undone.** |

### Use `kubectl` with the kubeconfig

Save the copied kubeconfig to a file and point `kubectl` at it:

```bash
kubectl --kubeconfig ./democluster.yaml get nodes
```

```text
NAME                       STATUS   ROLES                  AGE   VERSION
k3d-democluster-agent-0    Ready    <none>                 2m    v1.x.y+k3s1
k3d-democluster-server-0   Ready    control-plane,master   2m    v1.x.y+k3s1
```

!!! warning "API server address"
    k3d publishes each cluster's API server on a random port of the **platform host**. The kubeconfig works from the host itself, or from any machine that can reach that host and port.

## Use a registry from a cluster

When you select a registry while creating a cluster, k3d configures the cluster nodes to use it. Push an image to the registry from the host and reference it in your manifests:

```bash
docker tag my-app:latest localhost:5050/my-app:latest
docker push localhost:5050/my-app:latest
```

```yaml
# inside the cluster, use k3d-<registry name>:<host port>
image: k3d-labregistry:5050/my-app:latest
```

See [Registries](registries.md) for details.
