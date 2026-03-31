
# Etap budowania

FROM alpine AS builder


ARG VERSION="Brak wersji"

WORKDIR /app


# Budowa skryptu tworzącego przykładową stronę html i uruchamiający serwer nginx
RUN echo '#!/bin/sh' > run_app.sh && \
    echo 'echo "<html><head><meta charset=\"UTF-8\"></head><body style=\"font-family: Arial;\">" > /usr/share/nginx/html/index.html' >> run_app.sh && \
    echo 'echo "<h2>Informacje o serwerze (Lab 5)</h2>" >> /usr/share/nginx/html/index.html' >> run_app.sh && \
    echo 'echo "<p><strong>Adres IP serwera:</strong> $(hostname -i)</p>" >> /usr/share/nginx/html/index.html' >> run_app.sh && \
    echo 'echo "<p><strong>Nazwa serwera (hostname):</strong> $(hostname)</p>" >> /usr/share/nginx/html/index.html' >> run_app.sh && \
    echo 'echo "<p><strong>Wersja aplikacji:</strong> '${VERSION}'</p>" >> /usr/share/nginx/html/index.html' >> run_app.sh && \
    echo 'echo "</body></html>" >> /usr/share/nginx/html/index.html' >> run_app.sh && \
    echo 'exec nginx -g "daemon off;"' >> run_app.sh && \
    chmod +x run_app.sh


# Etap uruchomienia kontenera

FROM nginx:alpine

# Instalacja curl do obsługi mechanizmu HEALTHCHECK
RUN apk add --update curl && rm -rf /var/cache/apk/*

# Kopiowanie skryptu z pierwszego etapu
COPY --from=builder /app/run_app.sh /run_app.sh

# Definicja sprawdzania zdrowia kontenera
HEALTHCHECK --interval=10s --timeout=3s \
  CMD curl -f http://localhost/ || exit 1

# Ustawienie skryptu jako domyślnej akcji przy starcie
CMD ["/run_app.sh"]