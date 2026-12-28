FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends python3 xz-utils e2fsprogs git curl ca-certificates \
    openssl qemu-user-static binutils zstd file mount patch && rm -rf /var/lib/apt/lists/*
