#!/usr/bin/env bash

mkdir -p /config/data /config/storage /tmp/pgadmin/conf

# The first run creates the initial admin account. Without these variables
# pgAdmin prompts on stdin, which fails under a container with no TTY.
export PGADMIN_SETUP_EMAIL="${PGADMIN_SETUP_EMAIL:-admin@example.com}"
export PGADMIN_SETUP_PASSWORD="${PGADMIN_SETUP_PASSWORD:-changeme-placeholder}"

# pgAdmin does not read PGADMIN_CONFIG_* variables. It takes DATA_DIR from
# config_local.py on sys.path, and LOG_FILE, SQLITE_PATH, SESSION_DB_PATH and
# STORAGE_DIR are then placed under that DATA_DIR.
cat > /tmp/pgadmin/conf/config_local.py <<'EOF'
DATA_DIR = '/config/data'
EOF
export PYTHONPATH=/tmp/pgadmin/conf${PYTHONPATH:+:$PYTHONPATH}

# The pgadmin4 wheel does not ship gunicorn_config.py. The WSGI app is
# pgAdmin4:app, which lives in the pgadmin4 package directory.
PGADMIN_DIR="$(/app/pgadmin/venv/bin/python -c 'import sysconfig; print(sysconfig.get_paths()["purelib"])')/pgadmin4"

cd /app/pgadmin || exit 1
exec /app/pgadmin/venv/bin/gunicorn \
  --bind 0.0.0.0:5050 \
  --workers 1 \
  --threads 25 \
  --chdir "${PGADMIN_DIR}" \
  pgAdmin4:app
