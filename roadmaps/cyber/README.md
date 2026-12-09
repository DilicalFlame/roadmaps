# Cybersecurity: Attack, Defend, Investigate

From your first packet capture to a segmented lab range with a domain, a SIEM and a forensic casebook: systems, networks, web, crypto, detection and investigation, each one built, broken and fixed in your own lab.

All seven ranks are written: 1213 quests across sixteen tracks, with 150 assessment questions. Every track runs from its first sensible rank to the frontier, modern domains (AI and ML security, email authentication, OSINT, mobile, threat intelligence, smart contracts, privacy engineering, DevSecOps) are woven through, `lint` is clean, and placement at D leaves well over 500 open quests.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the sixteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E through N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate (E through A) |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [latex/](latex) | hand written chapters of the PDF codex |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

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

Systems Foundations, Networks and Network Defense, Scripting and Security Tooling, Cryptography and Cryptanalysis, Web Application Security, Secure Development, Identity and Active Directory, Reverse Engineering, Binary Exploitation, Malware Analysis, Detection Engineering and SOC, Forensics and Incident Response, Cloud and Container Security, Threat Modeling, Risk and GRC, Hardware, Embedded and OT, Adversary Emulation and Purple Teaming. Every track now has a gentle first-contact rung, including Malware Analysis (which starts with lab isolation and safe handling) and Adversary Emulation (which starts with the attacker mindset, the kill chain, and scope and authorization) before either reaches hands-on work at C.

## The ranks

| Rank | Theme | Quests |
|------|-------|--------|
| E | The Lab Awakens | 188 |
| D | Know the Terrain | 273 |
| C | Red and Blue | 254 |
| B | Into the Internals | 215 |
| A | Professional Engagements | 167 |
| S | Forging the Arsenal | 82 |
| N | National Level | 34 |

At S-Rank you stop using tools and start building them: your own host sensor, NSM engine, fuzzing platform, decompiler, SIEM, forensic framework and emulation platform, each one tested against the attacks and defenses of the earlier ranks. N-Rank is the frontier: coordinated disclosure, research, standards work, upstream contribution and teaching.
