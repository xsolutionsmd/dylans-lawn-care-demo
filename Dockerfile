FROM golang:1.27.1-alpine@sha256:8a5910f31396cd4d89662f56c68b3ae31d374308270a1c3bd96672ee5ed43414 AS build
RUN apk add --no-cache gcc musl-dev
WORKDIR /src
COPY booking/go.mod booking/go.sum ./
RUN go mod download
COPY booking/ ./

FROM build AS test
RUN go test -race -count=1 ./...

FROM build AS compile
RUN CGO_ENABLED=1 go build -trimpath -ldflags="-s -w" -o /booking .

FROM caddy:2-alpine@sha256:5f5c8640aae01df9654968d946d8f1a56c497f1dd5c5cda4cf95ab7c14d58648 AS caddy
# Strip the upstream low-port capability before copying into the unprivileged runtime.
RUN cp /usr/bin/caddy /tmp/caddy

FROM alpine:3.24@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
COPY --from=caddy /tmp/caddy /usr/bin/caddy
ENV XDG_DATA_HOME=/tmp/data XDG_CONFIG_HOME=/tmp/config HOME=/tmp
COPY Caddyfile /etc/caddy/Caddyfile
COPY dist/ /srv/
RUN apk add --no-cache ca-certificates tzdata && mkdir /data && chown 10001:10001 /data
COPY --from=compile /booking /usr/local/bin/booking
USER 10001:10001
EXPOSE 8080
CMD ["caddy", "run", "--config", "/etc/caddy/Caddyfile"]
