# PROJECT MEMORY — Arnold Home Server

> Persistent project context for AI-assisted development sessions.
> Last updated: 2026-07-05

---

## Server Specifications

| Attribute          | Value                    |
|--------------------|--------------------------|
| Hostname           | homeserver               |
| Local IP           | 192.168.2.105            |
| OS                 | Ubuntu 26.04 LTS (Resolute Raccoon) |
| Kernel             | 7.0.0-27-generic         |
| Docker Engine      | 29.6.1                   |
| Docker Compose     | v5.3.0                   |
| Docker Root Dir    | /var/lib/docker          |
| Storage Driver     | overlayfs                |
| Cgroup Driver      | systemd                  |
| Cgroup Version     | 2                        |
| User               | arno12 (uid=1000, gid=1000, groups: sudo, docker, lxd) |

---

## Docker Networks

| Network      | Subnet          | Driver | Scope | Purpose                    |
|--------------|-----------------|--------|-------|----------------------------|
| frontend     | 172.19.0.0/16   | bridge | local | Public-facing services     |
| backend      | 172.20.0.0/16   | bridge | local | Internal/database services |
| homeserver   | 172.18.0.0/16   | bridge | local | Reserved (currently empty) |

All custom networks are created with `docker network create` and declared as `external: true` in compose files.

---

## Active Stacks

### 1. core/caddy
- **Compose file:** `/srv/docker/stacks/core/caddy/compose.yaml`
- **Caddyfile:** `/srv/docker/stacks/core/caddy/Caddyfile`
- **Image:** caddy:latest
- **Container name:** caddy
- **Ports:** 80:80, 443:443
- **Network:** frontend
- **Data:** `/srv/docker/data/caddy/`

### 2. portainer
- **Compose file:** `/srv/docker/stacks/portainer/compose.yaml`
- **Image:** portainer/portainer-ce:lts
- **Container name:** portainer
- **Ports:** 8000:8000, 9443:9443
- **Network:** frontend
- **Data:** `/srv/docker/volumes/portainer/`

### 3. storage (Samba)
- **Compose file:** `/srv/docker/stacks/storage/compose.yaml`
- **Env file:** `/srv/docker/stacks/storage/.env`
- **Image:** dperson/samba:latest
- **Container name:** samba
- **Ports:** 139:139, 445:445
- **Network:** frontend
- **Data:** `/srv/docker/data/samba/`
- **SMB config:** `/srv/docker/data/samba/smb.conf` (mounted read-only)
- **Share:** `Storage` → `/srv/storage`
- **Authentication:** User-based (arno12), guest disabled
- **Veto:** `/nextcloud/` directory is hidden from Samba

### 4. nextcloud
- **Compose file:** `/srv/docker/stacks/nextcloud/compose.yaml`
- **Env file:** `/srv/docker/stacks/nextcloud/.env`
- **Services:** nextcloud (nextcloud:latest), nextcloud-db (mariadb:11), nextcloud-redis (redis:7-alpine)
- **Ports:** 8080:80 (nextcloud only)
- **Networks:** frontend + backend
- **Data:** `/srv/docker/data/mariadb/`, `/srv/docker/data/redis/`, `/srv/docker/data/nextcloud/`, `/srv/storage/nextcloud/`
- **External storage mounts:** `/mnt/storage/Photography`, `/mnt/storage/Documents`, `/mnt/storage/Media`, `/mnt/storage/Games`, `/mnt/storage/Backups`, `/mnt/storage/Shared`, `/mnt/storage/Projects`

---

## Active Containers

| Container      | Image                        | Status | Ports (Host)     | Networks          |
|----------------|------------------------------|--------|------------------|-------------------|
| caddy          | caddy:latest                 | Up     | 80, 443          | frontend          |
| portainer      | portainer/portainer-ce:lts   | Up     | 8000, 9443       | frontend          |
| samba          | dperson/samba:latest         | Up     | 139, 445         | frontend          |
| nextcloud      | nextcloud:latest             | Up     | 8080             | frontend, backend |
| nextcloud-db   | mariadb:11                   | Up     | (none)           | backend           |
| nextcloud-redis| redis:7-alpine               | Up     | (none)           | backend           |
| sharp_merkle   | hello-world                  | Exited | (none)           | (default)         |

---

## Persistent Data Locations

