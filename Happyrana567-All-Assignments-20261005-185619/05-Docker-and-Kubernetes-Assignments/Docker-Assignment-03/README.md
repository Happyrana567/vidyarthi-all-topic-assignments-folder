# Docker Assignment 3 - Hello from Container

This assignment builds an Alpine-based Docker image that runs a Node.js script and prints a greeting with the container hostname.

## Assignment Overview

The Docker image is configured to ensure:
- Alpine Linux is used as the base image
- Author/Maintainer information is included
- Node.js is installed using Alpine package commands
- The current directory is copied to `/app`
- `/app` is set as the working directory
- `node index.js` runs by default when a container starts
- The built image is tagged as `hello:v0.1`

## Technologies Used

- Docker
- Alpine Linux
- Node.js
- JavaScript (`os` module)

## Assignment Structure

```text
assignment3/
├── Dockerfile
├── index.js
├── README.md
└── screenshots/
    ├── 01-index-js-content.png
    ├── 02-dockerfile-content.png
    ├── 03-image-build-success.png
    ├── 04-image-tag-verification.png
    ├── 05-image-configuration.png
    └── 06-container-execution.png
```

## Features Implemented

### Hostname Greeting

The `index.js` file uses the Node.js `os` module to read the container hostname and print a greeting:

```js
var os = require("os"); var hostname = os.hostname(); console.log("hello from " + hostname);
```

### Base Image and Maintainer

Uses `alpine:latest` as the base image and records `Happy` as the maintainer:

```dockerfile
FROM alpine:latest
LABEL maintainer="Happy"
```

### Node.js Installation

Updates the package index and installs Node.js:

```dockerfile
RUN apk update && apk add nodejs
```

### Application Directory Setup

Copies the current directory to `/app` and sets it as the working directory:

```dockerfile
COPY . /app
WORKDIR /app
```

### Default Command

Runs `node index.js` when a container starts:

```dockerfile
CMD ["node", "index.js"]
```

### Image Build and Tag

Builds the Dockerfile and assigns the required image name and tag, `hello:v0.1`.

## Verification Results

Verified locally on 9 October 2026:

- Image build completed with exit code `0`.
- Image tag: `hello:v0.1`.
- Image ID: `03c54fa43f7b`.
- Maintainer: `Happy`.
- Working directory: `/app`.
- Default command: `["node", "index.js"]`.
- Verification container: `assignment3-hello`.
- Actual output: `hello from 86d5972b30d9`.
- Output hostname matched the inspected container hostname.
- Container exited with code `0`, as expected for this one-time script.

The image and exited verification container have been retained. A new container may have a different hostname.

## Screenshots and Requirement Evidence

All six screenshots were captured during implementation and visually inspected before this README was finalised.

| Screenshot | Requirement evidenced |
| --- | --- |
| [01 - index.js content](screenshots/01-index-js-content.png) | Exact JavaScript code using `os.hostname()` and `console.log()`. |
| [02 - Dockerfile content](screenshots/02-dockerfile-content.png) | Alpine base, maintainer, package commands, copy destination, working directory, and default command. |
| [03 - Successful image build](screenshots/03-image-build-success.png) | Successful build completion, image export/tag, and build exit code `0`. |
| [04 - Image tag verification](screenshots/04-image-tag-verification.png) | Local `hello:v0.1` image and its image ID. |
| [05 - Image configuration](screenshots/05-image-configuration.png) | Built image retains maintainer `Happy`, working directory `/app`, and default command `node index.js`. |
| [06 - Container execution](screenshots/06-container-execution.png) | Greeting matches the actual container hostname and the container exits with code `0`. |

## How to Run

Ensure Docker is installed and running. Open a terminal in the `assignment3` directory.

Build and tag the image:

```bash
docker build -t hello:v0.1 .
```

Verify the tag:

```bash
docker image ls hello:v0.1
```

Run the application:

```bash
docker run hello:v0.1
```

Expected output:

```text
hello from <container-hostname>
```

The script prints once and exits successfully. No port mapping is required.
