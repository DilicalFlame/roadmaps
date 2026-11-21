# Bazaar Lab

Your lab for the Cloud and Microservices roadmap. See the roadmap's `WORKSPACE.md` for the full guide. Quick start:

```bash
git init
cp .env.example .env
just up         # PostgreSQL, Kafka, MinIO, LocalStack
just cluster    # a three zone kind cluster
```

Run `just janitor` at the end of every session so nothing in your cloud account keeps billing.
