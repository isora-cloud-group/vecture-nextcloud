#!/usr/bin/env bash
# ============================================================================
# VECTURE-NEXTCLOUD — Nextcloud Post-Installation Hook
# Repository: VECTURE-NEXTCLOUD | Author: Sandra Gabriela Puerto Torres (SGPT)
# Umbrella Org: Isora Cloud Group | License: Apache-2.0
# ============================================================================
# Rules applied:
#   - Non-blocking Rclone FUSE compatibility (local SSD temp/logs, Valkey locks)
#   - Strict LF line endings, set -euo pipefail, zero secrets in CLI args
# ============================================================================

set -euo pipefail

OCC="php /var/www/html/occ"
TEMP_DIR="${NC_TEMP_DIR:-/var/www/html/tmp}"
CHECK_PERMS="${NC_CHECK_DATA_PERMISSIONS:-false}"
PREVIEW_MAX_X="${NC_PREVIEW_MAX_X:-2048}"
PREVIEW_MAX_Y="${NC_PREVIEW_MAX_Y:-2048}"

echo "[init] Configuring Nextcloud..."

# Enable system cron (paired with nextcloud-cron container)
$OCC background:cron

# Keep nextcloud.log and chunked upload temp directory on local SSD (never in /data)
mkdir -p "${TEMP_DIR}"
$OCC config:system:set tempdirectory --value="${TEMP_DIR}"
$OCC config:system:set logfile --value='/var/www/html/config/nextcloud.log'
$OCC config:system:set log_rotate_size --value=104857600 --type=integer

# Rclone FUSE compatibility & in-memory Valkey file locking (prevent file locks)
$OCC config:system:set check_data_directory_permissions --value="${CHECK_PERMS}" --type=boolean
$OCC config:system:set filelocking.enabled --value=true --type=boolean
$OCC config:system:set memcache.locking --value='\OC\Memcache\Redis'

# Regional, maintenance window, preview bounds, and web-updater hardening
$OCC config:system:set default_phone_region --value='CO'
$OCC config:system:set maintenance_window_start --value=8 --type=integer
$OCC config:system:set preview_max_x --value="${PREVIEW_MAX_X}" --type=integer
$OCC config:system:set preview_max_y --value="${PREVIEW_MAX_Y}" --type=integer
$OCC config:system:set upgrade.disable-web --value=true --type=boolean

# Database performance indices
$OCC db:add-missing-indices --no-interaction

# Apps: Preview Generator & Notify Push
$OCC app:install previewgenerator || $OCC app:enable previewgenerator
$OCC config:app:set previewgenerator squareSizes --value="32 256"
$OCC config:app:set previewgenerator widthSizes  --value="256 384"
$OCC config:app:set previewgenerator heightSizes --value="256"

$OCC app:install notify_push || $OCC app:enable notify_push
$OCC config:app:set notify_push base_endpoint --value="https://${NC_DOMAIN}/push"

echo "[init] Configuration completed."
