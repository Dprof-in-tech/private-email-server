#!/bin/bash
set -e

# verify certs exist
if [ -d "docker-data/dms/config/ssl/letsencrypt/mail.dewdroplabs.com" ]; then
    echo "Certificates found."
    ls -l "docker-data/dms/config/ssl/letsencrypt/mail.dewdroplabs.com"
else
    echo "Certificates NOT found. Directory missing."
    exit 1
fi

# Update mailserver.env
sed -i 's/SSL_TYPE=letsencrypt/SSL_TYPE=manual/g' mailserver.env
sed -i 's/SSL_TYPE=self-signed/SSL_TYPE=manual/g' mailserver.env

# Ensure paths are set
if ! grep -q "SSL_CERT_PATH" mailserver.env; then
    echo "SSL_CERT_PATH=/tmp/docker-mailserver/ssl/letsencrypt/mail.dewdroplabs.com/fullchain.pem" >> mailserver.env
fi
if ! grep -q "SSL_KEY_PATH" mailserver.env; then
    echo "SSL_KEY_PATH=/tmp/docker-mailserver/ssl/letsencrypt/mail.dewdroplabs.com/privkey.pem" >> mailserver.env
fi

# Update .env
sed -i 's/SSL_TYPE=letsencrypt/SSL_TYPE=manual/g' .env
sed -i 's/SSL_TYPE=self-signed/SSL_TYPE=manual/g' .env

echo "Configuration updated. Restarting containers..."
docker-compose down
docker-compose up -d
docker-compose logs -f mailserver
