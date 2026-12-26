# Studio editor: CPU by default, optional GPU through WebGPU on Vulkan.
# All stages use one distro so the worker matches its libraries.
FROM debian:trixie-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends g++ make && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY Makefile ./
COPY include include
COPY studio studio
COPY examples/compute/stream.hpp examples/compute/
# Portable binary: -march=native would tie the image to the build CPU.
RUN make ARCH= build/studio

FROM node:24-trixie-slim AS webgpu
WORKDIR /app/examples/compute
COPY examples/compute/package.json examples/compute/pnpm-lock.yaml ./
RUN npm install --global pnpm@11 && pnpm install --frozen-lockfile --ignore-scripts

FROM node:24-trixie-slim
# Mesa: AMD/Intel Vulkan drivers. EGL and X11 libraries: needed by the mounted NVIDIA driver.
RUN apt-get update && apt-get install -y --no-install-recommends python3 libstdc++6 \
      libvulkan1 mesa-vulkan-drivers libegl1 libxext6 libx11-6 && rm -rf /var/lib/apt/lists/* \
    && useradd --system --create-home prisma
# The NVIDIA toolkit default (utility,compute) leaves out Vulkan.
ENV NVIDIA_DRIVER_CAPABILITIES=graphics,utility
# `--gpus all` mounts the NVIDIA libraries but can omit the manifests that point to them.
RUN mkdir -p /etc/vulkan/icd.d /usr/share/glvnd/egl_vendor.d \
    && printf '%s\n' '{"file_format_version":"1.0.0","ICD":{"library_path":"libGLX_nvidia.so.0","api_version":"1.3.0"}}' \
      > /etc/vulkan/icd.d/nvidia_icd.json \
    && printf '%s\n' '{"file_format_version":"1.0.0","ICD":{"library_path":"libEGL_nvidia.so.0"}}' \
      > /usr/share/glvnd/egl_vendor.d/10_nvidia.json
WORKDIR /app
# --chown: the checkout may hold files with mode 0600.
COPY --chown=prisma:prisma . .
COPY --from=build --chown=prisma:prisma /app/build/studio build/studio
COPY --from=webgpu --chown=prisma:prisma /app/examples/compute/node_modules examples/compute/node_modules
USER prisma
EXPOSE 8765
# "localhost" keeps the host list non-empty, which --host 0.0.0.0 requires.
CMD ["sh", "-c", "exec env PRISMA_EDITOR_HOSTS=\"localhost,$ALLOWED_DEV_ORIGINS\" python3 editor/server.py --host 0.0.0.0 --port 8765"]
