# Sonarr

## Postgres Setup

### Spin up the environment (at least once)

```shell
docker compose up -d

# Wait for everything to spin up
```

### Stop Sonarr so we can update `./config/config.xml`

```shell
docker compose down sonarr
```

### Update `./config/config.xml` to include the Postgres connection

```xml
  <PostgresUser>sonarr</PostgresUser>
  <PostgresPassword>sonarr</PostgresPassword>
  <PostgresPort>5432</PostgresPort>
  <PostgresHost>postgres</PostgresHost>
```

### Run the initial migrations

```shell
docker compose up sonarr
# Once migrations have finished running, stop the process
```

### Migrate the Sqlite database to Postgres

```shell
./setup/migrate-sonarr-db-to-postgres.sh
```

### Start Sonarr

```shell
docker compose up -d sonarr
```