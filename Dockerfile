FROM node:22.19-alpine AS base

WORKDIR /app

COPY package.json .

RUN npm install

COPY . .

RUN npm run build

FROM nginx:stable-alpine3.23

# Pull in patched Alpine packages (busybox, curl, openssl, expat, libxml2, ...)
# so Trivy's HIGH/CRITICAL OS findings with an available fix are resolved.
RUN apk upgrade --no-cache

COPY nginx.conf /etc/nginx/
COPY --from=base /app/dist /var/mates/dist

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]