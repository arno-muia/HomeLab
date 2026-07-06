# Arnold Home Server

## Project Overview

This is a Docker-based home server running on a dedicated Ubuntu machine on the local network. The server provides self-hosted services accessible from within the local network, with a reverse proxy for unified access.

## Purpose of the Server

- Self-hosted cloud storage (Nextcloud)
- Container management (Portainer)
- Network file sharing (Samba)
- Reverse proxy for unified web access (Caddy)
- Future services planned: media streaming (Jellyfin), gaming servers (Minecraft), database services (PostgreSQL), and monitoring (Uptime Kuma)

## Current Architecture

The server uses Docker Compose to manage containerized services. Services are organized into stack directories under `/srv/docker/stacks/`. A two-network architecture separates frontend-facing services from backend/internal services.

### Network Layout

| Network     | Subnet          | Purpose                        | Connected Containers                     |
|-------------|-----------------|--------------------------------|------------------------------------------|
| `frontend`  | 172.19.0.0/16   | Public-facing services         | caddy, portainer, nextcloud              |
| `backend`   | 172.20.0.0/16   | Internal/database services     | nextcloud-db, nextcloud-redis, nextcloud |
| `homeserver`| 172.18.0.0/16   | Reserved/unused                | (empty)                                  |

## Directory Structure

```
/srv/
├── backups/                          # System-level backups (empty)
├── docker/                           # Main Docker project root
│   ├── .git/                         # Git repository (no commits yet)
│   ├── backups/                      # Docker-level backups (empty)
│   ├── data/                         # Persistent application data
│   │   ├── caddy/                    # Caddy data and config
│   │   ├── mariadb/                  # MariaDB database files
│   │   ├── nextcloud/                # Nextcloud application files
│   │   ├── redis/                    # Redis cache data
│   │   └── samba/                    # Samba configuration
│   │       └── smb.conf              # Single root share config
│   ├── docs/                         # Documentation
│   │   └── README.md                 # Existing project README
│   ├── games/                        # Placeholder for game services (empty)
│   ├── jellyfin/                     # Placeholder for Jellyfin (empty)
│   ├── nextcloud/                    # Placeholder directory (empty)
│   ├── postgres/                     # Placeholder for PostgreSQL (empty)
│   ├── scripts/                      # Utility scripts
│   │   └── update.sh                 # Docker update script
│   ├── stacks/                       # Docker Compose stacks
│   │   ├── core/caddy/               # Caddy reverse proxy stack
│   │   ├── database/                 # Placeholder (empty)
│   │   ├── games/                    # Placeholder (empty)
│   │   ├── jellyfin/                 # Placeholder (empty)
│   │   ├── media/                    # Placeholder (empty)
│   │   ├── monitoring/               # Placeholder (empty)
│   │   ├── nextcloud/                # Nextcloud stack (active)
│   │   ├── portainer/                # Portainer stack (active)
│   │   ├── postgres/                 # Placeholder (empty)
│   │   └── storage/                  # Samba stack (active)
│   ├── uptime-kuma/                  # Placeholder for Uptime Kuma (empty)
│   └── volumes/                      # Docker bind mount volumes
│       └── portainer/                # Portainer persistent data
├── games/                            # System-level games directory (empty)
├── media/                            # System-level media directory (empty)
└── storage/                          # Shared user data (NAS-style)
    ├── Backups/                      # Backup destination
    ├── Documents/                    # Shared documents
    ├── Games/                        # Game-related files
    ├── Media/                        # Media library
    ├── Photography/                  # Photo library
    ├── Projects/                     # Project files
    ├── Shared/                       # General shared files
    └── nextcloud/                    # Private Nextcloud data (not shared)
```

## Installed Services

### Active Services

| Service    | Container Name  | Image                      | Status | Port(s)          |
|------------|-----------------|----------------------------|--------|------------------|
| Caddy      | caddy           | caddy:latest               | Up     | 80, 443          |
| Portainer  | portainer       | portainer/portainer-ce:lts | Up     | 8000, 9443       |
| Nextcloud  | nextcloud       | nextcloud:latest           | Up     | 8080             |
| MariaDB    | nextcloud-db    | mariadb:11                 | Up     | (internal)       |
| Redis      | nextcloud-redis | redis:7-alpine             | Up     | (internal)       |
| Samba      | samba           | dperson/samba:latest       | Up     | 139, 445         |

### Stopped/Test Containers

| Container Name | Image       | Status  |
|----------------|-------------|---------|
| sharp_merkle   | hello-world | Exited  |

## Docker Stacks

### Stack: core/caddy
- **File:** `/srv/docker/stacks/core/caddy/compose.yaml`
- **Purpose:** Reverse proxy for all web services
- **Image:** caddy:latest
- **Ports:** 80:80, 443:443
- **Networks:** frontend
- **Volumes:** Caddyfile (bind), data, config

### Stack: portainer
- **File:** `/srv/docker/stacks/portainer/compose.yaml`
- **Purpose:** Docker container management UI
- **Image:** portainer/portainer-ce:lts
- **Ports:** 8000:8000, 9443:9443
- **Networks:** frontend
- **Volumes:** docker.sock, portainer data

### Stack: storage (Samba)
- **File:** `/srv/docker/stacks/storage/compose.yaml`
- **Env file:** `/srv/docker/stacks/storage/.env`
- **Purpose:** Network file sharing (SMB/CIFS)
- **Image:** dperson/samba:latest
- **Container name:** samba
- **Ports:** 139:139, 445:445
- **Networks:** frontend
- **Volumes:** `/srv/storage` (root share), `/srv/docker/data/samba` (config)
- **Authentication:** User-based (arno12), guest access disabled
- **Share:** `Storage` → `/srv/storage`
- **Note:** `/srv/storage/nextcloud` is excluded via Samba veto

