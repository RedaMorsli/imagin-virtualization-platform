# 5G core (free5gc)

The **5G core** provision turns a cluster into a complete simulated 5G network:

- **free5gc**: an open-source 5G core (AMF, SMF, UPF, NRF, AUSF, UDM, UDR, PCF, NSSF, …) deployed from the `towards5gs/free5gc` Helm chart.
- **UERANSIM**: a simulated gNB (base station) and UE (phone), deployed from the `towards5gs/ueransim` Helm chart.
- **free5gc web console**: the core's subscriber-management UI, published on the platform's domain.

!!! warning "Host requirement"
    The 5G core needs the **`gtp5g`** kernel module on the platform's Docker host. It is not available on Docker Desktop or in the Vagrant VM. Ask your administrator whether the instance supports 5G. See [5G host prerequisites](../installation/5g-prerequisites.md).

## Create a 5G cluster

1. In **Infrastructures**, click **+ New infrastructure**.
2. Enter a name. Use **2 or more nodes** for a more realistic deployment.
3. Under **Provisions**, tick **5G core**. You can also tick **Web UI (Headlamp)** to watch the pods come up.
4. Click **Create**.

Creating a 5G cluster takes about **5–7 minutes**: the platform waits until every free5gc and UERANSIM pod is ready. During that time it:

1. Adds the web console NodePort (**30500**) to the cluster's port mapping.
2. Installs the CNI reference plugins (`macvlan`, `ipvlan`, `static`, `tuning`) on every node.
3. Installs **Multus CNI**, so pods can have several network interfaces (N2, N3, N4, N6, …).
4. Installs the free5gc chart (and, by default, the UERANSIM chart) in the `free5gc` namespace.
5. Publishes the web console through Traefik.

## Open the web console

The web console URL is stored in the provision state. Get it from the [API](../reference/api.md):

```bash
curl -s "https://imagin.example.edu/api/infra/fetch?project_id=1" \
  -H "Authorization: Bearer $TOKEN" \
  | jq -r '.infras[].provisions[] | select(.type=="free5gc") | .state.web_console.url'
```

The URL has the form `https://<DOMAIN_NAME>/endpoints/free5gc-p<project-id>-<cluster-name>-<hash>/`. Sign in with the free5gc web console's default credentials (see the [free5gc documentation](https://free5gc.org/guide/)) and register subscribers (IMSI, keys, slices).

## Check the deployment

With the cluster's kubeconfig (**Copy kubeconfig** in the cluster menu):

```bash
kubectl -n free5gc get pods
```

All pods should be `Running`. To check that the simulated UE registered and got a PDU session, open a shell in the UE pod and ping through its tunnel interface:

```bash
UE_POD=$(kubectl -n free5gc get pods -o name | grep -- '-ue' | head -1)
kubectl -n free5gc exec -it "$UE_POD" -- ip addr show uesimtun0
kubectl -n free5gc exec -it "$UE_POD" -- ping -I uesimtun0 -c 3 8.8.8.8
```

## Advanced options (API only)

The UI deploys free5gc with default values. Through the [REST API](../reference/api.md#provision-types) you can also:

- skip UERANSIM (`deploy_ueransim: false`),
- change the namespace, chart versions or web console port,
- pass Helm values overrides (`free5gc_values`, `ueransim_values`).

```json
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
