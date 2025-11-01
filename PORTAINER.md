# OSRM Poland - Quick Portainer Setup

## For Portainer Stack

Copy this content and paste it in Portainer → Stacks → Add stack:

```yaml
version: '3.8'

services:
  osrm-poland:
    image: ghcr.io/ussdeveloper/osrm-poland:latest
    container_name: osrm-poland
    ports:
      - "5000:5000"
    restart: unless-stopped
```

## For Portainer Container

Or use Portainer → Containers → Add container with these settings:
- **Name:** osrm-poland
- **Image:** ghcr.io/ussdeveloper/osrm-poland:latest
- **Port mapping:** 5000:5000 (host:container)
- **Restart policy:** Unless stopped

## Test the API

After deployment, test with:

```bash
curl "http://YOUR_SERVER_IP:5000/route/v1/driving/19.9571193,50.0563014;21.0071036,52.2186679?overview=false&steps=false"
```

Expected response:
```json
{
  "code": "Ok",
  "routes": [{
    "duration": 11915.5,
    "distance": 295061
  }]
}
```

This calculates a route from Kraków (Rzeźnicza 6) to Warszawa (Filtrowa): ~295 km, ~3h 18min.
