# The Server Lab

How to organize the code and infrastructure you build while walking this roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/server/workspace ~/src/server-hunter
```

```bash
cd ~/src/server-hunter && git init && just up
```

## Why one lab

This roadmap is not a pile of unrelated exercises. One system, the **Guild app**, grows from a single JSON API at E-Rank into a multi service platform with its own framework, certificate authority, identity provider, policy engine and attack kit. Everything you build protects, attacks or runs something you built before, so your code and your infrastructure should live together and stack up.

One lab repository gives you one isolated network, one place to bring the whole system up, one attack kit that runs in CI, and a history of everything you have built.

## The one rule

Everything here is built and broken in **your own environment**. The attack targets run on an `internal` Docker network with no route out, and the quests that attack real-feeling targets (Active Directory, routers, devices) use your own VMs and hardware. Never point any tool at a system, network or account you do not own.

## Layout

```
server-hunter/
├── compose.yaml          the lab: your services plus the stores they use, on an internal network
├── justfile              up, down, run, test, seed, attack, and per-service tasks
├── .env.example          every setting; copy to .env (which git ignores)
├── services/             one folder per service you build (guild-api, gateway, idp, ...)
│   └── guild-api/        the Guild app: starts here, grows through the ranks
├── lib/                  shared code you write twice (crypto helpers, middleware, clients)
├── lab/
│   ├── attacks/          the attack kit: one script per attack, each asserts the flaw is blocked
│   ├── targets/          deliberately vulnerable copies and third-party targets (Juice Shop, DVWA)
│   ├── ca/               your lab certificate authority and issued certificates (keys git-ignored)
│   └── notes/            your rules of engagement, diagrams and findings
├── vms/                  notes and scripts for the VM-based quests (AD, OpenWrt, devices)
├── infra/                Compose overrides, Kubernetes manifests, Terraform, as you reach them
└── .github/workflows/    CI: tests, linters, secret and dependency scans, and the attack kit
```

## The playground cycle

- `just run <service>` runs one service against the lab; `just up` brings the whole stack up on the isolated network and `just down` tears it down.
- When a quest is cleared, commit it. The service keeps growing in place rather than being thrown away, because the next quest usually extends it.
- Anything you write twice (a signing helper, a middleware, a client) moves into `lib/`, with tests, so later quests build on it instead of starting from zero.
- Dungeons, raids and bosses that are their own system (your framework, your CA, your IdP) get their own folder under `services/` or a top-level folder, and join the lab's Compose file.

## The attack kit

Every attack quest ends the same way: you reproduce the flaw against your own target, fix it, and add a script to `lab/attacks/` that runs the attack and asserts it is now blocked. `just attack` runs the whole kit against the running lab (on Windows `just` uses PowerShell 7 and also runs `*.ps1` attacks), and CI runs it on every push, so a regression fails the build. By the higher ranks the kit is a security regression suite covering injection, auth, authorization, crypto, protocols and your own memory safety.

## Keep secrets out of git

`.env`, `lab/ca/` private keys, and anything under a `secrets/` folder are git-ignored by the template. A `gitleaks` pre-commit hook and a CI scan keep real secrets out of history. Use the lab's Vault (or Compose secrets) for anything sensitive, never a committed file.
