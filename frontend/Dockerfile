FROM node:24-alpine AS build
WORKDIR /app

ENV COREPACK_ENABLE_STRICT=0
RUN corepack enable && corepack prepare pnpm@8.7.6 --activate

COPY package.json pnpm-lock.yaml ./
RUN pnpm install --no-frozen-lockfile

COPY . .
RUN pnpm build

FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
