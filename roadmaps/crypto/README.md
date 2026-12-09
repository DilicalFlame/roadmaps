# Cryptography: Ciphers, Proofs and Protocols

From Caesar's shift to the research frontier: classical ciphers, the mathematics underneath, symmetric and public key primitives built from their standards, protocols, side channels, cryptanalysis, proofs, post-quantum schemes, zero knowledge and computing on secrets, each one built, broken and fixed in your own lab.

1096 quests across fourteen tracks, with 122 assessment questions. The catalog is larger than the series default because the field is: it spans number theory to hardware, and every track runs from its first sensible rank to the frontier. Placement at D leaves over 800 open quests, placement at C over 580.

| File | What it is |
|------|------------|
| [roadmap.toml](roadmap.toml) | rank themes and the fourteen skill tracks |
| [quests/](quests) | the catalog, one TOML file per rank (E through N) |
| [assessment.toml](assessment.toml) | the question bank, two questions per track and gate (E through A) |
| [CATALOG.md](CATALOG.md) | the whole catalog as a Markdown tasklist (generated) |
| [WORKSPACE.md](WORKSPACE.md) | how to lay out the code you write along the way |
| [latex/](latex) | hand written chapters of the PDF codex |
| [build.sh](build.sh) | builds CATALOG.md and all PDFs |
| [build.ps1](build.ps1) | the same build from PowerShell |

```bash
python3 ../../system.py assess crypto
```

```bash
./build.sh
```

PDFs land in `build/` and your personal files (profile and hunter log) in `hunter/`. Both folders are ignored by git.

## The two rules

- **Learn by building, protect with vetted code.** You implement every primitive yourself to learn it. Real secrets go through vetted libraries until your code has been reviewed, fuzzed and audited.
- **Attack only what is yours.** Every oracle, server and device you attack runs in your own lab, and every attack ends in a fix and a regression test. Bugs in other people's code go to their maintainers first.

## What you build

- **The Armory**: your own library, from a first SHA-256 test to constant time assembly and verified code.
- **The Breaker**: your cryptanalysis toolkit, from Caesar solvers to trail search, lattice attacks and side channels.
- **The Vault**: a file encryption tool that grows into a specified, multi recipient, post-quantum ready format.
- **The Courier**: an end to end encrypted messenger with X3DH, the Double Ratchet, MLS groups and key transparency.
- **The Notebook** and **the lab**: SageMath notes for the mathematics, and VMs, a CA, HSMs and the Keystone KMS for deployment.

## Tracks

| Track | Ranks | Covers |
|-------|-------|--------|
| Number Theory and Algebra | E to N | modular arithmetic, finite fields, factoring, discrete logs, lattices |
| Classical Ciphers and History | E to N | pen and paper ciphers, Enigma, Lorenz and the history of breaking them |
| Symmetric Ciphers and Modes | E to N | AES, ChaCha20, modes, AEAD, lightweight and wide block designs |
| Hashes, MACs and KDFs | E to N | SHA-2, SHA-3, BLAKE, HMAC, password hashing, Merkle structures |
| Public Key: RSA, Diffie-Hellman, Signatures | E to N | RSA with padding, DH, ElGamal, DSA, HPKE, OPRFs, credentials |
| Elliptic Curves and Pairings | D to N | X25519, Ed25519, ECDSA, Ristretto, pairings, BLS, isogenies |
| Protocols: TLS, Messaging, Key Exchange | E to N | TLS 1.3, SSH, Noise, WireGuard, Signal, MLS, PAKEs |
| Implementation and Side Channels | D to N | constant time code, timing, cache, power and fault attacks, masking |
| Cryptanalysis | D to N | oracle attacks, differential, linear and algebraic cryptanalysis, lattice attacks |
| Provable Security and Formal Methods | D to N | games, reductions, ProVerif, Tamarin, EasyCrypt, verified code |
| Post-Quantum Cryptography | C to N | LWE, ML-KEM, ML-DSA, SLH-DSA, FN-DSA, codes, isogenies |
| Zero Knowledge and Proof Systems | C to N | sigma protocols, Groth16, PLONK, STARKs, folding |
| Computing on Secrets: MPC, FHE, Threshold | D to N | secret sharing, OT, garbled circuits, FHE, FROST, PIR, PSI |
| Applied Engineering: Keys, PKI, Deployment | E to N | libraries, randomness, PKI, KMS and HSM, migration, compliance |

## The ranks

| Rank | Theme | Quests |
|------|-------|--------|
| E | The First Cipher | 121 |
| D | Keys and Locks | 158 |
| C | The Cryptopals Road | 235 |
| B | Inside the Machine | 230 |
| A | Professional Grade | 191 |
| S | Forging the Primitives | 114 |
| N | National Level | 47 |

At S-Rank you stop writing primitives and start building what others build on: a TLS library, a proof system, an FHE library, a side channel lab, a post-quantum suite, a verified core and a cipher of your own put up for public cryptanalysis. N-Rank is the frontier: original research, standards work, upstream contributions, coordinated disclosure and teaching.
