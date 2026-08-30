#!/bin/sh
# Railway entrypoint for Keycloak.
#
# Three things the stock image cannot do on Railway:
#   1. Refuse to boot without an administrator. Keycloak has no HTTP setup
#      route, so a deploy that starts with no admin credentials serves a
#      healthy, fully working OIDC endpoint that nobody can administer.
#   2. Derive the public hostname and proxy settings from Railway's own
#      environment instead of asking the deployer for them.
#   3. Bind the injected $PORT, which Railway's HTTP healthcheck dials.
set -eu

fail() {
    echo "railway-entrypoint: $1" >&2
    exit 1
}

: "${KEYCLOAK_ADMIN_USER:=admin}"
[ -n "${KEYCLOAK_ADMIN_PASSWORD:-}" ] || fail "KEYCLOAK_ADMIN_PASSWORD is empty. Keycloak has no way to create an administrator over HTTP, so a deploy without one cannot be administered. Set it and redeploy."

export KC_BOOTSTRAP_ADMIN_USERNAME="$KEYCLOAK_ADMIN_USER"
export KC_BOOTSTRAP_ADMIN_PASSWORD="$KEYCLOAK_ADMIN_PASSWORD"

# Railway terminates TLS at the edge and forwards X-Forwarded-*.
export KC_PROXY_HEADERS="${KC_PROXY_HEADERS:-xforwarded}"
export KC_HTTP_ENABLED=true

# The healthcheck dials the injected port, so the app has to honour it.
if [ -n "${PORT:-}" ]; then
    export KC_HTTP_PORT="$PORT"
fi

# Keycloak builds every issuer, redirect and backchannel URL from this. Without
# a scheme it emits http:// links behind Railway's HTTPS edge.
if [ -z "${KC_HOSTNAME:-}" ] && [ -n "${RAILWAY_PUBLIC_DOMAIN:-}" ]; then
    export KC_HOSTNAME="https://${RAILWAY_PUBLIC_DOMAIN}"
fi

echo "railway-entrypoint: hostname=${KC_HOSTNAME:-<unset>} http_port=${KC_HTTP_PORT:-8080} admin=${KEYCLOAK_ADMIN_USER}"

exec /opt/keycloak/bin/kc.sh start --optimized "$@"
