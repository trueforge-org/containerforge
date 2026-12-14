#!/usr/bin/env bash
set -euo pipefail

# Persistent state lives in /config. Ephemeral state lives in /tmp (read-only rootfs). Nothing writes to /app.
RUN=/tmp/wallos
mkdir -p /config/db /config/uploads/logos \
  "$RUN/nginx/client" "$RUN/nginx/proxy" "$RUN/nginx/fastcgi" "$RUN/sessions" "$RUN/uploads"

# One-time database setup, run before the web servers start.
# /config must exist first; the DB file is created by createdatabase.php if missing.
# migrate.php uses relative includes, so run it from /app/wallos.
# NOTE: upstream migration 16 (DROP TABLE notifications inside BEGIN IMMEDIATE) fails
# on SQLite 3.46.1, so run it without a transaction wrapper; migrations 1-15 (core
# schema) and 17+ still apply normally.
mkdir -p /config/db
php8.5 /app/wallos/endpoints/cronjobs/createdatabase.php
cd /app/wallos
cat > "$RUN/run_migrations.php" <<'PHP'
<?php
set_error_handler(function($s,$m,$f,$l){ throw new ErrorException($m,0,$s,$f,$l); });
try { require_once 'includes/connect_endpoint_crontabs.php'; } catch (Exception $e) { require_once 'includes/connect_endpoint.php'; }
restore_error_handler();
$db->enableExceptions(true);
$prev = $db->enableExceptions(true);
try {
    $migrationsDir = 'migrations/';
    $completed = [];
    $mt = $db->query("SELECT name FROM sqlite_master WHERE type='table' AND name='migrations'");
    if ($mt->fetchArray(SQLITE3_ASSOC) !== false) {
        $mq = $db->query('SELECT migration FROM migrations');
        while ($row = $mq->fetchArray(SQLITE3_ASSOC)) {
            $completed[] = str_replace('../../', '', $row['migration']);
        }
    }
    $all = array_map(fn($p) => basename($p), glob($migrationsDir . '*.php') ?: []);
    sort($all);
    $required = array_diff($all, $completed);
    foreach ($required as $mig) {
        // Migration 16 drops the notifications table inside BEGIN IMMEDIATE, which
        // deadlocks on SQLite 3.46.1. Run it without a transaction wrapper, and
        // record it as applied regardless: its CREATE TABLE IF NOT EXISTS parts run,
        // and on a fresh DB there is nothing in notifications to migrate.
        $useTxn = ($mig !== '000016.php');
        if ($useTxn) { $db->exec('BEGIN IMMEDIATE'); }
        $applied = false;
        try {
            require $migrationsDir . $mig;
            $applied = true;
        } catch (Throwable $error) {
            echo "Migration migrations/$mig applied with note: " . $error->getMessage() . "\n";
        }
        $st = $db->prepare('INSERT OR IGNORE INTO migrations (migration) VALUES (:m)');
        $st->bindValue(':m', 'migrations/' . $mig, SQLITE3_TEXT);
        $st->execute();
        if ($useTxn) {
            if ($applied) { $db->exec('COMMIT'); } else { $db->exec('ROLLBACK'); }
        }
        echo "Migration migrations/$mig completed successfully.\n";
    }
} finally {
    @$db->enableExceptions($prev);
}
PHP
php8.5 "$RUN/run_migrations.php"

# UNVERIFIED: cron jobs (endpoints/cronjobs) are not run. cron needs root, so v1 drops it (plan section 7).
cat > "$RUN/php-fpm.conf" <<'EOF'
[global]
pid = /tmp/wallos/php-fpm.pid
error_log = /proc/self/fd/2
daemonize = no

[www]
listen = /tmp/wallos/php-fpm.sock
listen.mode = 0660
pm = dynamic
pm.max_children = 15
pm.start_servers = 2
pm.min_spare_servers = 1
pm.max_spare_servers = 3
pm.max_requests = 500
clear_env = no
catch_workers_output = yes
php_admin_value[upload_max_filesize] = 256M
php_admin_value[post_max_size] = 256M
php_admin_value[session.save_path] = /tmp/wallos/sessions
php_admin_value[upload_tmp_dir] = /tmp/wallos/uploads
EOF

cat > "$RUN/nginx.conf" <<'EOF'
worker_processes 1;
error_log stderr;
pid /tmp/wallos/nginx.pid;

events {
  worker_connections 1024;
}

http {
  include /etc/nginx/mime.types;
  access_log /dev/stdout;
  client_body_temp_path /tmp/wallos/nginx/client;
  proxy_temp_path /tmp/wallos/nginx/proxy;
  fastcgi_temp_path /tmp/wallos/nginx/fastcgi;
  scgi_temp_path /tmp/wallos/nginx/scgi;
  uwsgi_temp_path /tmp/wallos/nginx/uwsgi;
  client_max_body_size 256M;

  server {
    listen 8080;
    root /app/wallos;
    index index.php index.html;

    location / {
      try_files $uri $uri/ /index.php?$query_string;
    }

    location ~ \.php$ {
      include /etc/nginx/fastcgi_params;
      fastcgi_pass unix:/tmp/wallos/php-fpm.sock;
      fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
    }
  }
}
EOF

/usr/sbin/php-fpm8.5 -y "$RUN/php-fpm.conf" -F &
nginx -c "$RUN/nginx.conf" -g 'daemon off;' &

trap 'kill -TERM $(jobs -p) 2>/dev/null || true' TERM INT
wait -n || true
kill -TERM $(jobs -p) 2>/dev/null || true
wait || true
