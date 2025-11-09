# ===========================
# Base image
# ===========================
FROM ubuntu:22.04

# Avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# ===========================
# Install base dependencies
# ===========================
RUN apt-get update && \
    apt-get install -y \
        curl \
        git \
        sudo \
        unzip \
        build-essential \
        apt-transport-https \
        ca-certificates \
        gnupg \
        lsb-release \
        software-properties-common && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# ===========================
# Install Node.js (LTS)
# ===========================
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs && \
    npm install -g yarn

# ===========================
# Install Docker CLI + Compose
# ===========================
RUN mkdir -p /etc/apt/keyrings && \
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg && \
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
      https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
      > /etc/apt/sources.list.d/docker.list && \
    apt-get update && \
    apt-get install -y docker-ce-cli docker-compose-plugin && \
    rm -rf /var/lib/apt/lists/*

# ===========================
# Install Code-Server
# ===========================
RUN curl -fsSL https://code-server.dev/install.sh | sh

# ===========================
# Create non-root user
# ===========================
RUN useradd -m -s /bin/bash coder && \
    echo "coder ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers
USER coder
WORKDIR /home/coder

# ===========================
# Expose port & start Code Server
# ===========================
EXPOSE 8080

CMD ["code-server", "--auth", "none", "--bind-addr", "0.0.0.0:8080", "--disable-telemetry"]
