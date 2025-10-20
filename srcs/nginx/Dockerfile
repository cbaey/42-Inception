ARG DEBIAN_BASE
FROM ${DEBIAN_BASE}

RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx openssl ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Create TLS self-signed certs (42 Inception requirement)
RUN mkdir -p /etc/nginx/ssl && \
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/inception.key \
    -out /etc/nginx/ssl/inception.crt \
    -subj "/C=SG/ST=Singapore/L=Singapore/O=42/OU=Inception/CN=localhost"

# Copy your custom nginx config
COPY conf/nginx.conf /etc/nginx/nginx.conf

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]
