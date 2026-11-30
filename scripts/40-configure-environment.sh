#!/bin/sh

set -eu

case "${APP_ENV:-local}" in
    homologacao)
        INSTANCE_LABEL="web-srv-hml"
        ENVIRONMENT_LABEL="ambiente de homologação"
        ;;
    producao)
        INSTANCE_LABEL="web-srv-prd"
        ENVIRONMENT_LABEL="ambiente de produção"
        ;;
    local)
        INSTANCE_LABEL="web-srv-01"
        ENVIRONMENT_LABEL="ambiente de desenvolvimento"
        ;;
    *)D
        echo "Ambiente invalido: $APP_ENV"
        exit 1
        ;;
esac

sed -i \
    -e "s/web-srv-01/$INSTANCE_LABEL/g" \
    -e "s/ambiente de demonstração/$ENVIRONMENT_LABEL/g" \
    /usr/share/nginx/html/index.html

echo "Ambiente configurado: $APP_ENV"
echo "Servidor: $INSTANCE_LABEL"