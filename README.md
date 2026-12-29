# Dynamic DNS

A tiny dynamic DNS updater for Cloudflare. Every few minutes it checks your public IPv4 address and updates the listed Cloudflare A records if it has changed.

## Usage

Run it as a Docker Compose stack (e.g. in Portainer):

```yaml
services:
  ddns:
    image: ghcr.io/<your-github-username>/ddns:latest
    container_name: ddns
    restart: unless-stopped
    environment:
      - CF_TOKEN=${CF_TOKEN}
      - ZONE_ID=${ZONE_ID}
      - RECORDS=mc.example.com
```

### Environment variables

| Variable   | Required | Description |
|------------|----------|-------------|
| `CF_TOKEN` | Yes | Cloudflare API token with **Zone → DNS → Edit** permission |
| `ZONE_ID`  | Yes | Zone ID from the domain's Overview page in Cloudflare |
| `RECORDS`  | Yes | Space-separated list of A records to update, e.g. `mc.example.com mc2.example.com` |
| `INTERVAL` | No  | Seconds between checks (default `300`) |

### Notes

- Records must already exist in Cloudflare; this updates them, it doesn't create them.
- Only list public-facing records. Never include records that should point to a LAN IP.
- Check the container logs to see updates and errors.

## Development

`main` is protected: changes go through a pull request. Builds use the shared `docker-publish` workflow. Pull requests build the image as a check, and merging to `main` publishes it to GHCR.