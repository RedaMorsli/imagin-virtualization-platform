# Experiments (federated learning)

The **Experiments** tab runs **federated learning** (FL) experiments with the [Flower](https://flower.ai) framework. Several clients each train a model on their own slice of the data. A server combines their updates over several rounds, and no client ever sends its raw data.

An **experiment** is a saved configuration. Each **run** starts a new set of containers, trains, reports metrics to the platform, then cleans up.

![Experiment with its runs](../assets/screenshots/experiment-runs.png)

## What a run does

The built-in **Flower** template trains a small convolutional neural network on **MNIST** (handwritten digits):

```mermaid
flowchart LR
    subgraph net["Isolated network fl-net-&lt;run&gt;"]
        S[FL server<br/>FedAvg] <--> C0[Client 0<br/>MNIST shard 0]
        S <--> C1[Client 1<br/>MNIST shard 1]
        S <--> C2[Client 2<br/>MNIST shard 2]
    end
    S -- metrics, completion --> P[Platform backend]
```

- Each run gets its own Docker network, **one server container** and **N client containers**, all built from the `imagin-fl-worker` image.
- The MNIST training set is split into **N equal shards**, one per client (IID split). Clients download MNIST on first use.
- Each round, the selected clients train for one local epoch (SGD, learning rate 0.01, momentum 0.9). The server aggregates their weights with **FedAvg** and evaluates the global model on the clients.
- After every round the server sends the metrics (loss, and accuracy when available) to the platform. With W&B logging it also sends them to Weights & Biases.
- After the last round (3 rounds), the run is marked **Completed** and all its containers and its network are removed.

## Create an experiment

1. Open **Experiments** and click **New experiment**.

    ![No experiments yet](../assets/screenshots/experiments-empty.png)

2. **Flower** (under *Federated Learning*) is the selected template. Fill in the form:

    ![New experiment dialog](../assets/screenshots/experiment-new-dialog.png)

    | Field | Description |
    |---|---|
    | **Name** | Unique experiment name. |
    | **Clients** | Number of client containers (data shards). |
    | **Client selection algorithm** | **All**: every client trains in every round. **Random**: a random subset trains each round. |
    | **Number of clients per round** | *(Random only)* How many clients are selected each round. |
    | **Client CPU limit** | CPU per client container, in millicores (`1000 m` = 1 CPU). |
    | **Client memory limit** | Memory per client container, in MiB. |
    | **Metrics logging** | **Local**: metrics are stored by the platform. **Wandb**: also sent to Weights & Biases. |

3. Click **Create**.

!!! tip "Sizing the clients"
    - Each client loads PyTorch and the MNIST data. Give it **at least 1000 MiB** of memory, or the kernel may kill it (out of memory).
    - CPU sets the speed. With `500 m`, one round can take several minutes. With `2000 m` or more, a full 3-round run usually finishes in a few minutes.
    - The platform host must have enough CPU and memory for *Clients × limits* plus the server.

### Client selection

With **Random**, the server draws *k* clients each round. The clients that are not selected are **paused** (their containers are frozen) for that round and resumed afterwards. This simulates devices that are unavailable, and the run uses less CPU.

### Weights & Biases logging

Pick **Wandb** in **Metrics logging** to show two more fields:

![W&B fields](../assets/screenshots/experiment-new-dialog-wandb.png)

| Field | Description |
|---|---|
| **Wandb Key** | Your W&B API key, from <https://wandb.ai/authorize>. |
| **Wandb entity** | Your W&B user name or team. Leave empty for your default entity. |

Runs then appear in W&B under the **project named after your IMAGIN project**, with the **experiment name** as the run name. The server logs global metrics (`global/loss`, …). Each client logs its own training metrics in a run suffixed `-client-<n>`.

!!! warning
    The W&B key is stored with the experiment configuration. Use a key you can revoke.

## Launch a run

Each experiment card shows its configuration and its runs:

![Experiment card](../assets/screenshots/experiment-card.png)

Click **Launch run**. A new row appears at the top of the run list:

| Status | Meaning |
|---|---|
| **Provisioning** | The platform is creating the network and containers. |
| **Running** | Training rounds are in progress. |
| **Completed** | All rounds finished. The final metrics are shown on the right (for example `loss 0.041`). |
| **Failed** | The run could not start or crashed. See [Troubleshooting](../reference/troubleshooting.md#experiments). |

Each row also shows the run's start time (`YYYY-MM-DD HH:MM`).

You can launch the same experiment as many times as you like. Each run is independent, so you can compare runs, for example with different random client selections.

Click the experiment's title bar to unfold or fold its card. Unfolding it loads the latest runs. While a run is **Provisioning** or **Running**, the list refreshes every 5 seconds until the run ends.

## Delete an experiment

Click **Delete** on the experiment card. Any run still in progress is stopped and its containers removed, then the experiment, its runs and their metrics are deleted. **This cannot be undone.**

## Watching a run in detail

Administrators can follow a run live on the platform host:

```bash
docker ps --filter name=fl-                 # fl-server-<run>, fl-client-<run>-<n>
docker logs -f fl-server-<run>              # round progress and global metrics
docker logs -f fl-client-<run>-0            # local training of client 0
```

The full per-round metrics are also available from the API: `GET /api/experiments/runs/fetch?experiment_id=<id>` returns `rounds_data` for every run.
