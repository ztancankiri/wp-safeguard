#!/bin/sh

export TZ="${TZ:-Etc/UTC}"

DATE=$(date +"%Y-%m-%d_%H-%M")
BACKUP_PREFIX="${BACKUP_PREFIX:-wpbackup}"

TEMP_DIR="/config/tmp/$DATE"
DEST="/backup/${BACKUP_PREFIX}-${DATE}.tar.gz"
RETENTION="${RETENTION_DAYS:-7}"

echo "==> [INFO] Starting backup at $DATE"

mkdir -p "$TEMP_DIR"

echo "==> [INFO] Dumping database..."
mysqldump -h "$DB_HOST" -u"$DB_USER" -p"$DB_PASS" "$DB_NAME" > "$TEMP_DIR/db.sql"

if [ -d /config/wp-content ]; then
    echo "==> [INFO] Copying wp-content..."
    cp -r /config/wp-content "$TEMP_DIR/wp-content"
else
    echo "==> [WARN] /config/wp-content not found!"
fi

echo "==> [INFO] Creating archive: ${BACKUP_PREFIX}-${DATE}.tar.gz ..."
tar -czf "$DEST" -C "$TEMP_DIR" .

rm -rf "$TEMP_DIR"

echo "==> [INFO] Removing backups older than $RETENTION days..."
find /backup -type f -mtime +$RETENTION -name "${BACKUP_PREFIX}-*.tar.gz" -delete

echo "==> [DONE] Backup completed → ${BACKUP_PREFIX}-${DATE}.tar.gz"