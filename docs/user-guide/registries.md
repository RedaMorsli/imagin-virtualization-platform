# Registries

The **Container registry** tab manages private container image registries for the project. Each registry is a [k3d-managed registry](https://k3d.io/stable/usage/registries/) running on the platform host. Use one to share your own images with your clusters without publishing them on Docker Hub.

![Registry list](../assets/screenshots/registry-list.png)

## Create a registry

1. Open **Container registry** and click **+ New registry**.
2. Enter a **Registry name**, for example `labregistry`.
3. Choose a **Host port**: the port on the platform host where the registry listens (default `5000`). Each registry needs a free port.
4. Click **Create**.

![New registry dialog](../assets/screenshots/registry-new-dialog.png)

The platform starts a container named `k3d-<registry name>` that publishes the registry on `<host>:<host port>`.

## Push images

From the platform host (or any machine that can reach the host port):

```bash
docker tag my-app:latest localhost:5050/my-app:latest
docker push localhost:5050/my-app:latest
```

!!! note "Plain HTTP"
    The registry serves plain HTTP. Docker treats `localhost` registries as trusted automatically. To push from another machine, add `<host>:<port>` to `insecure-registries` in that machine's Docker daemon configuration.

## Use a registry from a cluster

Select the registry in the **Registry** field when you [create a cluster](clusters.md#create-a-cluster). Inside the cluster, refer to images as `k3d-<registry name>:<host port>/<image>`:

```yaml
spec:
  containers:
    - name: my-app
      image: k3d-labregistry:5050/my-app:latest
```
