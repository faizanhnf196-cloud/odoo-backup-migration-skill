#!/usr/bin/env bash
# Restore an Odoo database dump and filestore into a NEW database.
# It refuses to overwrite an existing database.
# Usage: ./odoo_restore.sh <new_db_name> <dump_file> <filestore.tar.gz | filestore_dir> [data_dir]
set -euo pipefail

DB="${1:?Usage: $0 <new_db_name> <dump_file> <filestore> [data_dir]}"
DUMP="${2:?dump file required}"
FS="${3:?filestore archive or folder required}"
DATA_DIR="${4:-/var/lib/odoo}"
TARGET="${DATA_DIR}/filestore/${DB}"

if psql -lqt | cut -d'|' -f1 | grep -qw "${DB}"; then
  echo "ERROR: database ${DB} already exists. Choose a new name or drop it yourself first." >&2
  exit 1
fi
if [ -e "${TARGET}" ]; then
  echo "ERROR: ${TARGET} already exists. Move it away first." >&2
  exit 1
fi

echo "1/4 Creating database ${DB} ..."
createdb -O odoo "${DB}"

echo "2/4 Restoring dump (this can take a long time; run inside tmux or screen) ..."
case "${DUMP}" in
  *.sql.gz) gunzip -t "${DUMP}" && gunzip -c "${DUMP}" | psql -q -d "${DB}" ;;
  *.sql)    psql -q -d "${DB}" -f "${DUMP}" ;;
  *)        pg_restore -j 4 --no-owner --role=odoo -d "${DB}" "${DUMP}" ;;
esac

echo "3/4 Restoring filestore to ${TARGET} ..."
mkdir -p "${TARGET}"
if [ -d "${FS}" ]; then
  rsync -a "${FS%/}/" "${TARGET}/"
else
  tmp="$(mktemp -d)"; tar xzf "${FS}" -C "${tmp}"
  src="$(find "${tmp}" -mindepth 1 -maxdepth 1 -type d | head -1)"
  rsync -a "${src}/" "${TARGET}/"; rm -rf "${tmp}"
fi
chown -R odoo:odoo "${TARGET}"

echo "4/4 Done."
echo "Next: if this is a TEST copy, run neutralize.sql on it before starting Odoo:"
echo "      psql -d ${DB} -f neutralize.sql"
echo "Then start Odoo and check the log, an attachment, a PDF and an email."
