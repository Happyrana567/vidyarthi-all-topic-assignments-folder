FROM alpine:latest
LABEL maintainer="Happy"
RUN apk update && apk add nodejs
COPY . /app
WORKDIR /app
CMD ["node", "index.js"]
