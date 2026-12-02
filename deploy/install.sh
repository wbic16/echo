#!/bin/bash
# echo.phext.io — go-live install for the Echolocation front door.
#
# Run on awsbox, with sudo:
#     sudo ~/echo-deploy/install.sh
#
# Idempotent and phased; safe to re-run. What it does:
#   1. Copies the staged site (/source/echo-phext-io) into the web root
#      /sites/web/echo.phext.io.
#   2. If no cert exists yet: installs the HTTP bootstrap vhost, tests,
#      reloads — then asks certbot (webroot, the sibling-site pattern)
#      for the first cert. This needs echo.phext.io DNS pointing at
#      this box; if certbot fails, the page stays live over HTTP and
#      re-running this script after DNS lands finishes the job.
#   3. Installs the full HTTPS vhost, tests, reloads, and verifies the
#      page answers over HTTPS locally.
#
# Copyright: Phext, Inc.
set -eu

DOMAIN=echo.phext.io
STAGE=/source/echo-phext-io
WEBROOT=/sites/web/$DOMAIN
AVAIL=/etc/nginx/sites-available
ENABLED=/etc/nginx/sites-enabled
CERT=/etc/letsencrypt/live/$DOMAIN/fullchain.pem

if [ "$(id -u)" != "0" ]; then
    echo "run with sudo: sudo ~/echo-deploy/install.sh" >&2
    exit 1
fi

echo "== phase 1: web root =="
mkdir -p "$WEBROOT/.well-known/acme-challenge"
cp "$STAGE/index.html" "$WEBROOT/index.html"
chmod 644 "$WEBROOT/index.html"
chown -R wbic16:wbic16 "$WEBROOT"
echo "   $WEBROOT/index.html installed"

install_vhost() {
    cp "$1" "$AVAIL/$DOMAIN"
    ln -sf "$AVAIL/$DOMAIN" "$ENABLED/$DOMAIN"
    nginx -t
    systemctl reload nginx
    echo "   vhost installed: $1"
}

if [ ! -f "$CERT" ]; then
    echo "== phase 2: bootstrap vhost + first cert =="
    install_vhost "$STAGE/nginx/echo.phext.io.bootstrap.conf"
    if certbot certonly --webroot -w "$WEBROOT" -d "$DOMAIN" \
            --non-interactive --agree-tos; then
        echo "   cert issued"
    else
        echo "!! certbot failed — most likely DNS for $DOMAIN does not" >&2
        echo "!! point at this box yet. The page is live over HTTP." >&2
        echo "!! Re-run this script once DNS lands; it will finish." >&2
        exit 1
    fi
fi

echo "== phase 3: full HTTPS vhost =="
install_vhost "$STAGE/nginx/echo.phext.io.conf"

echo "== verify =="
curl -s -o /dev/null -w "https://$DOMAIN/ -> HTTP %{http_code}\n" \
    --resolve "$DOMAIN:443:127.0.0.1" "https://$DOMAIN/"
echo "done. echo.phext.io is live."
