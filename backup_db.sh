#!/bin/sh
# Backup diário automático do PostgreSQL do WMS InvenTree (mantém últimos 7 dias)
set -e

BACKUP_DIR="${BACKUP_DIR:-/backups}"
mkdir -p "$BACKUP_DIR"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
OUT_FILE="${BACKUP_DIR}/inventree_${TIMESTAMP}.sql.gz"

echo "[backup_db] Iniciando backup em ${OUT_FILE}..."
PGPASSWORD="${INVENTREE_DB_PASSWORD}" pg_dump \
  -h "${INVENTREE_DB_HOST:-inventree-db}" \
  -p "${INVENTREE_DB_PORT:-5432}" \
  -U "${INVENTREE_DB_USER:-wms_admin}" \
  -d "${INVENTREE_DB_NAME:-inventree}" \
  --no-owner --no-privileges \
  | gzip -9 > "${OUT_FILE}"

echo "[backup_db] Backup concluído: $(ls -lh "${OUT_FILE}")"

# Remove backups com mais de 7 dias
find "${BACKUP_DIR}" -type f -name "inventree_*.sql.gz" -mtime +7 -delete
echo "[backup_db] Limpeza de retenção (7 dias) finalizada."
