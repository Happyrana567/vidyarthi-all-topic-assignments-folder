FROM node:16.20.2-bullseye-slim AS builder
WORKDIR /app
COPY package.json .
RUN npm install --legacy-peer-deps --no-audit --no-fund
COPY . .
ENV NODE_OPTIONS=--max-old-space-size=1024
RUN npm run build
FROM nginx:1.28-alpine
COPY --from=builder /app/build /usr/share/nginx/html
RUN printf 'server { listen 3000; listen [::]:3000; root /usr/share/nginx/html; location / { try_files $uri $uri/ /index.html; } }\n' > /etc/nginx/conf.d/default.conf
EXPOSE 3000
