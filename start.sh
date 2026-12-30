#!/bin/sh
set -eu

: "${PORT:=10000}"
: "${UPSTREAM_HOST:=example.invalid}"
: "${UPSTREAM_PORT:=80}"

# Keep substitutions simple and reject newline/control characters in host.
case "$UPSTREAM_HOST" in
  *[!A-Za-z0-9._:-]*|'') echo "Invalid UPSTREAM_HOST" >&2; exit 1 ;;
esac
case "$PORT:$UPSTREAM_PORT" in
  *[!0-9:]* ) echo "Ports must be numeric" >&2; exit 1 ;;
esac

sed \
  -e "s|__PORT__|${PORT}|g" \
  -e "s|__UPSTREAM_HOST__|${UPSTREAM_HOST}|g" \
  -e "s|__UPSTREAM_PORT__|${UPSTREAM_PORT}|g" \
  /etc/haproxy/haproxy.cfg.template > /etc/haproxy/haproxy.cfg

exec supervisord -n -c /etc/supervisord.conf
