FROM node:22-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    bash \
    ca-certificates \
    curl \
    git \
    openssl \
  && rm -rf /var/lib/apt/lists/*

# Install OpenClaw via the official one-line installer (non-interactive).
RUN curl -fsSL https://openclaw.ai/install.sh | bash -s -- --install-method npm --no-onboard --no-prompt \
  && npm cache clean --force

ENV HOME=/home/node
WORKDIR /home/node

# Ensure the runtime user can write into HOME mounts.
RUN chown -R node:node /home/node
USER node

# Default gateway command (override in apple-container.sh if needed).
CMD ["openclaw", "gateway", "--allow-unconfigured", "--bind", "loopback", "--port", "18789"]
