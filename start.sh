#!/bin/sh
# Binary direct-run: write agent config from env (fixed UUID),
# serve the 绿叶公益 page, then exec nezha-agent in the foreground.
set -e

PORT="${PORT:-4567}"
UUID="${NZ_UUID:-2f4a6b13-aadf-4d7a-b3aa-0adcc369c3b8}"

cat > /app/config.yml <<EOF
client_secret: "${NZ_SECRET:-BFbvpxSlBTUugp3gDzezVKkZ22BV0CeL}"
debug: false
disable_auto_update: true
disable_command_execute: false
disable_force_update: true
disable_nat: false
disable_send_query: false
gpu: false
insecure_tls: false
ip_report_period: 1800
report_delay: 3
server: "${NZ_SERVER:-nz.zxydk1715.dpdns.org:443}"
skip_connection_count: false
skip_procs_count: false
temperature: false
tls: ${NZ_TLS:-true}
uuid: "${UUID}"
EOF

echo "[start] agent config written, uuid=${UUID}"

cd /app
busybox httpd -f -p "$PORT" -h /app &
echo "[start] 绿叶公益 page listening on :${PORT}"

exec /app/nezha-agent -c /app/config.yml
