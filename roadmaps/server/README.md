# Servers, Identity and Security: From Sockets to Zero Trust

From your first socket to an identity platform of national level: server engineering, every kind of API, applied cryptography, and the whole of authentication and authorization, built and broken in your own lab.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the twenty skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E, D, C, B, A, S, N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [WORKSPACE.md](WORKSPACE.md) | how to organize your lab while you play |
| [workspace/](workspace) | a ready to copy lab template (Compose, justfile, attack kit) |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess server
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.

## What this roadmap is

A server is a long running program that accepts requests from clients it does not trust, over a network, and must stay correct, fast and secure. This roadmap covers that craft end to end, from the wire up to the research frontier, in **1737 quests across 20 tracks**:

- **Server engineering**: networking and protocols, HTTP servers and frameworks, API design (REST, GraphQL, gRPC), real time and streaming, data and state, concurrency and performance, distributed systems, protocols beyond the web, architecture, and operations.
- **Identity, access and cryptography**: applied cryptography, TLS and PKI, authentication, federated identity, enterprise and OS identity, authorization, machine and network identity, hardware and device identity, an attack lab, and defense engineering.

It is language agnostic: pick one main server language and build everything in it. One system, the **Guild app**, grows from a single JSON API into a multi service platform with its own framework, certificate authority, identity provider and policy engine, protected, attacked and hardened at every rank.

## The one rule

Everything is built and broken in **your own environment**. Attacking and exploiting anything you built or run locally is the point, and every attack quest ends in a fix and a regression test. Never touch a system, network or account you do not own, and no exploit here is for use against anyone else.

## The ranks

| Rank | Theme | What you reach |
|------|-------|----------------|
| E | First Contact | Sockets, HTTP, REST, a first login, a first certificate |
| D | The Request Lifecycle | A stateful, authenticated service with a database and TLS |
| C | The Hunter's Stack | Your own framework, CA, OAuth client and policy engine |
| B | Into the Internals | Your own HTTP/2, OIDC provider, consensus log and ciphers from spec |
| A | Production at Scale | Multi region, zero trust, enterprise PKI, post quantum |
| S | The Load-Bearing Layer | The things others build on: a broker, a TLS stack, an IdP, a crypto library |
| N | National Level | Standards, research, upstream work and teaching |
