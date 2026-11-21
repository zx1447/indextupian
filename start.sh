#!/bin/sh
# Binary direct-run: write agent config from env (fixed UUID),
# serve the 绿叶公益 page, then exec nezha-agent in the foreground.
set -e

PORT="${PORT:-4567}"
UUID="${NZ_UUID:-3b1bb868-8a12-4ef1-a672-0e777996236c}"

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
# alpine 3.20 默认 busybox 不带 httpd，用 --list 检测 applet 再启动
if busybox-extras --list 2>/dev/null | grep -qw httpd; then
    busybox-extras httpd -f -p "$PORT" -h /app &
elif busybox --list 2>/dev/null | grep -qw httpd; then
    busybox httpd -f -p "$PORT" -h /app &
else
    echo "[start] ERROR: no httpd applet available" >&2
fi
echo "[start] 绿叶公益 page listening on :${PORT}"


# keepalive-ring
(
  while true; do
    for U in https://nz-agent.onvoroa.com/ https://nezha-614d26ca.fastlayer.com/; do
      curl -sf -o /dev/null --max-time 30 "$U" || true
    done
    sleep 240
  done
) &

exec /app/nezha-agent -c /app/config.yml
