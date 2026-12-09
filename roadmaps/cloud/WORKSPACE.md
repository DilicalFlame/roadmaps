# The Bazaar Lab

How to organize the code and infrastructure you build while walking this roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/cloud/workspace ~/src/bazaar-lab
```

```bash
cd ~/src/bazaar-lab && git init && just up && just cluster
```

## Why one lab

The quests are not isolated exercises. One system, the **Bazaar** (a marketplace of catalog, orders, inventory, payments, shipping, notify and accounts services), starts as one container at E-Rank, splits into services at C-Rank, runs on machinery you wrote yourself at B-Rank and S-Rank, and spreads across regions at A-Rank. Almost every quest extends something that already exists, so code, infrastructure and history belong together.

## Layout

```
bazaar-lab/
├── justfile              up, down, cluster, janitor, test, lint, scan
├── compose.yaml          backing stores, emulators and observability, by profile
├── services/             one folder per Bazaar service: code, tests, Dockerfile, chart values
├── infra/
│   ├── kind/             local cluster config (three nodes in three fake zones)
│   ├── terraform/        stacks per layer (network, data, cluster, apps) and modules
│   └── k8s/              Kustomize bases and overlays, Helm charts, GitOps config
├── systems/              what you build from B-Rank on: runtime, broker, Raft store, gateway, cloud
├── observe/              Prometheus, Grafana and collector config, dashboards as code
├── scripts/              janitor (sh and PowerShell) and other helpers
└── docs/
    ├── adr/              architecture decision records, one per decision
    └── postmortems/      every incident in your lab, written blameless
```

## The cycle

- `just up` starts PostgreSQL, Kafka, MinIO and LocalStack; `just up observe` adds Prometheus, Grafana and Jaeger. `just down` stops everything.
- `just cluster` creates the kind cluster, `just cluster-down` deletes it. Clusters are cheap: recreate them rather than repair them.
- When a quest is cleared, commit it. Services and infrastructure keep growing in place.
- Anything two services share (logging, tracing, auth middleware) moves into a small library with tests. Domain models are never shared.
- Every decision that a later quest could question gets an ADR in `docs/adr/`.

## The cloud bill

`just janitor` lists every resource in your cloud account that carries the lab's `project` tag, in every region. The E-Rank quest *The Janitor* grows it into a script that deletes them. Run it at the end of every session (on Windows `just` uses PowerShell 7 and runs `scripts/janitor.ps1`). Keep the budget alarm on, tag everything and destroy managed clusters, NAT gateways and databases the same day you create them.

## Secrets

`.env`, Terraform state, kubeconfigs and anything under `secrets/` are ignored by git. Run `just scan` (gitleaks) before pushing, and move real secrets into a secrets manager as soon as the D-Rank quests reach it.

## The one rule

Attack quests target only your own accounts, clusters and machines. Load tests hit only endpoints you own, within your provider's policy.
