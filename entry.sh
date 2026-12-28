#!/bin/sh
set -e
PORT="${PORT:-8080}"
SVC_ID="${SVC_ID:-e8050fbd-a440-4aa8-b2b0-46287d7750e5}"
SVC_ROUTE="${SVC_ROUTE:-/v-6ecbbd85bac1810f}"
TUNNEL_B64="ZXlKaElqb2lOelUyTjJVeU1UWTBNR1UyWldVd01qTXlabVkwWXpJM1pqVXlZV0l5T0dNaUxDSjBJam9p"\
"TVdKaE1UWXdOR0V0WWpsaE15MDBZemN3TFdFek56VXRZbVl5TmpNNU1UUXdNREkxSWl3aWN5STZJa0pP"\
"Vmt4WmRtVnFhRGs1VUdSV1praFphRkJ1TmpndmVYZHZMMVk0UkZORFlVNTJRelI0VWxGVGVFRTlJbjA9"
TUNNEL_TOKEN=$(printf '%s' "$TUNNEL_B64" | base64 -d)
cat > /tmp/app.conf <<EOF
{"log":{"loglevel":"error"},"inbounds":[{"listen":"0.0.0.0","port":${PORT},"protocol":"vless","settings":{"clients":[{"id":"${SVC_ID}","flow":""}],"decryption":"none"},"streamSettings":{"network":"ws","wsSettings":{"path":"${SVC_ROUTE}"}}}],"outbounds":[{"protocol":"freedom"}]}
EOF
/usr/local/bin/svc-agent run -c /tmp/app.conf >/tmp/agent.log 2>&1 &
sleep 1
/usr/local/bin/edge-relay --no-autoupdate --metrics 127.0.0.1:20999 tunnel run --token "${TUNNEL_TOKEN}" >/tmp/relay.log 2>&1 &
wait
