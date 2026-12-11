# User Manual & Step-by-Step Deployment — `apm-nextcloud`
### Standalone (`APM-S`) & Core-Linked Isolated (`APM-C`) Editions (`v1.0.0`)

- **Component:** `apm-nextcloud` (`nxc`)
- **Version:** `1.0.0`
- **License:** `Apache-2.0`
- **Author & Architect:** Sandra Gabriela Puerto Torres (SGPT) / Isora Cloud Group
- **AI Engineering:** Google Antigravity AI
- **Contact & Support:** `contact@isora.com.co` | `security@isora.com.co`

---

## Table of Contents
1. [Prerequisites](#1-prerequisites)
2. [Step 1: Pre-Create External & Internal Networks](#2-step-1-pre-create-external--internal-networks)
3. [Step 2: Configure Environment Variables (`.env`)](#3-step-2-configure-environment-variables-env)
4. [Step 3: Rclone VFS Storage Tiering (Optional)](#4-step-3-rclone-vfs-storage-tiering-optional)
5. [Step 4: Deploy & Verify](#5-step-4-deploy--verify)
6. [Step 5: Upstream Proxy Integration (`DTZ_NETWORK`)](#6-step-5-upstream-proxy-integration-dtz_network)
7. [Troubleshooting](#7-troubleshooting)

---

## 1. Prerequisites

- Linux host with Docker Engine and Docker Compose v2.20+ (required for `depends_on.<service>.required: false` and `service_completed_successfully`).
- Pre-staged `previewgenerator` and `notify_push` apps in `./volumes/<org>-nxc-<mode>-app/custom_apps` when deploying `nextcloud-init` on a strictly `--internal` network with no outbound internet access (or temporary attachment to your Unified Outbound Bus during first boot).
- If using Rclone VFS: `/dev/fuse` available and parent mount directory (e.g., `/mnt/rclone` containing the `data` FUSE mountpoint).

---

## 2. Step 1: Pre-Create External & Internal Networks

Both `NC_INTERNAL_NETWORK` and `DTZ_NETWORK` are declared `external: true`. Create them manually with your IPAM and ICC policies before deploying:

```bash
# Strictly internal APM network (no internet egress, lateral comms only)
docker network create --internal --subnet 10.20.1.0/24 acme-nxc-std-int

# Domain Trust Zone network (shared with edge proxy / CDV)
docker network create --subnet 10.10.0.0/24 acme-dtz

# Unified Outbound Bus (outbound WAN for ini & app only, zero lateral ICC)
docker network create --opt com.docker.network.bridge.enable_icc=false icg-uob
```

---

## 3. Step 2: Configure Environment Variables (`.env`)

```bash
cp .env.example .env && chmod 600 .env
```

Generate safe credentials (avoiding `+`, `/`, `=` characters):

```bash
openssl rand -base64 48 | tr -d '+/=\n' | cut -c1-48
```

### Mode Selection
- **Standalone (`APM-S`):**
  ```env
  ORG_NAME=acme
  NC_MODE=std
  COMPOSE_PROFILES=std
  NC_DB_HOST=nextcloud-db
  NC_VALKEY_HOST=nextcloud-valkey
  ```
- **Isolated / Core-Linked (`APM-C`):**
  ```env
  ORG_NAME=acme
  NC_MODE=iso
  COMPOSE_PROFILES=iso
  NC_DB_HOST=nextcloud-nginx
  NC_VALKEY_HOST=nextcloud-nginx
  NC_EXT_DB_HOST=acme-cdv-pgs
  NC_EXT_VALKEY_HOST=acme-cdv-vlk
  ```

---

## 4. Step 3: Rclone VFS Storage Tiering (Optional)

The default `.env.example` targets a **20 GB Rclone VFS full cache** and **10 GB max file size**:

- **Recommended Rclone flags:**
  `--vfs-cache-mode full --vfs-cache-max-size 20G --vfs-cache-poll-interval 15s --vfs-write-back 5s --allow-other --uid 33 --gid 33 --umask 007`
- **Disk headroom:** Reserve at least **30 GB** free on the Rclone cache disk because `--vfs-cache-max-size` is a soft limit during parallel bursts.
- **Parent mountpoint:** Set `NC_DATA_PATH=/mnt/rclone` (parent folder of `data`) and `NC_DATA_PROPAGATION=rslave` so Docker never hits `ENOTCONN` if FUSE restarts.
- **Local disk fallback (without Rclone):**
  ```env
  NC_DATA_PATH=./volumes/data
  NC_DATA_PROPAGATION=rprivate
  NC_REQUIRE_RCLONE_MOUNT=false
  ```

---

## 5. Step 4: Deploy & Verify

```bash
chmod +x scripts/init-nextcloud.sh
docker compose up -d
docker compose ps
```

Expected states after initialization completes:
- `<org>-nxc-<mode>-ini`: `Exited (0)`
- `<org>-nxc-<mode>-amb`, `...-app`, `...-push` (and `...-dbs-pgs`, `...-vlk` in `std`): `healthy`
- `<org>-nxc-<mode>-wrk`: `Up`

---

## 6. Step 5: Upstream Proxy Integration (`DTZ_NETWORK`)

Configure your edge proxy (e.g., Nginx Proxy Manager) on `DTZ_NETWORK` to forward all traffic to a single upstream:

```text
http://<ORG_NAME>-nxc-<NC_MODE>-amb:80
```

All Nextcloud-specific WebDAV headers, timeouts, `/.well-known/*` redirects, `NC_MAX_BODY_SIZE`, and `/push/` WebSocket upgrades are handled internally by the Nginx Ambassador.

---

## 7. Troubleshooting

| Symptom | Probable Cause | Solution |
|---|---|---|
| `ERROR: /mnt/rclone/data is not an active mountpoint` | `NC_REQUIRE_RCLONE_MOUNT=true` but Rclone FUSE is not mounted on `/mnt/rclone/data` | Start your Rclone mount service first, or set `NC_REQUIRE_RCLONE_MOUNT=false` for local disk |
| `ERROR: Nextcloud data sentinel (.ncdata/.ocdata) not found` | Storage directory is unmounted or empty | Verify Rclone FUSE mount and `.ncdata` (Nextcloud 35+) / `.ocdata` presence |
| `Permission denied` on `occ` during first install | Rclone mounted with `--umask 002` (`0775`) instead of `--umask 007` (`0770`) | Mount Rclone with `--uid 33 --gid 33 --umask 007` |
| `app:install` fails in `init-nextcloud.sh` | `NC_INTERNAL_NETWORK` has `--internal` (no internet egress) | Pre-stage `previewgenerator` and `notify_push` in `custom_apps/` or temporarily attach UOB |
| WebDAV `PUT` exceeds `PHP_UPLOAD_LIMIT` | `PUT` streams `php://input` and bypasses PHP `POST` limits | Set `NC_MAX_BODY_SIZE` in `.env` to enforce a hard cap in the Nginx Ambassador |
