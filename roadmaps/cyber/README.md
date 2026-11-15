# Cybersecurity: Attack, Defend, Investigate

From your first packet capture to a segmented lab range with a domain, a SIEM and a forensic casebook: systems, networks, web, crypto, detection and investigation, each one built, broken and fixed in your own lab.

All seven ranks are written: 1076 quests across sixteen tracks, with 142 assessment questions. `lint` is clean, and placement at D leaves well over 500 open quests.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the sixteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E through N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate (E through A) |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |

```bash
python3 ../../system.py assess cyber
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.

## The one rule

Everything happens in **your own environment**: your VMs, containers, isolated lab networks, devices and cloud sandbox account. Every attack quest ends in a fix and a regression test. Never point a tool at a system, network or account you do not own.

## What you build

- **The Range**: an isolated, segmented lab built from code, with an attack box, hardened servers, a lab domain, an IDS and a router firewall.
- **The Ledger**: your own small banking web app, kept as a vulnerable copy and a fixed copy, with an attack kit in CI that proves every fix.
- **The Kit**: your own tools (scanner, sniffer, cracker, content discovery, recon pipeline, reports) behind a scope guard.
- **The Watchtower**: a SIEM with detections as code, runbooks and Atomic Red Team coverage.
- **The Casebook** and **the Register**: investigation reports, threat models, a risk register and policies.

## Tracks

Systems Foundations, Networks and Network Defense, Scripting and Security Tooling, Cryptography and Cryptanalysis, Web Application Security, Secure Development, Identity and Active Directory, Reverse Engineering, Binary Exploitation, Malware Analysis, Detection Engineering and SOC, Forensics and Incident Response, Cloud and Container Security, Threat Modeling, Risk and GRC, Hardware, Embedded and OT, Adversary Emulation and Purple Teaming. Malware Analysis and Adversary Emulation start at C; networking and some others start where they first make sense.

## The ranks

| Rank | Theme | Quests |
|------|-------|--------|
| E | The Lab Awakens | 177 |
| D | Know the Terrain | 238 |
| C | Red and Blue | 208 |
| B | Into the Internals | 178 |
| A | Professional Engagements | 161 |
| S | Forging the Arsenal | 80 |
| N | National Level | 34 |

At S-Rank you stop using tools and start building them: your own host sensor, NSM engine, fuzzing platform, decompiler, SIEM, forensic framework and emulation platform, each one tested against the attacks and defenses of the earlier ranks. N-Rank is the frontier: coordinated disclosure, research, standards work, upstream contribution and teaching.
