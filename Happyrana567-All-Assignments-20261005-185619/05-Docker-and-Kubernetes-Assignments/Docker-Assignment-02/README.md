# Docker Assignment 2 - Ubuntu Web Server

This assignment uses a Dockerfile to create an Ubuntu image with Node.js, npm, and http-server. A local test webpage is copied into the image and served from a Docker container.

## Assignment Overview

The Dockerfile and container setup cover:
- Using the Ubuntu latest image
- Adding Happy as the maintainer
- Updating package lists with `apt-get update`
- Installing Node.js and npm
- Creating the required Node.js symlink
- Installing http-server globally
- Copying a local index.html file into the image
- Setting the working directory and container startup command
- Building and tagging the image as `happy:docker-web`
- Running the container and checking the webpage
- Deleting the assignment containers and image after verification

## Technologies Used

- Docker
- Ubuntu Linux
- Node.js
- npm
- http-server
- HTML and CSS

## Assignment Structure

```text
assignment2/
├── .dockerignore
├── Dockerfile
├── index.html
├── README.md
└── screenshots/
    ├── 01-dockerfile.png
    ├── 02-index-html.png
    ├── 03-image-build.png
    ├── 04-image-tag.png
    ├── 05-running-container.png
    ├── 06-browser-webpage.png
    └── 07-cleanup-verification.png
```

## Features of the Docker Image

### Base Image and Maintainer

Uses `ubuntu:latest` as the base image and `LABEL maintainer="Happy"` for maintainer information.

### Software Installation

Updates package lists and installs Node.js and npm:

```dockerfile
RUN apt-get update && apt-get install -y nodejs npm
```

Installs the web server globally:

```dockerfile
RUN npm install -g http-server
```

### Node.js Symlink

The Ubuntu package used for this build already provides `/usr/bin/node` as a binary and `/usr/bin/nodejs` as a link to it. The Dockerfile preserves that link as `/usr/bin/nodejs.package-link`, moves the binary to `/usr/bin/nodejs`, and creates the link required by the assignment:

```bash
ln -s /usr/bin/nodejs /usr/bin/node
```

The resulting `/usr/bin/node -> /usr/bin/nodejs` link was verified inside the container. This handling matches the Ubuntu package layout used during execution.

### Webpage Setup

Copies the local test page to `/usr/apps/hello-docker/index.html` and sets `/usr/apps/hello-docker/` as the working directory.

### Container Startup

Starts the web server whenever the container starts:

```dockerfile
CMD ["http-server", "-s"]
```

### Port Mapping

The assignment asks for `8080:8080`. For this local execution, host port **8100** was approved because existing services and assignments already use other ports. The container port remains **8080**, so the actual mapping used is **8100:8080**.

## How to Run

Ensure Docker is installed and running, host port 8100 is available, and the container name is not already in use.

Open the assignment folder:

```bash
cd /home/happy123/devops/Docker_35/assignment2
```

Build the image:

```bash
docker build -t happy:docker-web .
```

Check the image tag:

```bash
docker image ls happy:docker-web
```

Run the container:

```bash
docker run -d --name assignment2-web -p 8100:8080 happy:docker-web
```

Check the running container and port mapping:

```bash
docker ps --filter "name=^/assignment2-web$"
```

Open the webpage using the machine's current IP address:

```text
http://<machine-ip>:8100/index.html
```

The URL used during this execution was `http://192.168.31.3:8100/index.html`.

## Verification and Screenshot Evidence

All seven screenshots were inspected. The links below open the evidence files without embedding images in this README.

| No. | Screenshot | Requirement verified |
|---|---|---|
| 1 | [Dockerfile](screenshots/01-dockerfile.png) | Ubuntu base image, maintainer, package installation, symlink, global http-server installation, COPY, WORKDIR, EXPOSE, and startup command. |
| 2 | [Local HTML file](screenshots/02-index-html.png) | The local test webpage source and its displayed port information. |
| 3 | [Successful image build](screenshots/03-image-build.png) | Build finished successfully and named the image `happy:docker-web`. This capture is a rebuild using cached layers. |
| 4 | [Image and tag](screenshots/04-image-tag.png) | The locally built `happy:docker-web` image is listed. |
| 5 | [Running container](screenshots/05-running-container.png) | `assignment2-web` is running with `http-server -s` and host port 8100 mapped to container port 8080. |
| 6 | [Browser webpage](screenshots/06-browser-webpage.png) | The webpage loaded at `192.168.31.3:8100/index.html`. |
| 7 | [Cleanup verification](screenshots/07-cleanup-verification.png) | Filtered container and image listings are empty after cleanup. |

The image was rebuilt for the build screenshot after the container had been created. As a result, the running-container screenshot shows an earlier image ID. Both builds used the same final Dockerfile and HTML.

Additional command-line checks confirmed Node.js v22.22.1, npm 9.2.0, http-server v14.1.1, the required symlink, and the working directory. The served HTML matched the local file, and the webpage returned HTTP 200 after a container restart.

## Cleanup

After webpage verification, the assignment containers and image were removed with approval:

```bash
docker stop assignment2-web
```

```bash
docker rm assignment2-web assignment2-web-previous
```

```bash
docker image rm happy:docker-web
```

`assignment2-web-previous` was a stopped container retained during implementation. On a fresh run, only remove container names created by that run.

Removal was checked using:

```bash
docker ps -a --filter "name=^/assignment2-web$" --filter "name=^/assignment2-web-previous$"
```

```bash
docker image ls happy:docker-web
```

Both filtered lists were empty. The Dockerfile, HTML file, and screenshots were preserved. The webpage is no longer running after cleanup; rebuild and run the image to access it again.

## Completion Status

Implementation, runtime verification, seven screenshots, cleanup, and documentation are complete for the approved host port 8100 setup. Repository push is pending until the repository path is provided.
