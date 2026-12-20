FROM rust:1-alpine AS build
WORKDIR /build
ARG SOURCE_DATE_EPOCH

RUN apk add --no-cache musl-dev

COPY Cargo.toml Cargo.lock ./
RUN mkdir src && echo 'fn main() {}' > src/main.rs && cargo fetch --locked

COPY src ./src
COPY assets ./assets

RUN cargo rustc --release --locked -- -C target-feature=+crt-static

FROM scratch

ARG VERSION=dev
LABEL org.opencontainers.image.title="watermarker" \
      org.opencontainers.image.description="Visible and invisible watermarking for PNG/JPEG" \
      org.opencontainers.image.source="https://github.com/deoktr/watermarker" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.version="${VERSION}"

COPY --from=build /build/target/release/watermarker /watermarker

# Run unprivileged; pass --user "$(id -u):$(id -g)" so bind-mounted outputs
# are owned by the host user.
USER 65532:65532

ENTRYPOINT ["/watermarker"]
