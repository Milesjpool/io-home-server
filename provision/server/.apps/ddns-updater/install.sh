#! /bin/bash

source ../../private.env

SVC_USER='svc-ddns-updater'
SVC_HOME='/srv/ddns-updater'

sudo mkdir -p "$SVC_HOME/data"

if ! getent passwd "$SVC_USER" >/dev/null; then
  sudo useradd -r -s /usr/sbin/nologin -d "$SVC_HOME" "$SVC_USER"
fi
sudo chown -R "$SVC_USER:$SVC_USER" "$SVC_HOME"

CONFIG_FILE="$SVC_HOME/data/config.json"
if [ ! -f "$CONFIG_FILE" ]; then
  echo "Enter Porkbun API credentials for dyn.$SERVER_PUBLIC_URL DDNS (https://porkbun.com/account/api)."

  read -p "  API Key: " api_key
  read -s -p "  Secret Key: " secret_api_key
  echo

  cat <<EOF | sudo tee "$CONFIG_FILE" > /dev/null
{
  "settings": [
    {
      "provider": "porkbun",
      "domain": "dyn.$SERVER_PUBLIC_URL",
      "api_key": "$api_key",
      "secret_api_key": "$secret_api_key",
      "ip_version": "ipv4",
      "ttl": 300
    }
  ]
}
EOF

  sudo chown "$SVC_USER:$SVC_USER" "$CONFIG_FILE"
  sudo chmod 600 "$CONFIG_FILE"
fi

USER_UID="$(id "$SVC_USER" -u)" \
  USER_GID="$(id "$SVC_USER" -g)" \
  docker compose up -d
