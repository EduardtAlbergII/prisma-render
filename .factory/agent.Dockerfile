ARG FACTORY_AGENT_IMAGE
FROM ${FACTORY_AGENT_IMAGE}

USER root
RUN install -m 0755 -d /etc/apt/keyrings && curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc && echo "deb [signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian $(. /etc/os-release && echo $VERSION_CODENAME) stable" > /etc/apt/sources.list.d/docker.list && apt-get update && apt-get install -y --no-install-recommends docker-ce-cli docker-buildx-plugin && rm -rf /var/lib/apt/lists/*
# For check-demo and check-csg; pins match examples/berry-pop/package.json and studio/requirements-csg.txt.
# /node_modules: ES module imports ignore NODE_PATH, but every checkout path resolves up to /.
RUN npm install --prefix / --no-save --no-package-lock --ignore-scripts --no-audit --no-fund --cache /tmp/npm-cache three@0.180.0 \
    && rm -rf /tmp/npm-cache \
    && pip3 install --break-system-packages --no-cache-dir --only-binary=:all: manifold3d==3.3.2 numpy==2.3.5 \
    && python3 -c 'import manifold3d, numpy' \
    && node --input-type=module -e 'import "three"'
USER node
