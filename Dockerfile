FROM node:24.18.0-bookworm-slim AS build

WORKDIR /app
ENV CI=true
RUN npm install --global pnpm@12.8.1

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY services/front/package.json services/front/package.json
RUN pnpm install --frozen-lockfile

COPY services/front/ services/front/
RUN pnpm --filter front build

FROM nginx:alpine

COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/services/front/dist/ /usr/share/nginx/html/

EXPOSE 80
