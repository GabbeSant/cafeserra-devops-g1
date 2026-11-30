FROM nginx:alpine

LABEL description="Cooperativa CafeSerra - DevOps G1"

ENV APP_ENV=local

COPY index.html /usr/share/nginx/html/index.html

COPY scripts/40-configure-environment.sh /docker-entrypoint.d/40-configure-environment.sh

RUN chmod +x /docker-entrypoint.d/40-configure-environment.sh

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s \
    CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1

CMD ["nginx", "-g", "daemon off;"]