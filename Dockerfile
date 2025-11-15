FROM alpine:3.19

# Install only the essentials
RUN apk add --no-cache mariadb-client tzdata

# Create dirs
RUN mkdir -p /config /backup /app

# Default timezone ENV
ENV TZ="Etc/UTC"

# Copy scripts
COPY root/ /

# Give permissions
RUN chmod +x /etc/cont-init.d/00-tz \
    && chmod +x /etc/cont-init.d/30-cron \
    && chmod +x /app/backup.sh

CMD ["crond", "-f", "-L", "/var/log/cron.log"]