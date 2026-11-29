FROM python:3.12-slim

LABEL org.opencontainers.image.title="Bandcamp Download 2.0" \
      org.opencontainers.image.version="2.0"

# tzdata so TZ=Europe/London etc. works for the schedule.
RUN apt-get update \
 && apt-get install -y --no-install-recommends tzdata \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
# Only the code goes in the image: the login cookie comes from .env at runtime.
COPY bandcamp_download.py scheduler.py ./

# Defaults for running the image on its own; docker-compose.yml sets its own
# BANDCAMP_TEMP_DIR (/work) and the schedule (SYNC_TIME defaults to 04:00 in scheduler.py).
ENV PYTHONUNBUFFERED=1 \
    TZ=UTC \
    BANDCAMP_SYNC_DEST=/music \
    BANDCAMP_TEMP_DIR=/tmp \
    BANDCAMP_LOG_DIR=/music/.bandcamp-sync-logs \
    SYNC_LOG_FILE=/logs/sync.log

CMD ["python", "-u", "/app/scheduler.py"]
