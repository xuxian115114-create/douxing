FROM golang:1.23-alpine AS build
WORKDIR /src
COPY go.mod main.go ./
RUN CGO_ENABLED=0 go build -o /front .

FROM ghcr.io/sagernet/sing-box:latest AS sb

FROM alpine:3.20
RUN apk add --no-cache ca-certificates
COPY --from=sb /usr/local/bin/sing-box /usr/local/bin/sing-box
COPY --from=build /front /app/front
COPY config.json /app/config.json
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh
EXPOSE 8080
ENTRYPOINT ["/app/entrypoint.sh"]
