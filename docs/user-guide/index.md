# User guide

This guide walks through the IMAGIN web interface, from signing in to running a federated learning experiment.

## Typical workflow

```mermaid
flowchart LR
    A[Sign in] --> B[Create or open a project]
    B --> C[Create a registry<br/><small>optional</small>]
    B --> D[Create a cluster<br/><small>+ Headlamp / 5G core</small>]
    C -.-> D
    B --> E[Create an experiment]
    E --> F[Launch runs and<br/>read the metrics]
    B --> G[Upload files<br/>to storage]
```

## The interface

After you open a project, the left sidebar holds one tab per resource type:

![Project page](../assets/screenshots/project-detail.png)

| Tab | What it is for |
|---|---|
| **Infrastructures** | Kubernetes clusters (and their provisions) in the project. |
| **Experiments** | Federated learning experiments and their runs. |
| **Storage** | Files stored for the project. |
| **Container registry** | Private image registries for the project's clusters. |
| **Users** | Project membership. *Not available yet.* |

The breadcrumb at the top left (**Projects › project name**) takes you back to the project list. Your user name and the **Logout** button are at the top right.

## Pages

- [Signing in](sign-in.md)
- [Projects](projects.md)
- [Clusters](clusters.md)
- [Kubernetes dashboard (Headlamp)](headlamp.md)
- [5G core (free5gc)](5g-core.md)
- [Registries](registries.md)
- [Experiments (federated learning)](experiments.md)
- [Storage](storage.md)
