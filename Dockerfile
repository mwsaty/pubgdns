FROM alpine:3.21

RUN apk add --no-cache haproxy unbound gettext supervisor curl ca-certificates

COPY haproxy.cfg.template /etc/haproxy/haproxy.cfg.template
COPY unbound.conf /etc/unbound/unbound.conf
COPY supervisord.conf /etc/supervisord.conf
COPY start.sh /usr/local/bin/start.sh

RUN chmod +x /usr/local/bin/start.sh \
    && mkdir -p /var/log/supervisor /run/haproxy

EXPOSE 10000
ENTRYPOINT ["/usr/local/bin/start.sh"]
