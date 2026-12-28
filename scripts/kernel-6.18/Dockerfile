FROM debian:trixie-slim
RUN apt-get -o Acquire::Retries=5 update && apt-get -o Acquire::Retries=5 install -y --no-install-recommends python3 xz-utils e2fsprogs git curl ca-certificates \
    openssl qemu-user-static binutils zstd file mount patch && rm -rf /var/lib/apt/lists/*
