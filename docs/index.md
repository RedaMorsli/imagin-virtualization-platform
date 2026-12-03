# IMAGIN Virtualization Platform

IMAGIN gives students and researchers a browser interface for deploying and managing virtual infrastructure without writing Docker or Kubernetes commands by hand.

![IMAGIN project list](assets/screenshots/projects-list.png)

## What you can do

<div class="grid cards" markdown>

-   :material-kubernetes: **Kubernetes clusters**

    ---

    Create multi-node [k3d](https://k3d.io) clusters in a few clicks, download their kubeconfig and delete them when you're done.

    [:octicons-arrow-right-24: Clusters](user-guide/clusters.md)

-   :material-view-dashboard: **Kubernetes dashboard**

    ---

    Add a [Headlamp](https://headlamp.dev) web UI to any cluster, published on the platform's own domain.

    [:octicons-arrow-right-24: Headlamp](user-guide/headlamp.md)

-   :material-antenna: **5G core networks**

    ---

    Deploy a free5gc 5G core with a UERANSIM gNB/UE simulator and the free5gc web console.

    [:octicons-arrow-right-24: 5G core](user-guide/5g-core.md)

-   :material-brain: **Federated learning**

    ---

    Run [Flower](https://flower.ai) experiments with configurable clients, resource limits, client selection and optional Weights & Biases logging.

    [:octicons-arrow-right-24: Experiments](user-guide/experiments.md)

-   :material-package-variant: **Container registries**

    ---

    Create private registries that your clusters can pull images from.

    [:octicons-arrow-right-24: Registries](user-guide/registries.md)

-   :material-folder-upload: **Project storage**

    ---

    Upload and manage files for each project, stored in S3-compatible object storage.

    [:octicons-arrow-right-24: Storage](user-guide/storage.md)

</div>

## Concepts

**Project**
:   A workspace that groups everything you create: clusters, registries, experiments and files. You only see the projects you are a member of.

**Infrastructure (cluster)**
:   A Kubernetes cluster that runs as Docker containers on the platform host. A cluster can have **provisions**: services installed automatically after it is created, such as Headlamp or a 5G core.

**Registry**
:   A container image registry linked to a project. You can attach one to a cluster when you create it.

**Experiment and run**
:   An experiment is a saved federated learning configuration. Each time you **launch a run**, the platform starts a fresh set of server and client containers, trains, collects metrics and cleans up.

## Where to start

- **Administrators** who are setting up an instance: read [Installation](installation/index.md).
- **Users** of an existing instance: start with [Signing in](user-guide/sign-in.md).
