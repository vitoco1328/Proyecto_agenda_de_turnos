# Imagen oficial de Nginx sobre Alpine para servir recursos estáticos.
FROM nginx:stable-alpine

LABEL org.opencontainers.image.title="AgendaTurnos" \
      org.opencontainers.image.description="Portal estático demostrativo de horas médicas"

# Copia la interfaz estática y la configuración específica del servidor.
COPY src/ /usr/share/nginx/html/
COPY nginx/default.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

# Healthcheck interno: confirma que la ruta técnica puede ser servida.
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/verificacion.html || exit 1
