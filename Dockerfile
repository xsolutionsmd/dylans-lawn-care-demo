FROM caddy:2-alpine@sha256:5f5c8640aae01df9654968d946d8f1a56c497f1dd5c5cda4cf95ab7c14d58648 AS caddy
# Strip the upstream low-port capability before copying into the unprivileged runtime.
RUN cp /usr/bin/caddy /tmp/caddy

FROM alpine:3.24@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
COPY --from=caddy /tmp/caddy /usr/bin/caddy
ENV XDG_DATA_HOME=/tmp/data XDG_CONFIG_HOME=/tmp/config HOME=/tmp
COPY Caddyfile /etc/caddy/Caddyfile
COPY dist/ /srv/
COPY start-site.sh /usr/local/bin/start-site.sh
USER 10001:10001
EXPOSE 8080
CMD ["sh", "/usr/local/bin/start-site.sh"]
