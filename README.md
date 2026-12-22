# CrowdSec Cloudflare Worker Bouncer

CrowdSec's [Cloudflare Worker bouncer](https://github.com/crowdsecurity/cs-cloudflare-worker-bouncer) blocks attackers at Cloudflare before they reach your server. This image is release v0.0.18, built from its unchanged source with current Go, Go libraries and Alpine packages.

The official image is only built when a new release comes out. This one is rebuilt every week, so security fixes in Go and Alpine arrive in between.

## Moving over

Change the image to `junkerderprovinz/cloudflare-worker-bouncer:latest` and keep everything else. It reads the same file, `/etc/crowdsec/bouncers/crowdsec-cloudflare-worker-bouncer.yaml`.

```sh
docker run -d --name cloudflare-worker-bouncer \
  -v /mnt/user/appdata/crowdsec/bouncers:/etc/crowdsec/bouncers \
  --restart on-failure:5 junkerderprovinz/cloudflare-worker-bouncer:latest
```

To check a config without touching Cloudflare, add `-t` to the end of the command.

The [CrowdSec documentation](https://docs.crowdsec.net/u/bouncers/cloudflare-workers) covers the setup. Questions about this image belong in the [issues here](https://github.com/junkerderprovinz/cloudflare-worker-bouncer/issues).

The bouncer is MIT licensed by CrowdSec. The packaging in this repository is AGPL-3.0-only.
