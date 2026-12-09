---
name: setup-project
description: >-
  Sets up, builds, runs, and verifies TabibConnect-BackOffice locally using Docker
  Compose. Use this skill whenever the user asks to set up, run, start, restart,
  rebuild, or verify TabibConnect-BackOffice locally.
---

# Setup TabibConnect-BackOffice Locally

Follow this runbook to set up, run, and verify `TabibConnect-BackOffice` locally using Docker.

## 1. Check Prerequisites

Verify that Docker and Docker Compose are installed and the Docker daemon is running:

```powershell
docker --version
docker compose version
docker info --format '{{.ServerVersion}}'
```

If `docker info` fails, ask the user to start Docker Desktop before continuing.

## 2. Build and Start the Application

From the repository root (`TabibConnect-BackOffice.sln` directory), build and start the container in detached mode:

```powershell
docker compose up --build -d
```

This builds the multi-stage `.NET 5.0` image from `Dockerfile` and exposes the app on `http://localhost:5000`.

## 3. Verify the Setup

1. Check that the container is running and mapped to port `5000`:

   ```powershell
   docker compose ps
   docker compose logs --tail=30
   ```

   Confirm the logs include `Now listening on: http://[::]:5000` and `Application started.`.

2. Verify the HTTP endpoint responds with status `200` and renders the app shell:

   ```powershell
   $resp = Invoke-WebRequest -Uri "http://localhost:5000" -UseBasicParsing
   Write-Output "HTTP Status: $($resp.StatusCode)"
   Write-Output "Has TabibConnect Title: $($resp.Content -match 'TabibConnect')"
   Write-Output "Has Root Div: $($resp.Content -match '<div id=\"root\"></div>')"
   ```

   All checks must succeed (`HTTP Status: 200`, `True`, `True`).

## 4. Runtime Notes & Lifecycle Commands

- **Application URL:** `http://localhost:5000`
- **Backend API Dependency:** The UI calls `TabibConnect.Api` from the browser on `http://localhost:5190` (`API_BASE_URL` in `TabibConnect-BackOffice/Views/Home/Index.cshtml`). If API requests fail in the UI, remind the user to start `TabibConnect.Api` on port `5190`.
- **Stop the container:** `docker compose down`
- **Rebuild cleanly without cache:** `docker compose build --no-cache; docker compose up -d`

## 5. Troubleshooting

- **Port `5000` already in use:** Identify the conflicting process (`Get-NetTCPConnection -LocalPort 5000`) or update the host port mapping in `docker-compose.yml` (for example `"5050:5000"`).
- **Build context or NuGet issues:** Run `docker compose build --no-cache` and inspect `docker compose logs`.
