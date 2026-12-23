FROM debian:bookworm-slim

RUN apt-get update \
  && apt-get install --yes --no-install-recommends \
    ca-certificates \
    curl \
    git \
    sudo \
  && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --shell /bin/bash dotfiles \
  && echo 'dotfiles ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/dotfiles

ENV HOME=/home/dotfiles
USER dotfiles
WORKDIR /home/dotfiles

COPY --chown=dotfiles:dotfiles . /tmp/dotfiles-src

RUN git -C /tmp/dotfiles-src status --porcelain | grep -q . && { \
      git -C /tmp/dotfiles-src config user.name "dotfiles-test" && \
      git -C /tmp/dotfiles-src config user.email "dotfiles-test@example.com" && \
      git -C /tmp/dotfiles-src add -A && \
      git -C /tmp/dotfiles-src commit --no-gpg-sign -m "docker-test snapshot"; \
    } || true

CMD ["bash", "-lc", "git clone /tmp/dotfiles-src \"$HOME/dotfiles\" && cd \"$HOME/dotfiles\" && ./install.sh && ./scripts/verify-agents.sh && test -L \"$HOME/.zshrc\" && test -L \"$HOME/.gitconfig\" && test \"$HOME/.claude/rules\" -ef \"$HOME/.agents/rules\" && test \"$HOME/.claude/skills\" -ef \"$HOME/.agents/skills\" && test \"$HOME/.claude/agents\" -ef \"$HOME/.agents/agents\" && test \"$HOME/.codex/agents\" -ef \"$HOME/.agents/agents\" && test \"$HOME/.copilot/copilot-instructions.md\" -ef \"$HOME/.agents/AGENTS.md\" && zsh -ic 'for tool in zsh stow bun pnpm pre-commit gh fzf gpg jq; do command -v \"$tool\" >/dev/null || exit 1; done' && echo 'dotfiles setup passed'"]
