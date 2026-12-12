# syntax=docker/dockerfile:1
FROM rust:1.100.1-bookworm@sha256:e8e9a26557403bec5a37ba8b0c3f57ec0992f984ade7dee820071ab418a86b85 AS build

WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY meet ./meet

COPY app/Cargo.toml ./app/Cargo.toml
COPY app/src/main.rs ./app/src/main.rs

RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/usr/local/cargo/git \
    --mount=type=cache,target=/src/target,sharing=locked \
    cargo build --locked --release -p zero-meet --bin zero-meet-server && \
    cp target/release/zero-meet-server /zero-meet-server

RUN mkdir /data

FROM gcr.io/distroless/cc-debian13:latest@sha256:d3060f1f46d2e4b2e11b5dfc1244df4402ec9f3e3cc2ecca5eae6bd1ee76890a

COPY --from=build /zero-meet-server /zero-meet-server
COPY --from=build --chown=65532:65532 /data /data

USER 65532:65532
ENTRYPOINT ["/zero-meet-server"]
CMD ["/data/server.key"]
