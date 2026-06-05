#!/bin/bash
set -e

wait_for_db() {
    echo "Waiting for database at ${DB_HOST:-postgres}:${DB_PORT:-5432}..."
    until pg_isready -h "${DB_HOST:-postgres}" -p "${DB_PORT:-5432}" -U "${DB_USER:-postgres}" >/dev/null 2>&1; do
        echo "  ...not ready, waiting"
        sleep 2
    done
    echo "Database is ready."
}

run_migrations() {
    echo "Running migrations..."
    python manage.py migrate --noinput
}

collect_static() {
    echo "Collecting static files..."
    python manage.py collectstatic --noinput
}

case "$1" in
    web)
        wait_for_db
        run_migrations
        collect_static
        echo "Starting Gunicorn..."
        exec gunicorn bigday.wsgi:application \
            --bind 0.0.0.0:8000 \
            --workers 3 \
            --timeout 30 \
            --access-logfile - \
            --error-logfile - \
            --log-level info
        ;;
    migrate)
        wait_for_db
        run_migrations
        ;;
    collectstatic)
        collect_static
        ;;
    shell)
        wait_for_db
        exec python manage.py shell
        ;;
    bash)
        exec /bin/bash
        ;;
    *)
        echo "Usage: $0 {web|migrate|collectstatic|shell|bash}"
        exit 1
        ;;
esac
