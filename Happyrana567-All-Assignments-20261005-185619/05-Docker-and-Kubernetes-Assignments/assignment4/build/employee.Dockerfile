FROM golang:1.18 AS builder
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 GOMAXPROCS=2 go build -p 2 -o employee .
FROM alpine:3.22
RUN apk add --no-cache ca-certificates wget
WORKDIR /app
COPY --from=builder /src/employee .
COPY config.yaml /app/config.yaml
ENV CONFIG_FILE=/app/config.yaml
EXPOSE 8083
ENTRYPOINT ["./employee"]
