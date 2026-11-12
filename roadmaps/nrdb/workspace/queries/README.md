# Queries

Shell work per quest, one folder per store, so every quest can be replayed:

| Folder | Extension | Replay with |
|--------|-----------|-------------|
| `mongo/` | `.js` | `mongosh --file` |
| `redis/` | `.redis` | `redis-cli < file` |
| `cql/` | `.cql` | `cqlsh -f` |
| `es/` | `.http` | your editor's HTTP client or `curl` |
| `cypher/` | `.cypher` | `cypher-shell -f` |
| `promql/` | `.promql` | the Prometheus UI or `promtool query` |
| `s3/` | `.sh` | `sh` |
