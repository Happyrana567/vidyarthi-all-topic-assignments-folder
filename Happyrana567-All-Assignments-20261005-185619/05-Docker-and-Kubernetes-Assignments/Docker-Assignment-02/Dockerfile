FROM ubuntu:latest

LABEL maintainer="Happy"

RUN apt-get update && apt-get install -y nodejs npm

# Preserve Ubuntu's existing link and move the binary before creating our link.
RUN mv /usr/bin/nodejs /usr/bin/nodejs.package-link \
    && mv /usr/bin/node /usr/bin/nodejs \
    && ln -s /usr/bin/nodejs /usr/bin/node

RUN npm install -g http-server

COPY index.html /usr/apps/hello-docker/index.html

WORKDIR /usr/apps/hello-docker/

EXPOSE 8080

CMD ["http-server", "-s"]
