#!/usr/bin/env bash
# Back up an Odoo database AND its filestore, then verify the dump.
# Usage: ./odoo_backup.sh <db_name> [data_dir] [backup_dir]
#   data_dir   default: /var/lib/odoo   (the data_dir from odoo.conf)
#   backup_dir default: /opt/odoo-backups
set -euo pipefail

DB="${1:?Usage: $0 <db_name> [data_dir] [backup_dir]}"
DATA_DIR="${2:-/var/lib/odoo}"
BACKUP_DIR="${3:-/opt/odoo-backups}"
STAMP="$(date +%F_%H%M)"
FILESTORE="${DATA_DIR}/filestore/${DB}"

mkdir -p "${BACKUP_DIR}"

if [ ! -d "${FILESTORE}" ]; then
  echo "ERROR: filestore not found at ${FILESTORE}. Check data_dir in odoo.conf." >&2
  exit 1
fi

echo "1/3 Dumping database ${DB} ..."
pg_dump -Fc --no-owner -d "${DB}" -f "${BACKUP_DIR}/${DB}_${STAMP}.dump"

echo "2/3 Archiving filestore ${FILESTORE} ..."
tar czf "${BACKUP_DIR}/${DB}_${STAMP}_filestore.tar.gz" -C "${DATA_DIR}/filestore" "${DB}"

echo "3/3 Verifying ..."
pg_restore -l "${BACKUP_DIR}/${DB}_${STAMP}.dump" > /dev/null
tar tzf "${BACKUP_DIR}/${DB}_${STAMP}_filestore.tar.gz" > /dev/null
( cd "${BACKUP_DIR}" && md5sum "${DB}_${STAMP}.dump" "${DB}_${STAMP}_filestore.tar.gz" > "${DB}_${STAMP}.md5" )

ls -lh "${BACKUP_DIR}/${DB}_${STAMP}"*
echo "Done. Copy all three files to another server or storage."
