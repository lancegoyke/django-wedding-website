# Wedding site (Django 4.1) — containerized for Hetzner/Caddy deployment.
FROM python:3.11-slim AS runtime

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1

# Runtime deps: postgresql-client provides pg_isready for the entrypoint wait-loop.
# (psycopg2-binary bundles libpq, so no build toolchain needed.)
RUN apt-get update && apt-get install -y --no-install-recommends \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Non-root user (matches the fountain-pen-log pattern).
RUN groupadd --gid 1000 django \
    && useradd --uid 1000 --gid django --shell /bin/bash --create-home django

WORKDIR /app

COPY requirements.txt ./
RUN pip install -r requirements.txt

COPY . .

# Static output dir (collectstatic target = STATIC_ROOT = /app/static), owned by app user.
RUN mkdir -p /app/static \
    && chown -R django:django /app

COPY docker-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

USER django

ENV DJANGO_SETTINGS_MODULE=bigday.settings.production \
    PYTHONPATH=/app

EXPOSE 8000

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["web"]
