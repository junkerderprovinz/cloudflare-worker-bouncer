#!/bin/sh
# Checks the version and lets the bouncer validate a config without a network.
set -eu
img=$1
want=$(sed -n 's/^ARG BOUNCER_VERSION=//p' "$(dirname "$0")/../Dockerfile")
docker run --rm "$img" -version | tee /dev/stderr | grep -qF "version: $want-"
docker run --rm --network none --entrypoint sh "$img" -c '
  cat > /tmp/config.yaml <<YAML
crowdsec_config:
  lapi_url: http://127.0.0.1:8080/
  lapi_key: smoke
  update_frequency: 10s
cloudflare_config:
  accounts:
    - id: smoke
      token: smoke
      account_name: smoke
      zones:
        - zone_id: smoke
          actions: [ban]
          default_action: ban
          routes_to_protect: ["example.com/*"]
log_mode: stdout
log_level: info
YAML
  crowdsec-cloudflare-worker-bouncer -t -c /tmp/config.yaml' 2>&1 | tee /dev/stderr | grep -q 'config is valid'
echo "smoke test passed"
