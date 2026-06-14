FROM node:20-alpine AS build

ARG VITE_API_URI
ARG VITE_CLIENT_URI

ENV VITE_API_URI=$VITE_API_URI
ENV VITE_CLIENT_URI=$VITE_CLIENT_URI

WORKDIR /app

COPY . .

RUN npm ci

RUN if [ -f .env ]; then \
      set -a && . ./.env && set +a; \
    fi && \
    npm run build

# ------------------------------
FROM nginx:stable-alpine

RUN apk add --no-cache gettext

COPY --from=build /app/dist/spa /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY docker-entrypoint.sh /docker-entrypoint.sh

RUN chmod +x /docker-entrypoint.sh

EXPOSE 80

ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
