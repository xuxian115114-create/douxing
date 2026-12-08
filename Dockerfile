FROM golang:1.23-alpine AS build
WORKDIR /src
COPY go.mod main.go ./
RUN CGO_ENABLED=0 go build -o /front .
RUN apk add --no-cache curl tar && case "$(uname -m)" in x86_64) ARCH=amd64 ;; aarch64) ARCH=arm64 ;; *) echo "unsupported arch" && exit 1 ;; esac && curl -fsSL "https://github.com/SagerNet/sing-box/releases/download/v1.12.7/sing-box-1.12.7-linux-${ARCH}.tar.gz" -o /tmp/sb.tar.gz && tar -xzf /tmp/sb.tar.gz -C /tmp && cp /tmp/sing-box-*/sing-box /sing-box

FROM alpine:3.20
RUN apk add --no-cache ca-certificates
COPY --from=build /front /app/front
COPY --from=build /sing-box /usr/local/bin/sing-box
COPY config.json /app/config.json
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh
EXPOSE 8080
ENTRYPOINT ["/app/entrypoint.sh"]
