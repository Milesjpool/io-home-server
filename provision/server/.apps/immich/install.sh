#! /bin/bash

SVC_USER='svc-immich'
SVC_HOME='/srv/immich'

sudo mkdir -p "$SVC_HOME/upload" "$SVC_HOME/model-cache" "$SVC_HOME/redis" "$SVC_HOME/pgdata"

if ! getent passwd "$SVC_USER" >/dev/null; then
  sudo useradd -r -s /usr/sbin/nologin -d "$SVC_HOME" "$SVC_USER"
fi
sudo chown -R "$SVC_USER:$SVC_USER" "$SVC_HOME/upload" "$SVC_HOME/model-cache"

sudo usermod -aG media "$SVC_USER"
sudo usermod -aG render "$SVC_USER"

if [ ! -f private.env ]; then
  cat > private.env <<EOF
DB_USERNAME='immich'
DB_PASSWORD='$(openssl rand -hex 24)'
DB_DATABASE_NAME='immich'
EOF
  chmod 600 private.env
fi

source private.env

USER_UID="$(id "$SVC_USER" -u)" \
  USER_GID="$(id "$SVC_USER" -g)" \
  DB_USERNAME="$DB_USERNAME" \
  DB_PASSWORD="$DB_PASSWORD" \
  DB_DATABASE_NAME="$DB_DATABASE_NAME" \
  docker compose up -d
