# The Non-Relational Databases Workspace

How to organize the stores, queries and code you write while walking the nrdb roadmap. A ready to copy template lives in [`workspace/`](workspace).

```bash
cp -r roadmaps/nrdb/workspace ~/src/nrdb-hunter
```

```bash
cd ~/src/nrdb-hunter && git init
```

## Why one workspace

This roadmap reuses its own results all the time: the compose stack from E-Rank, your Bookshelf API, the shop access pattern table, your Bitcask engine that becomes an LSM, your RESP server that becomes a mini Redis and then a Redis compatible server, your Raft, your fault injection harness. When a quest says "put Redis in front of your Bookshelf API" or "run your harness on your Dynamo dungeon", all of it must be one `cd` away.

## Layout

```
nrdb-hunter/
├── stack/                compose files: the E-Rank stack, then replica sets, rings and clusters
│   └── .env              passwords for the stack (ignored by git)
├── queries/<store>/<id>.*   shell work per quest: .js, .redis, .cql, .http, .cypher, .promql
├── datasets/             downloaded data (ignored by git, sources noted in datasets/README.md)
├── code/                 a Cargo workspace for every program
│   ├── hunter/           your shared library: benchmark harness, fixtures, codecs
│   ├── apps/<id>/        applications and services: Bookshelf API, game backend, marketplace
│   └── engine/<id>/      engines, servers and clusters: bitcask, lsm, mini-redis, raft, dynamo
└── reports/              benchmark reports, postmortems, design and decision records
```

## The quest cycle

1. Start the stores the quest needs: `docker compose -f stack/compose.yaml up -d mongo redis`.
2. Work in a file, not only in a shell. Save shell sessions as `queries/<store>/<quest-id>.<ext>` so they can be replayed: `mongosh --file`, `redis-cli < file`, `cqlsh -f`, `cypher-shell -f`, and `.http` files for Elasticsearch.
3. Programs go under `code/apps/` or `code/engine/` as crates with tests from the first day.
4. Anything you measure gets a short write up in `reports/` with the command, the hardware and the numbers. Later quests compare against it.
5. Commit with the quest id in the message (`Clear quest nrdb/consumer-groups`), tick it in your hunter log, and run `python3 system.py status nrdb`.

## Rules that keep the workspace healthy

- **The stack is code.** Never change a running store by hand without writing the change into `stack/`. A fresh clone plus `docker compose up` must rebuild your world.
- **Everything binds to localhost.** Published ports use `127.0.0.1:port:port`. Passwords live in `stack/.env`, which git ignores.
- **Data is fetched, not committed.** Datasets stay in `datasets/`, with download commands in its README. Volumes stay in Docker, never in git.
- **Rule of two for code.** The second time you write the same helper (a benchmark loop, a RESP codec, a varint, a test cluster launcher), move it into `code/hunter` with a doc comment and a test.
- **Engines are projects.** Bitcask grows into an LSM, the LSM carries your document store, the Raft carries your replicated store. Build them as libraries, and let later crates depend on earlier ones instead of copying them.
- **Disposable clusters only.** Failover, partition, corruption and upgrade quests run on containers or VMs you can delete. Keep each cluster's compose file under `stack/` with a README of how to break it.
- **Benchmarks are reproducible.** A number without its command, versions and hardware does not go in `reports/`.

## Other languages

Everything above works the same in any language. Replace `code/` with the build tool of your language and keep the split: a shared library, applications, and engines that grow over the ranks. Go is a good fit for the distributed quests if you prefer it there.
