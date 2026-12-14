#!/bin/sh
set -e

: "${DB_HOST:=db}"
: "${DB_PORT:=3306}"
: "${DB_USER:=root}"
: "${DB_NAME:=loadtest}"

export MYSQL_PWD="${DB_PASSWORD:-}"

echo "Waiting for MySQL at ${DB_HOST}:${DB_PORT}..."
until mysqladmin ping -h "$DB_HOST" -P "$DB_PORT" -u"$DB_USER" --silent >/dev/null 2>&1; do
  sleep 2
done
echo "MySQL is up."

TABLE_EXISTS=$(mysql -h "$DB_HOST" -P "$DB_PORT" -u"$DB_USER" -N -s -e \
  "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='${DB_NAME}' AND table_name='Users';" 2>/dev/null || echo 0)

if [ "$TABLE_EXISTS" = "0" ]; then
  echo "Running database migration..."
  node database/migrate.js
else
  echo "Database already migrated, skipping."
fi

exec "$@"
