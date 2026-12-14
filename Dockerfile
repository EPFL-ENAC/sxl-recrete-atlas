# ==============================================================================
# Build stage
# ==============================================================================
# Images are pinned by digest: a tag can move to other content. Dependabot
# (docker) updates tag and digest together.
# Node stays on 22: package.json engines is ">=22 <23" and .npmrc is engine-strict.
FROM node:22.24.0-alpine@sha256:2dcba0c1231f6aeb65339ab6c76a46f4c1e5f697de5a48243abdcbf50edbc498 AS build

WORKDIR /app

COPY package.json npm-shrinkwrap.json .npmrc ./
RUN npm ci --ignore-scripts

COPY . .
RUN npm run build

# ==============================================================================
# Production stage: unprivileged nginx on 8080
# ==============================================================================
FROM nginx/nginx-unprivileged:stable-alpine-slim@sha256:2f4941bde3c236817a85477f838e0a327cca4f221a20d01bcd49d5b34153636f

# The alpine base lags Alpine's package repo: take every fixed package.
USER root
RUN apk upgrade --no-cache
USER 101

RUN rm /etc/nginx/conf.d/default.conf
COPY nginx.conf /etc/nginx/nginx.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]

HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://127.0.0.1:8080/ready || exit 1
