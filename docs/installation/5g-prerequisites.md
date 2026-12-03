# 5G host prerequisites

The **5G core** provision deploys the free5gc core network, UERANSIM (a simulated gNB and UE) and the free5gc web console onto a k3d cluster, using the `towards5gs` Helm charts.

free5gc's User Plane Function (UPF) needs the out-of-tree **`gtp5g`** kernel module. Containers share the host kernel, so the module must be loaded on the **Docker host** *before* anyone creates a 5G cluster.

!!! warning "Supported hosts"
    **Linux only.** Docker Desktop (LinuxKit kernel) is not supported. WSL2 works only with a custom WSL2 kernel (see below). The [Vagrant VM](vagrant.md) does not build the module.

## Linux host

Run once per host, and again after every kernel upgrade:

```bash
# 1. SCTP is used by N2 (gNB <-> AMF)
sudo modprobe sctp

# 2. Build and install gtp5g (pin to the tag the towards5gs chart expects)
sudo apt-get update
sudo apt-get install -y git build-essential linux-headers-$(uname -r)
git clone -b v0.8.10 https://github.com/free5gc/gtp5g.git
cd gtp5g
make
sudo make install
sudo modprobe gtp5g

# 3. Verify
lsmod | grep gtp5g
lsmod | grep sctp
```

Load the modules on every boot:

```bash
echo gtp5g | sudo tee /etc/modules-load.d/gtp5g.conf
echo sctp  | sudo tee /etc/modules-load.d/sctp.conf
```

## WSL2 (Windows host)

The default WSL2 kernel does not include `gtp5g`. You need a custom kernel:

1. In a WSL2 Ubuntu distribution, clone Microsoft's kernel sources at the tag matching `uname -r`, build them with `Microsoft/config-wsl`, and build `gtp5g` out-of-tree against that kernel tree.
2. Copy the resulting `bzImage` to a Windows path and reference it from `%USERPROFILE%\.wslconfig`:

    ```ini
    [wsl2]
    kernel=C:\\path\\to\\bzImage
    ```

3. Run `wsl --shutdown`, restart the distribution, and run `sudo insmod gtp5g.ko`.
4. Run Docker Engine **inside that same distribution** (not Docker Desktop), so containers use the custom kernel.

## What the platform installs for you

You don't need to install anything in the cluster yourself. When a 5G cluster is created, the provisioner:

- Installs **Multus CNI** (thick daemonset) if it is missing, patched for k3s' CNI directories. free5gc pods need several network interfaces.
- Installs the **CNI reference plugins** (`macvlan`, `ipvlan`, `static`, `tuning`) on every node, which the N3/N4 network attachments need.
- Adds the **web console NodePort** (default `30500`) to the cluster's port mapping.
- Installs the charts with `helm` (included in the backend image).

Next: [create a 5G cluster](../user-guide/5g-core.md).
