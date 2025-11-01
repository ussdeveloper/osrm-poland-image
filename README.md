# OSRM Poland Image

Gotowy obraz Docker z danymi routingu dla Polski (bez potrzeby zewnętrznych wolumenów).

## Cel

Dostarczyć gotowy obraz kontenera OSRM z obszarem Polski, który można zainstalować w Portainer podając tylko nazwę obrazu z GitHub Container Registry.

## Co zawiera repozytorium

- `Dockerfile` — multi-stage build pobierający dane OSM Polski i przetwarzający je (MLD pipeline). Finalny obraz zawiera przetworzone pliki w `/data` i uruchamia `osrm-routed`.
- `.github/workflows/build-and-push.yml` — GitHub Actions workflow automatycznie budujący i publikujący obraz do GitHub Container Registry (GHCR).
- `docker-compose.yml` — przykładowy plik do uruchomienia w Portainer Stack.

## Jak opublikować obraz

### Krok 1: Utwórz repo na GitHub

Utwórz nowe repozytorium na GitHub o nazwie `osrm-poland-image` pod kontem `ussdeveloper` (lub Twoim kontem).

### Krok 2: Wypchnij pliki do GitHub

```bash
cd c:\Users\sulaco\Desktop\route-docker-image\osrm-poland-image
git init
git add .
git commit -m "Initial OSRM Poland image"
git branch -M main
git remote add origin https://github.com/ussdeveloper/osrm-poland-image.git
git push -u origin main
```

### Krok 3: Uruchom workflow

Po pushu przejdź do:
- **Actions** → **Build and publish OSRM Poland image** → **Run workflow**

Workflow automatycznie:
1. Pobierze dane OSM Polski (~1GB)
2. Przetworzy je (może trwać 30-120 minut)
3. Opublikuje gotowy obraz do `ghcr.io/ussdeveloper/osrm-poland:latest`

**Uwaga:** Workflow używa `GITHUB_TOKEN` (automatycznie dostępny) i nie wymaga dodatkowych sekretów.

### Krok 4: Ustaw widoczność obrazu

Po zbudowaniu, obraz będzie domyślnie prywatny. Aby był publiczny:
1. Przejdź do https://github.com/ussdeveloper?tab=packages
2. Znajdź pakiet `osrm-poland`
3. **Package settings** → **Change visibility** → **Public**

## Jak uruchomić w Portainer

### Opcja A: Przez Add Container

1. W Portainer przejdź do **Containers** → **Add container**
2. Nazwa: `osrm-poland`
3. Image: `ghcr.io/ussdeveloper/osrm-poland:latest`
4. Port mapping: `5000:5000` (host:container)
5. Kliknij **Deploy the container**

### Opcja B: Przez Stack (docker-compose)

1. W Portainer przejdź do **Stacks** → **Add stack**
2. Nazwa: `osrm-poland`
3. Wklej zawartość pliku `docker-compose.yml` z tego repo:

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

4. Kliknij **Deploy the stack**

## Testowanie API

Po uruchomieniu kontenera przetestuj endpoint (przykład trasa Kraków → Warszawa):

```bash
curl "http://localhost:5000/route/v1/driving/19.9571193,50.0563014;21.0071036,52.2186679?overview=false&steps=false"
```

Oczekiwana odpowiedź:
```json
{
  "code": "Ok",
  "routes": [{
    "duration": 11915.5,
    "distance": 295061
  }]
}
```

## Szczegóły techniczne

- **Rozmiar obrazu:** ~5GB (zawiera przetworzone dane OSM Polski)
- **Algorytm:** MLD (Multi-Level Dijkstra) — szybkie zapytania, umiarkowane użycie pamięci
- **Profil:** car (samochód)
- **Dane:** Poland OSM extract z Geofabrik (aktualizowane przy każdym buildzie)

## Uwagi

- Obraz jest duży — pierwsze pobranie w Portainer może zająć kilka minut.
- GitHub Actions może zająć długo (30-120 min) — śledź postęp w zakładce Actions.
- Jeśli workflow przekroczy limit czasu (6h), rozważ przygotowanie plików `.osrm*` lokalnie i uproszczenie Dockerfile do samego `COPY`.