| Host Path                          | Used By         | Content                    | Owner        |
|------------------------------------|-----------------|----------------------------|--------------|
| `/srv/docker/data/caddy/data`      | caddy           | TLS certs, ACME data       | arno12       |
| `/srv/docker/data/caddy/config`    | caddy           | Caddy configuration        | arno12       |
| `/srv/docker/data/mariadb`         | nextcloud-db    | MariaDB database files     | uid 999      |
| `/srv/docker/data/redis`           | nextcloud-redis | Redis persistence          | uid 999      |
| `/srv/docker/data/nextcloud/html`  | nextcloud       | Nextcloud app files        | arno12       |
| `/srv/docker/volumes/portainer`    | portainer       | Portainer state            | root         |
| `/srv/docker/data/samba`           | samba           | Samba config (smb.conf)    | root         |
| `/srv/storage/Backups`             | shared          | Backup destination         | arno12       |
| `/srv/storage/Documents`           | shared          | Shared documents           | arno12       |
| `/srv/storage/Games`               | shared          | Game files                 | arno12       |
| `/srv/storage/Media`               | shared          | Media library              | arno12       |
| `/srv/storage/Photography`         | shared          | Photo library              | arno12       |
| `/srv/storage/Projects`            | shared          | Project files              | arno12       |
| `/srv/storage/Shared`              | shared          | General shared files       | arno12       |
| `/srv/storage/nextcloud`           | nextcloud       | Private Nextcloud data     | www-data     |

---

## Storage Layout

```
/srv/
├── backups/          (empty, root owned)
├── docker/           (arno12 owned, Docker project root)
│   ├── .git/
│   ├── backups/      (empty)
│   ├── data/         (application data)
│   │   ├── caddy/
│   │   ├── mariadb/
│   │   ├── nextcloud/
│   │   ├── redis/
│   │   └── samba/
│   │       └── smb.conf
│   ├── docs/         (documentation)
│   ├── games/        (empty placeholder)
│   ├── jellyfin/     (empty placeholder)
│   ├── nextcloud/    (empty placeholder)
│   ├── postgres/     (empty placeholder)
│   ├── scripts/      (utility scripts)
│   ├── stacks/       (Docker Compose stacks)
│   ├── uptime-kuma/  (empty placeholder)
│   └── volumes/      (bind mount volumes)
├── games/            (empty, root owned)
├── media/            (empty, root owned)
└── storage/          (shared user data - NAS-style)
    ├── Backups/      (backup destination)
    ├── Documents/    (shared documents)
    ├── Games/        (game files)
    ├── Media/        (media library)
    ├── Photography/  (photo library)
    ├── Projects/     (project files)
    ├── Shared/       (general shared files)
    └── nextcloud/    (private Nextcloud data - not shared)
```

---

## Ports Currently in Use

| Port  | Service    | Protocol | Purpose                    |
|-------|------------|----------|----------------------------|
| 22    | SSH        | TCP      | Remote administration      |
| 53    | systemd    | TCP/UDP  | DNS resolution (local)     |
| 80    | Caddy      | TCP      | HTTP reverse proxy         |
| 443   | Caddy      | TCP      | HTTPS (mapped but unused)  |
| 139   | Samba      | TCP      | SMB NetBIOS session        |
| 445   | Samba      | TCP      | SMB/CIFS file sharing      |
| 8000  | Portainer  | TCP      | Portainer HTTP endpoint    |
| 8080  | Nextcloud  | TCP      | Nextcloud direct HTTP      |
| 9443  | Portainer  | TCP      | Portainer HTTPS UI         |

---

## Reverse Proxy Strategy

- **Tool:** Caddy (caddy:latest)
- **Single entry point:** Port 80 (HTTP only; TLS not yet configured)
- **Hostname-based routing:** Services are accessed via virtual hostnames (cloud.home, portainer.home)
- **Internal DNS:** Docker container names used for service discovery (e.g., portainer:9000, nextcloud:80)
- **No public domain:** Services are local-network only
- **Client DNS resolution:** Requires hosts file entries on client machines (192.168.2.105 cloud.home, 192.168.2.105 portainer.home)

---

## Current Architecture Decisions

1. **Docker Compose over Docker run:** All services defined in compose files for reproducibility.
2. **Stack-based organization:** Each service group has its own directory under `/srv/docker/stacks/`.
3. **External networks:** `frontend` and `backend` networks created manually, referenced as `external: true` in compose files.
4. **Bind mounts over Docker volumes:** All persistent data uses host bind mounts for easy access and backup.
5. **Hostname-based routing:** Caddy routes by virtual hostname (cloud.home, portainer.home) rather than URL path prefix.
6. **No TLS yet:** Caddy configured for HTTP only; HTTPS port mapped but not configured.
7. **Git without remote:** Repository initialized locally but no remote or commits.
8. **Samba as primary file sharing:** Samba provides the NAS-style file sharing layer; Nextcloud is a client of the shared storage, not the owner.
9. **Single Samba share:** One root-level share `Storage` maps to `/srv/storage`; individual subdirectories are visible but `/srv/storage/nextcloud` is hidden via Samba veto.
10. **Private Nextcloud data:** `/srv/storage/nextcloud` is NOT exposed via Samba. Only the shared directories are accessible.

---

## Naming Conventions

