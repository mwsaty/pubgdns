# Edge proxy starter for Render

This project runs an HTTP reverse proxy on Render, an internal Unbound resolver,
and a separate DuckDNS updater cron job.

## Important platform limits

Render Web Services expose HTTP/HTTPS through Render's edge. This project does
**not** expose public DNS port 53, DNS-over-TLS port 853, arbitrary TCP/UDP game
ports, or raw TLS passthrough. Unbound listens only on `127.0.0.1:5335` inside
the web service. Recursive outbound DNS may be restricted by the hosting
network; verify it after deployment. Do not treat this as a public DNS server.

Render does not give this service a stable inbound IP. The DuckDNS job below
lets DuckDNS detect the updater's outbound address unless `DUCKDNS_IP` is set.
That outbound address is not guaranteed to be a stable address for inbound
traffic to Render. For a stable public A record, use a host with a static
inbound IP or a supported static-egress/networking design.

## Deploy

1. Create a GitHub repository and upload all files in this project.
2. In Render, choose **New > Blueprint**, connect the repository, and apply
   `render.yaml`.
3. Set the secret `DUCKDNS_TOKEN` on the `duckdns-updater` cron job. Set
   `DUCKDNS_DOMAINS` to your DuckDNS subdomain(s), comma-separated, without
   `.duckdns.org` (example: `myhost,api-host`).
4. Set `UPSTREAM_HOST` and `UPSTREAM_PORT` on the web service to the actual
   application you want to proxy to. The defaults are placeholders and will
   not provide a working upstream.
5. Check the web service's `/healthz` endpoint and its logs. Check the cron
   job logs for DuckDNS `OK`.

## Local run

Copy `.env.example` to `.env`, fill in values, then:

```sh
docker compose up --build
```

The HTTP proxy listens on port 10000 locally. Unbound is only reachable from
inside the container at 127.0.0.1:5335.

## Security

- Never commit `.env` or DuckDNS tokens.
- Do not expose Unbound publicly.
- Put authentication/TLS at the application or trusted edge where needed.
- This is a starter template; review routing, access control, and upstream TLS
  requirements before production use.
