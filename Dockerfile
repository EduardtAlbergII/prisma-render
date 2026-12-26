# Studio editor (CPU only). Both stages use one distro so the worker matches its libraries.
FROM debian:trixie-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends g++ make && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY Makefile ./
COPY include include
COPY studio studio
COPY examples/compute/stream.hpp examples/compute/
# Portable binary: -march=native would tie the image to the build CPU.
RUN make ARCH= build/studio

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends python3 libstdc++6 && rm -rf /var/lib/apt/lists/* \
    && useradd --system --create-home prisma
WORKDIR /app
# --chown: the checkout may hold files with mode 0600.
COPY --chown=prisma:prisma . .
COPY --from=build --chown=prisma:prisma /app/build/studio build/studio
USER prisma
EXPOSE 8765
# "localhost" keeps the host list non-empty, which --host 0.0.0.0 requires.
CMD ["sh", "-c", "exec env PRISMA_EDITOR_HOSTS=\"localhost,$ALLOWED_DEV_ORIGINS\" python3 editor/server.py --host 0.0.0.0 --port 8765"]
