# Multi-stage OSRM image that downloads and preprocesses Poland OSM inside builder
# Final image contains only the runtime + preprocessed /data files (no volumes needed)

FROM ghcr.io/project-osrm/osrm-backend:latest AS builder

# Create data dir
RUN mkdir -p /data

# Download Poland OSM extract
# NOTE: this will download ~1GB and preprocess; the build can take a long time.
RUN wget https://download.geofabrik.de/europe/poland-latest.osm.pbf -O /data/poland.osm.pbf

# Extract + MLD pipeline (recommended)
RUN osrm-extract -p /opt/car.lua /data/poland.osm.pbf
RUN osrm-partition /data/poland.osrm
RUN osrm-customize /data/poland.osrm

# If you prefer CH pipeline instead, replace the three lines above with:
# RUN osrm-extract -p /opt/car.lua /data/poland.osm.pbf
# RUN osrm-contract /data/poland.osrm

# Final runtime image
FROM ghcr.io/project-osrm/osrm-backend:latest

# Copy preprocessed data from builder stage
COPY --from=builder /data/poland.osrm* /data/

# Expose OSRM port
EXPOSE 5000

# Default command: start osrm-routed using MLD (fast queries)
CMD ["osrm-routed", "--algorithm", "mld", "/data/poland.osrm"]
