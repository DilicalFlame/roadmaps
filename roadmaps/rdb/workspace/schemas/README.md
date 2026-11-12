# Schemas

One folder per database you build and reuse across quests: `schema.sql` creates it, `seed.sql` fills it.

```bash
./q reset bookshop pg
```

Keep both files safe to run twice (`DROP ... IF EXISTS`, `CREATE ... IF NOT EXISTS`).
