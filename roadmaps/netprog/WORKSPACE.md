# The Net Hunter Workspace

How to organize the code, labs and captures you produce while walking this roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/netprog/workspace ~/src/net-hunter
```

```bash
cd ~/src/net-hunter && git init && make test
```

## Why one workspace

Network programs are never alone: a client needs a server, a router needs neighbors, a resolver needs authorities, and every one of them needs a network to run on. This roadmap grows a handful of programs (relay, tinystack, the DNS servers, toyhttp, evloop) for several ranks, and each one is tested against the others in the same lab. Keeping them in one repository with one lab means a quest at B-Rank can start your C-Rank resolver and your D-Rank chat server with one command.

## The one rule

Everything runs in **networks you own**: namespaces on this machine, your VMs, your home network and your devices. Put `lab/in-lab` in front of any scanner, flooder or spoofer you write; it refuses to run outside a named lab namespace. Radio quests transmit only where you are licensed or into a cable.

## Layout

```
net-hunter/
├── Makefile              builds and tests every project, runs the scenarios
├── lab/
│   ├── netlab            your lab tool (you write it at D-Rank, grow it every rank)
│   ├── in-lab            guard: run a command only inside a lab namespace
│   ├── topos/            topology files: nodes, links, addresses, link models
│   ├── scenarios/        scenario files: topology, steps, faults, assertions
│   └── runs/             logs and captures of every scenario run (ignored by git)
├── projects/             one folder per long lived program, each with its own build
│   ├── echo/  relay/  pcap/  tinystack/  dns/  toyhttp/  evloop/  libnet/  ...
├── captures/
│   └── golden/           small trimmed pcaps that prove a quest or feed a test
└── notes/                RFC checklists, sequence diagrams, measurement write ups
```

## The lab cycle

1. Describe the network in `lab/topos/<name>.toml` (the template has two examples of the format your netlab reads).
2. Write the quest's program in its project folder, with unit tests that need no network: parsers on byte strings, state machines on scripted events.
3. Write a scenario in `lab/scenarios/` that brings the topology up, starts your programs on nodes, asserts on their output and captures, and tears everything down.
4. `make test` runs unit tests; `make scenarios` runs every scenario. CI runs both from C-Rank on.
5. Promote the capture that proves the quest into `captures/golden/`.

## Specifications

For every protocol you implement, copy `notes/rfc-checklist.md` and turn each MUST and MUST NOT into a row linked to a test. The checklists become your conformance reports at B-Rank and A-Rank.

## Keep secrets out of git

Lab CA keys, VPN keys and anything under `secrets/` are ignored by the template. Generate them with a script so a fresh clone can recreate the whole lab.
