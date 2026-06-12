#!/usr/bin/env bash
# Render.com build script. Set the service's "Build Command" to:
#   ./build.sh
# and "Start Command" to:
#   gunicorn config.wsgi:application
set -o errexit

pip install -r requirements.txt

# Collect admin static files (served by WhiteNoise) and apply migrations.
python manage.py collectstatic --no-input
python manage.py migrate

# Seed the AI course catalogue + demo account (idempotent).
python manage.py seed_demo
