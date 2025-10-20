#!/bin/bash
set -e

echo "[INFO] Starting WordPress entrypoint..."

# Map expected vars (support either WP_DB_* or WORDPRESS_DB_* for flexibility)
DB_NAME="${WP_DB_NAME:-${WORDPRESS_DB_NAME:-wordpress}}"
DB_USER="${WP_DB_USER:-${WORDPRESS_DB_USER:-wp_user}}"
DB_PASS="${WP_DB_PASSWORD:-${WORDPRESS_DB_PASSWORD:-wp_pass}}"
DB_HOST="${WP_DB_HOST:-${WORDPRESS_DB_HOST:-mariadb}}"

# Ensure FPM runtime dir exists
mkdir -p /run/php
chown -R www-data:www-data /run/php

# Download WordPress if missing
if [ ! -f /var/www/html/wp-config.php ]; then
  echo "[INFO] WordPress not found, downloading..."
  curl -fsSL https://wordpress.org/latest.tar.gz -o /tmp/wp.tgz
  tar -xzf /tmp/wp.tgz --strip-components=1 -C /var/www/html
  rm -f /tmp/wp.tgz
  chown -R www-data:www-data /var/www/html

  echo "[INFO] Creating wp-config.php..."
  cp /var/www/html/wp-config-sample.php /var/www/html/wp-config.php

  sed -i "s/database_name_here/${DB_NAME}/" /var/www/html/wp-config.php
  sed -i "s/username_here/${DB_USER}/" /var/www/html/wp-config.php
  sed -i "s/password_here/${DB_PASS}/" /var/www/html/wp-config.php
  sed -i "s/localhost/${DB_HOST}/" /var/www/html/wp-config.php

  # Allow plugin/theme installs without FTP
  echo "define('FS_METHOD', 'direct');" >> /var/www/html/wp-config.php
fi

echo "[INFO] WordPress setup complete. Launching php-fpm..."
exec "$@"

