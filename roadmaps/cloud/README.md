# Cloud and Microservices: Containers, Orchestration and Distributed Services

From a safe first cloud account to running a small cloud of your own: containers, Kubernetes, infrastructure as code, delivery, microservice design, messaging, distributed data, observability, reliability, security, serverless and platform engineering.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the eighteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your lab while you play |
| [workspace/](workspace) | a ready to copy lab template (Compose, kind, justfile, janitor) |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess cloud
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.

## What this roadmap is

**1146 quests across 18 tracks**, language agnostic: pick one service language and build everything in it. The field is larger than one language, so the catalog is larger than the usual 900.

- **Infrastructure**: cloud foundations, compute and virtualization, cloud networking, storage and managed data, containers, Kubernetes, infrastructure as code.
- **Services**: microservice architecture, APIs and service communication, messaging and event streams, data across services, distributed systems.
- **Operations**: continuous delivery and GitOps, observability, reliability and resilience, cloud security, serverless and edge, platform engineering and FinOps.

One system, the **Bazaar** marketplace, grows from a single container into a multi region platform. From B-Rank on you rebuild the layers under it yourself (a runtime, a broker, a Raft store, a sidecar, an operator), and at S-Rank you run it on a cloud you wrote.

## Two rules

- **Keep the bill at zero.** A budget alarm comes before the first resource, everything is tagged, and a teardown script runs after every session. Emulators and local clusters cover most early quests.
- **Attack only what you own.** Every security quest targets your own accounts, clusters and machines, and ends in a fix and a regression test.

## The ranks

| Rank | Theme | What you reach |
|------|-------|----------------|
| E | First Light | A safe account, a VM, a container, a pod and a pipeline |
| D | The Twelve Factors | Stateless services with databases, Terraform state, CI to a cluster, first queues and SLOs |
| C | Breaking the Monolith | The Bazaar split behind a gateway with GitOps, Kafka, sagas, a mesh and burn rate alerts |
| B | Into the Control Plane | Your own runtime, operator, Raft, sidecar, broker, TSDB and FaaS |
| A | Production at Scale | Active active regions, zero trust, an internal platform, DR and cost engineering |
| S | Sovereign Infrastructure | Campaigns that build a cloud, an orchestrator, a mesh, a broker and a database |
| N | National Level | Upstream work, standards, research, teaching and mentoring |
