FROM golang:1.23-alpine AS build
RUN apk add --no-cache git python3 curl gzip
WORKDIR /src
RUN git clone --depth 1 https://github.com/free-dam-man/cf-sstp-home-broadband-skill.git repo
WORKDIR /src/repo/paas-persistent
RUN cd refresh && CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o ../rootfs/usr/local/bin/refresh .
RUN curl -L -o /tmp/m.gz https://github.com/MetaCubeX/mihomo/releases/download/v1.19.33/mihomo-linux-amd64-v1.19.33.gz && gzip -d /tmp/m.gz && mv /tmp/m rootfs/usr/local/bin/core
RUN curl -L -o /tmp/c.tar.gz https://github.com/caddyserver/caddy/releases/download/v2.10.2/caddy_2.10.2_linux_amd64.tar.gz && tar xzf /tmp/c.tar.gz -C /tmp caddy && mv /tmp/caddy rootfs/usr/local/bin/edge
RUN sed -i "s/<YOUR_UUID>/b873e626-fde1-4407-ac92-0585fcd244bc/g" rootfs/etc/app/core.yaml && sed -i "s/<YOUR_FEED_TOKEN>/ae04c8559c0a8175/g" rootfs/etc/app/edge.conf
RUN python3 scripts/build_seeds.py --countries JP,KR,US,CA,VN,TH --out rootfs/etc/app/seeds || true
RUN mkdir -p rootfs/etc/app/feed && python3 scripts/make_feed.py --domain douxing.fly.dev --uuid b873e626-fde1-4407-ac92-0585fcd244bc --countries JP,KR,US,CA,VN,TH --out rootfs/etc/app/feed/list.txt || true
RUN chmod +x rootfs/usr/local/bin/*
FROM alpine:3.20
RUN apk add --no-cache ca-certificates
COPY --from=build /src/repo/paas-persistent/rootfs/ /
EXPOSE 8080
CMD ["/bin/sh","/usr/local/bin/start.sh"]
