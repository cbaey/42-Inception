ARG DEBIAN_BASE
FROM ${DEBIAN_BASE}

RUN apt-get update && apt-get install -y --no-install-recommends \
    php-fpm php-mysql php-cli php-curl php-xml php-mbstring php-zip php-gd \
    curl ca-certificates tar unzip \
  && rm -rf /var/lib/apt/lists/*

RUN sed -ri 's|^listen = .*|listen = 0.0.0.0:9000|' /etc/php/*/fpm/pool.d/www.conf \
 && sed -ri 's|^;*cgi\.fix_pathinfo=.*|cgi.fix_pathinfo=0|' /etc/php/*/fpm/php.ini || true

RUN mkdir -p /var/www/html && chown -R www-data:www-data /var/www

WORKDIR /var/www/html

COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

EXPOSE 9000

ENTRYPOINT ["/entrypoint.sh"]

CMD ["php-fpm8.2", "-F"]
