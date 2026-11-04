---
name: db-studio
description: Open the local database of the repo you are in, in the browser (db-studio, Drizzle Studio UI), and give back the link. Use when the engineer says "db studio", "open the db", "connect to the db", "show me the database", "browse the rows", or "/db-studio".
---

# db-studio

Run from the repo the user is working in:

```bash
~/.claude/skills/db-studio/connect.sh
```

It finds the connection from `DATABASE_URL` in `.env` / `*/.env`, else from the repo's `docker-compose*.yml` (`POSTGRES_USER`/`PASSWORD`/`DB` and the port mapped to 5432). It refuses any non-local host, restarts db-studio on ports 4983/4984 (one database at a time), and prints the link.

Reply with the `open:` link and the database name. If it fails, show the error line; the usual cause is the database container not running (`docker ps`).
