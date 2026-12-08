FROM golang:1.23-alpine AS build
WORKDIR /src
COPY go.mod main.go ./
RUN CGO_ENABLED=0 go build -o /front .
RUN apk add --no-cache curl unzip && case "$(uname -m)" in x86_64) ARCH=64 ;; aarch64) ARCH=arm64-v8a ;; *) echo "unsupported arch" && exit 1 ;; esac && curl -fsSL "https://github.com/XTLS/Xray-core/releases/download/v26.11.9/Xray-linux-${ARCH}.zip" -o /tmp/xray.zip && unzip -o /tmp/xray.zip -d /tmp/xray && cp /tmp/xray/xray /xray && cp /tmp/xray/geoip.dat /geoip.dat && cp /tmp/xray/geosite.dat /geosite.dat

FROM alpine:3.20
RUN apk add --no-cache ca-certificates
COPY --from=build /front /app/front
COPY --from=build /xray /usr/local/bin/xray
COPY --from=build /geoip.dat /usr/local/bin/geoip.dat
COPY --from=build /geosite.dat /usr/local/bin/geosite.dat
COPY config.json /app/config.json
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh
EXPOSE 8080
ENTRYPOINT ["/app/entrypoint.sh"]
