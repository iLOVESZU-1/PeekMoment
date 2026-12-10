FROM node:22-alpine AS build
WORKDIR /source
COPY frontend/admin_web/package.json frontend/admin_web/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY frontend/admin_web/ ./
RUN npm run build

FROM nginx:stable-alpine
COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /source/dist/ /usr/share/nginx/html/