- **Containers:** Descriptive names (e.g., `nextcloud-db`, `nextcloud-redis`, `caddy`, `portainer`, `samba`)
- **Networks:** `frontend` for public-facing, `backend` for internal
- **Stack directories:** Lowercase, single-word names (e.g., `core`, `database`, `games`)
- **Data directories:** Match service name (e.g., `data/mariadb/`, `data/redis/`, `data/samba/`)
- **Storage directories:** Match service name under `/srv/storage/`

---

## Directory Conventions

- `/srv/docker/` — Project root (Git repository)
- `/srv/docker/stacks/<name>/` — Docker Compose stack definitions
- `/srv/docker/data/<service>/` — Application persistent data
- `/srv/docker/volumes/<service>/` — Bind mount volumes
- `/srv/docker/scripts/` — Utility scripts
- `/srv/docker/docs/` — Documentation
- `/srv/docker/backups/` — Backup storage
- `/srv/storage/<service>/` — User-facing data storage
- `/srv/storage/` — NAS-style shared storage root

---

## Services Completed

- [x] Caddy reverse proxy (core/caddy)
- [x] Portainer container management (portainer)
- [x] Nextcloud cloud storage (nextcloud) — includes MariaDB + Redis
- [x] Samba file sharing (storage) — single root share with Nextcloud data hidden

## Services Remaining (Empty Stacks)

- [ ] database — placeholder for future database services
- [ ] games — placeholder for game servers (e.g., Minecraft)
- [ ] jellyfin — placeholder for media streaming
- [ ] media — placeholder for media management
- [ ] monitoring — placeholder for monitoring (e.g., Uptime Kuma)
- [ ] postgres — placeholder for PostgreSQL

---

## Known Issues

1. **Caddy TLS not configured:** Port 443 mapped but no TLS in Caddyfile.
2. **Nextcloud dual access:** Accessible via both direct port 8080 and reverse proxy /cloud.
3. **Empty placeholder directories:** 5 top-level dirs + 7 stack dirs exist but are empty.
4. **No backup strategy:** Both backup directories are empty.
5. **Git not initialized:** No commits, no remote, no .gitignore.
6. **Outdated documentation:** docs/README.md lists Nextcloud as "planned" but it's deployed.
7. **No Docker volumes:** All data uses bind mounts (no named Docker volumes).
8. **No monitoring:** No health checks, alerting, or uptime monitoring.
9. **No .env file for Caddy/Portainer:** Secrets are hardcoded in Nextcloud .env.
10. **Portainer port 9000 not exposed:** Caddy references portainer:9000 but it's only accessible via Docker internal networking.

---

## Future Roadmap

1. Configure Caddy TLS (Let's Encrypt or self-signed)
2. Set up backup strategy (automated backups to /srv/backups/)
3. Initialize Git repository with proper .gitignore
4. Deploy Jellyfin (media streaming)
5. Deploy Minecraft server (games)
6. Deploy PostgreSQL (database)
7. Deploy Uptime Kuma (monitoring)
8. Implement monitoring and alerting
9. Add Docker volumes for persistent data
10. Move secrets to environment files or Docker secrets
11. Set up CI/CD for stack updates

---

## Nextcloud External Storage Configuration

Nextcloud is deployed with bind mounts for the shared directories. The External Storage app (`files_external`) is installed. To configure external storage in Nextcloud:

1. Log in to Nextcloud as admin
2. Go to **Settings** → **External Storage**
3. Add the following mount points:

| Mount name    | Type       | Configuration         | Available for |
|---------------|------------|-----------------------|---------------|
| Photography   | Local      | `/mnt/storage/Photography` | admin, arno12 |
| Documents     | Local      | `/mnt/storage/Documents`   | admin, arno12 |
| Media         | Local      | `/mnt/storage/Media`       | admin, arno12 |
| Games         | Local      | `/mnt/storage/Games`       | admin, arno12 |
| Backups       | Local      | `/mnt/storage/Backups`     | admin, arno12 |
| Shared        | Local      | `/mnt/storage/Shared`      | admin, arno12 |
| Projects      | Local      | `/mnt/storage/Projects`    | admin, arno12 |

4. Set authentication to **None** (since the directories are mounted directly into the container with host permissions)
5. Save each mount

This allows Nextcloud to access the same shared files that Windows PCs access via Samba.

---

## Samba Share Summary

| Share name | Windows path | Linux path |
|------------|--------------|------------|
| Storage | `\\192.168.2.105\Storage` | `/srv/storage` |

**Structure under the Storage share:**
- `\Photography` → `/srv/storage/Photography`
- `\Documents` → `/srv/storage/Documents`
- `\Media` → `/srv/storage/Media`
- `\Games` → `/srv/storage/Games`
- `\Backups` → `/srv/storage/Backups`
- `\Shared` → `/srv/storage/Shared`
- `\Projects` → `/srv/storage/Projects`
- `\nextcloud` → **HIDDEN** (private Nextcloud data, not accessible)

**Credentials:** Username `arno12`, password stored in `/srv/docker/stacks/storage/.env`