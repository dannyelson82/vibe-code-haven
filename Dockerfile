# vibe-code-haven: a Linux x86 worker for Claude Code, running as a container on Unraid.
# Docker CLI only (no Docker engine, no socket): builds go to the separate rootless BuildKit container.
# Claude Code, Rust (rustup) and other per-user tools install into /home/claude on first run, so they
# persist across rebuilds and update themselves.
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 TZ=Etc/UTC

RUN apt-get update && apt-get install -y --no-install-recommends \
      tini openssh-server sudo tmux ttyd supervisor git git-lfs curl wget ca-certificates gnupg jq \
      unzip zip xz-utils zstd build-essential pkg-config cmake python3 python3-pip python3-venv ripgrep \
      fd-find htop rsync less nano vim iproute2 iputils-ping dnsutils lsof tzdata util-linux \
      openjdk-17-jdk-headless \
    && rm -rf /var/lib/apt/lists/*

# Docker CLI + buildx, GitHub CLI and Node.js 22 from their own signed apt repositories
RUN install -m 0755 -d /etc/apt/keyrings \
    && curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc \
    && echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu noble stable" \
         > /etc/apt/sources.list.d/docker.list \
    && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o /etc/apt/keyrings/githubcli.gpg \
    && echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/githubcli.gpg] https://cli.github.com/packages stable main" \
         > /etc/apt/sources.list.d/github-cli.list \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_22.x nodistro main" \
         > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update && apt-get install -y --no-install-recommends docker-ce-cli docker-buildx-plugin gh nodejs \
    && rm -rf /var/lib/apt/lists/*

RUN curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/usr/local/bin UV_NO_MODIFY_PATH=1 sh

# Ollama (the GPU comes from Unraid's Nvidia runtime); models live on the ai-models share
RUN curl -fsSL https://ollama.com/install.sh | sh

COPY rootfs/ /

RUN chmod 0755 /usr/local/bin/vibe-* && chmod 0644 /etc/ssh/sshd_config.d/vibe.conf \
    && cat /etc/vibe/root-bashrc-extra >> /root/.bashrc

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/vibe-start.sh"]
