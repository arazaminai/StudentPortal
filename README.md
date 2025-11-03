# PGRSMS – Dockerized

This project is a .NET 8 MVC app with ASP.NET Core Identity and EF Core (SQL Server). Below are steps to run it locally with Docker.

## Prerequisites
- Docker Desktop
- (Optional) .NET SDK 8 if you want to run without Docker

## Run with Docker Compose
This will start both the web app and a SQL Server instance and wire them together.

```powershell
# From the repository root
docker compose up --build
```

Then open:
- App: http://localhost:8080
- Health check: http://localhost:8080/healthz

Notes:
- Connection string is overridden via environment variable `ConnectionStrings__DefaultConnection` to use the `sqlserver` container.
- Data Protection keys are persisted to a named volume (`dp_keys`) and the app reads the path from `DATAPROTECTION_KEYS_DIRECTORY`.
- File uploads under `wwwroot/Uploads` are persisted to a named volume (`uploads`).

### Useful commands
```powershell
# Stop containers
docker compose down

# Stop and remove volumes (DB, keys, uploads)
docker compose down -v

# View logs for the web app
docker compose logs -f web

# Exec into SQL Server container
docker exec -it pgrsms-sql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P Your_password123 -C
```

## Build a single image (without Compose)
```powershell
# Build image
docker build -t pgrsms:latest .

# Run image (expects external SQL Server reachable by connection string)
docker run --rm -it -p 8080:8080 `
  -e ASPNETCORE_ENVIRONMENT=Development `
  -e ConnectionStrings__DefaultConnection="Server=host.docker.internal,1433;Database=PgrsmsDb;User=sa;Password=Your_password123;TrustServerCertificate=True;MultipleActiveResultSets=true" `
  -e DATAPROTECTION_KEYS_DIRECTORY=/keys `
  -v pgrsms_keys:/keys `
  -v pgrsms_uploads:/app/wwwroot/Uploads `
  --name pgrsms-web pgrsms:latest
```

## Deploying to Render (or similar)
- This container now binds to the port provided via the `PORT` environment variable. Render sets this automatically.
- Set an environment variable for your DB connection, for example:
  - `ConnectionStrings__DefaultConnection` = your Azure SQL / external SQL Server connection string
- If you need sticky auth cookies across restarts, persist Data Protection keys by mounting a disk and setting `DATAPROTECTION_KEYS_DIRECTORY` to that mount point; otherwise cookies will be invalidated on redeploys.

## Migrations
The app applies EF Core migrations on startup and seeds roles/admin automatically. If the DB is empty, it will be created.

## Configuration overrides
- Any setting from `appsettings.json` can be overridden via environment variables. For example:
  - `ConnectionStrings__DefaultConnection`
  - `Logging__LogLevel__Default`

## Security
- The example SA password in `docker-compose.yml` is for local development only. Change it before using outside of local dev.
