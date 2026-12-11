# Third-Party Notices — `VECTURE-NEXTCLOUD`

> **Informational Notice Only (Not Legal Advice):**  
> This repository packages orchestration manifests, scripts, and documentation licensed under **Apache-2.0**. Upstream container images and Nextcloud applications pulled at runtime remain governed by their own respective licenses.

---

## Upstream Software Inventory

| Image / Project | Role | Upstream License | Managed Commercial Deployment Flag |
|---|---|---|---|
| `nextcloud` (`nextcloud:35-apache`) | Core collaboration platform (`ini`, `app`, `wrk`, `push`) | `AGPL-3.0` | `[LEGAL-REVIEW-REQUIRED]` |
| `nextcloud/notify_push` | Real-time WebSocket push server | `AGPL-3.0` | `[LEGAL-REVIEW-REQUIRED]` |
| `nextcloud/previewgenerator` | Pre-generated thumbnail worker | `AGPL-3.0` | `[LEGAL-REVIEW-REQUIRED]` |
| `postgres` (`postgres:16-alpine`) | Relational database (`std` mode) | `PostgreSQL License` | Standard permissive |
| `valkey/valkey` (`valkey/valkey:8-alpine`) | In-memory cache & transactional locks (`std` mode) | `BSD-3-Clause` | Standard permissive |
| `nginx` (`nginx:alpine`) | L7 + L4 Stream Ambassador | `2-Clause BSD` | Standard permissive |

---

## Nominative Trademark Notice

Nextcloud, PostgreSQL, Valkey, Nginx, Docker, and Rclone are trademarks or registered trademarks of their respective owners. Their mention in this repository is strictly nominative to identify compatible upstream software.
