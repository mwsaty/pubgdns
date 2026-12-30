#!/bin/sh
set -eu

: "${DUCKDNS_TOKEN:?Set DUCKDNS_TOKEN in Render}"
: "${DUCKDNS_DOMAINS:?Set DUCKDNS_DOMAINS, e.g. myhost,api-host}"

# DuckDNS accepts comma-separated subdomains. If DUCKDNS_IP is omitted,
# DuckDNS detects the updater's outbound IPv4 address.
url="https://www.duckdns.org/update?domains=${DUCKDNS_DOMAINS}&token=${DUCKDNS_TOKEN}&verbose=true"
if [ -n "${DUCKDNS_IP:-}" ]; then
  url="${url}&ip=${DUCKDNS_IP}"
fi

result="$(curl --fail --silent --show-error --max-time 20 "$url")"
printf '%s\n' "$result"
echo "$result" | grep -q '^OK' || {
  echo "DuckDNS update did not return OK" >&2
  exit 1
}
