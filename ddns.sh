#!/bin/sh
# Keeps Cloudflare A records pointed at this network's public IP.
# Env: CF_TOKEN, ZONE_ID, RECORDS (space-separated names), INTERVAL (seconds)
API="https://api.cloudflare.com/client/v4/zones/$ZONE_ID/dns_records"
INTERVAL="${INTERVAL:-300}"
echo "$(date) ddns started for: $RECORDS (every ${INTERVAL}s)"

while true; do
  # Ask Cloudflare what our public IPv4 is
  IP=$(curl -fsS https://1.1.1.1/cdn-cgi/trace | sed -n 's/^ip=//p')

  if [ -z "$IP" ]; then
    echo "$(date) could not get public IP"
  else
    for NAME in $RECORDS; do
      REC=$(curl -fsS -H "Authorization: Bearer $CF_TOKEN" "$API?type=A&name=$NAME")
      ID=$(echo "$REC" | jq -r '.result[0].id // empty')
      OLD=$(echo "$REC" | jq -r '.result[0].content // empty')

      if [ -z "$ID" ]; then
        echo "$(date) $NAME: record not found or API error"
      elif [ "$IP" != "$OLD" ]; then
        if curl -fsS -X PATCH \
             -H "Authorization: Bearer $CF_TOKEN" \
             -H "Content-Type: application/json" \
             --data "{\"content\":\"$IP\"}" "$API/$ID" >/dev/null; then
          echo "$(date) $NAME: $OLD -> $IP"
        else
          echo "$(date) $NAME: update failed"
        fi
      fi
    done
  fi
  sleep "$INTERVAL"
done