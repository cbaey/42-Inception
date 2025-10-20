#!/bin/sh

set -e

DB_DATA_DIR="/var/lib/mysql"
DB_ROOT_PWD_FILE="/run/secrets/db_root_password"
DB_USER_PWD_FILE="/run/secrets/db_user_password"

DB_NAME=${MYSQL_DATABASE:-wordpress}
DB_USER=${MYSQL_USER:-wp_user}

mkdir -p "$DB_DATA_DIR" /run/mysqld
chown -R mysql:mysql "$DB_DATA_DIR" /run/mysqld

if [ ! -d "$DB_DATA_DIR/mysql" ]; then
  echo "[INFO] No existing database found — initializing..."
  mysql_install_db --user=mysql --datadir="$DB_DATA_DIR" > /dev/null

  gosu mysql mysqld_safe --datadir="$DB_DATA_DIR" &
  pid=$!

  echo "[INFO] Waiting for MariaDB to start..."
  for i in $(seq 1 30); do
    if mysqladmin ping --silent >/dev/null 2>&1; then
    break
    fi
    sleep 1
  done

  ROOT_PWD=$(cat "$DB_ROOT_PWD_FILE")
  USER_PWD=$(cat "$DB_USER_PWD_FILE")

  mysql -uroot <<SQL
CREATE DATABASE IF NOT EXISTS \`$DB_NAME\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '$DB_USER'@'%' IDENTIFIED BY '$USER_PWD';
GRANT ALL PRIVILEGES ON \`$DB_NAME\`.* TO '$DB_USER'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '$ROOT_PWD';
FLUSH PRIVILEGES;
SQL

  mysqladmin shutdown
  wait "$pid"
else
  echo "[INFO] Existing database found — skipping initialization."
fi

exec gosu mysql mysqld --user=mysql --datadir="$DB_DATA_DIR" --bind-address=0.0.0.0
