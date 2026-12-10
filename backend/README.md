# ShelfSpace API

Spring Boot 3.3 REST API (Java 21, MySQL, Flyway, JWT). See the [main README](../README.md) for the overview.

```bash
docker compose up -d mysql   # from the repo root
./mvnw spring-boot:run       # http://localhost:8080, Swagger UI at /swagger-ui.html
./mvnw test                  # unit + Testcontainers integration tests (needs Docker)
```

- Code: `src/main/java/com/shelfspace/<feature>`, one package per feature (entity, repository, service, controller, `dto/`)
- Database changes: a new Flyway file in `src/main/resources/db/migration`
- Settings: environment variables listed in `.env.example`, read by `src/main/resources/application.yml`

## Demo data

`src/main/resources/db/seed/demo_data.sql` loads a full demo library: 30 titles with Open Library cover
artwork, 79 copies, members, active/overdue/returned loans, reservations, fines, notifications and wishlists.
It is re-runnable and only removes rows it created (users e-mails ending `@demo.shelfspace.dev`, the listed
ISBNs, and `DEMO-` barcodes).

```bash
mysql -h <host> -P <port> -u <user> -p <database> < src/main/resources/db/seed/demo_data.sql
```

Every seeded member (e.g. `priya.nair@demo.shelfspace.dev`) uses the password `Member@12345`; the extra
librarian is `librarian@demo.shelfspace.dev` with `Admin@12345`.

More: [API reference](../docs/api.md) · [Architecture](../docs/architecture.md) · [Testing](../docs/testing.md)
