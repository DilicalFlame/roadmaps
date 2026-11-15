# Cybersecurity: Attack, Defend, Investigate

From your first packet capture to a segmented lab range with a domain, a SIEM and a forensic casebook: systems, networks, web, crypto, detection and investigation, each one built, broken and fixed in your own lab.

**Status: in progress.** The E and D ranks are written (415 quests across 14 tracks, 46 assessment questions). The C, B, A, S and N ranks only hold placeholder bosses, so `lint` still reports them, and placement above D has no quests yet.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the sixteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E and D written) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate (E and D) |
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

Systems Foundations, Networks and Network Defense, Scripting and Security Tooling, Cryptography and Cryptanalysis, Web Application Security, Secure Development, Identity and Active Directory, Reverse Engineering, Binary Exploitation, Malware Analysis, Detection Engineering and SOC, Forensics and Incident Response, Cloud and Container Security, Threat Modeling, Risk and GRC, Hardware, Embedded and OT, Adversary Emulation and Purple Teaming. Malware Analysis and Adversary Emulation start at C and have no quests yet.

## The ranks

| Rank | Theme | Status |
|------|-------|--------|
| E | The Lab Awakens | 177 quests |
| D | Know the Terrain | 238 quests |
| C | Red and Blue | not written |
| B | Into the Internals | not written |
| A | Professional Engagements | not written |
| S | Forging the Arsenal | not written |
| N | National Level | not written |