### Stack: nextcloud
- **File:** `/srv/docker/stacks/nextcloud/compose.yaml`
- **Purpose:** Cloud file storage and sync
- **Services:** nextcloud, mariadb, redis
- **Ports:** 8080:80 (nextcloud only)
- **Networks:** frontend + backend
- **Volumes:** Multiple bind mounts including `/srv/storage/*` for external storage

## Storage Layout

| Path                          | Purpose                          | Owner        |
|-------------------------------|----------------------------------|--------------|
| `/srv/docker/data/caddy`      | Caddy TLS certs and config       | arno12       |
| `/srv/docker/data/mariadb`    | MariaDB database files           | uid 999      |
| `/srv/docker/data/nextcloud`  | Nextcloud application files      | arno12       |
| `/srv/docker/data/redis`      | Redis persistence data           | uid 999      |
| `/srv/docker/volumes/portainer`| Portainer state                  | root         |
| `/srv/docker/data/samba`      | Samba configuration (smb.conf)   | root         |
| `/srv/storage/Backups`        | Backup destination               | arno12       |
| `/srv/storage/Documents`      | Shared documents                 | arno12       |
| `/srv/storage/Games`          | Game files                       | arno12       |
| `/srv/storage/Media`          | Media library                    | arno12       |
| `/srv/storage/Photography`    | Photo library                    | arno12       |
| `/srv/storage/Projects`       | Project files                    | arno12       |
| `/srv/storage/Shared`         | General shared files             | arno12       |
| `/srv/storage/nextcloud`      | Private Nextcloud data           | www-data     |

## Reverse Proxy Overview

Caddy serves as the reverse proxy on port 80 using **hostname-based routing**. The Caddyfile defines the following virtual hosts:

| Hostname         | Target              | Description                    |
|------------------|---------------------|--------------------------------|
| `cloud.home`     | nextcloud:80        | Nextcloud cloud storage        |
| `portainer.home` | portainer:9000      | Portainer management UI        |
| `*` (default)    | "Arnold Home Server"| Default response               |

**Note:** Caddy currently only listens on port 80 (HTTP). Port 443 is mapped in the compose file but no TLS configuration is present in the Caddyfile.

## Current Access Methods

| Service    | URL                                      | Port  |
|------------|------------------------------------------|-------|
| Caddy      | http://192.168.2.105                     | 80    |
| Portainer  | http://portainer.home                    | 80    |
| Portainer  | https://192.168.2.105:9443               | 9443  |
| Portainer  | http://192.168.2.105:8000                | 8000  |
| Nextcloud  | http://cloud.home                        | 80    |
| Nextcloud  | http://192.168.2.105:8080                | 8080  |
| Samba      | \\192.168.2.105\Storage                  | 445   |
| SSH        | ssh arno12@192.168.2.105                 | 22    |

**Note:** To use hostname-based URLs (`cloud.home`, `portainer.home`), add the following entries to your client's hosts file:

```
192.168.2.105 cloud.home
192.168.2.105 portainer.home
```

## Current Project Status

- **Project phase:** Initial setup / early deployment
- **Git repository:** Initialized but no commits made
- **Active stacks:** 4 (caddy, portainer, nextcloud, storage)
- **Empty stacks:** 6 (database, games, jellyfin, media, monitoring, postgres)
- **Backup strategy:** Not implemented (backup directories exist but are empty)
- **Monitoring:** Not implemented

### Known Issues and Inconsistencies

1. **Caddy TLS not configured:** Port 443 is mapped but no TLS configuration exists in the Caddyfile. Caddy only listens on port 80.
2. **Nextcloud dual access:** Nextcloud is accessible both directly (port 8080) and through the Caddy reverse proxy (cloud.home), which may cause configuration issues.
3. **Empty placeholder directories:** Several top-level directories (games, jellyfin, nextcloud, postgres, uptime-kuma) exist but are empty with no compose files.
4. **Empty stack directories:** Seven stack directories exist without compose files.
5. **No backup strategy:** Both `/srv/backups/` and `/srv/docker/backups/` are empty.
6. **Git not initialized properly:** Repository has no commits and no remote configured.
7. **Documentation out of date:** `/srv/docker/docs/README.md` lists Nextcloud as "planned" but it is already deployed.
8. **No Docker volumes used:** All persistent data uses bind mounts rather than Docker volumes.
9. **Portainer port reference:** Caddy references portainer:9000, which is Portainer's internal HTTP port (not explicitly exposed in compose, but accessible via Docker networking).
10. **No monitoring or alerting:** No service health monitoring is configured.

## Planned Future Services

Based on the existing directory structure and documentation:

- PostgreSQL (relational database)
- Jellyfin (media streaming)
- Minecraft (game server)
- Uptime Kuma (uptime monitoring)
- Additional game servers
- Media management tools

## High-Level Deployment Philosophy

- **Docker-first:** All services run in Docker containers managed via Docker Compose.
- **Stack-based organization:** Each service or group of related services has its own stack directory.
- **Network segmentation:** Frontend and backend networks separate public-facing services from internal databases.
- **Bind mounts for data:** Persistent data is stored on the host filesystem via bind mounts rather than Docker volumes.
- **Unified access:** Caddy reverse proxy provides a single entry point for all web services.
- **Local-only:** Services are intended for local network access only (no public domain configured).