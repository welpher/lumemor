# docker

- Multi-stage build: CGO builder (libvips + onnxruntime) → debian-slim runtime (ffmpeg + exiftool), linux/amd64 + arm64; the AI models download into the data volume at runtime
- PostgreSQL: the stock `pgvector/pgvector:pg17` image from the compose file
- Target: `docker compose up` = lumemor + postgres, two containers, nothing else

Dockerfiles and compose files land here during implementation.
