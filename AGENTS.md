# Repository Guidelines

## Project Structure & Module Organization

This repository manages public-safe dotfiles with GNU Stow. Top-level folders hold these items:

- `userconfig/`: the Stow packages for the home directory. Each package mirrors paths under `$HOME`.
  - `userconfig/shell/`: Zsh startup files (`.zshrc`, `.zshenv`).
  - `userconfig/git/`: global Git configuration, ignore rules, and commit template.
  - `userconfig/local/`: tracked, public-safe machine configuration plus gitignored secrets; only secrets use a tracked `.example` template.
  - `userconfig/cron/`: crontab entries and the jobs they run; `scripts/cron.sh` installs them into the user crontab. Jobs run with cron's `PATH=/usr/bin:/bin`, so `env bash` resolves to Bash 3.2 on macOS.
- `.agents/`: canonical portable instructions (`AGENTS.md`), rules, generated skills, sub-agent definitions, shared skill references, and MCP configuration. Put a procedure that several skills need in `.agents/references/` and point each skill at its `~/.agents/references/` path. Put each sub-agent in `.agents/agents/` as a Claude Code `<name>.md` file and a Codex `<name>.toml` role file that points to the Markdown file.
- `skills/`: tracked custom skill sources linked into `.agents/skills`. The skills in `skills-lock.json` are tracked as real directories in `.agents/skills` and linked from `.claude/skills`.
- `licenses/`: the license of each third-party source that the repository contains now or contained in its commit history. `licenses/README.md` maps each repository path to its upstream, license, and license file. If you add, change, or remove third-party content, update `licenses/README.md` and add the upstream license text as `licenses/<owner>-<repo>.txt`.
- `scripts/`: install, update, Stow, cron, GPG signing, Claude Code settings (`claude-settings.sh` merges the `env` values and the MCP settings into `~/.claude/settings.json`: no claude.ai connectors and no browser-use plugin. Each project keeps its MCP servers in its own `.mcp.json`), cloud-environment, Docker test, Windows agent sync (`sync-agents.ps1`), and agent-verification utilities. `setup.sh` at the root runs install, Stow, and cron setup.

Keep new configuration in the appropriate Stow package and preserve its intended home-directory path.

## Setup Script Behavior

`README.md` holds only the user setup steps. Keep the script details in this section. If you change a setup command or what a setup changes on the machine, update `README.md` too.

- `scripts/install.sh` uses the first package manager that it finds: Homebrew, then APT, then winget on Windows only. With APT, it installs Bun and pnpm with their official install scripts. Winget does not supply GNU Stow, Zsh, or pre-commit. If the script finds no package manager, it installs Homebrew. It keeps an existing Oh My Zsh installation, and you can run it again safely.
- `userconfig/shell/.oh-my-zsh-plugins` declares the Oh My Zsh plugins, one for each line: a name, and a Git URL for a plugin that Oh My Zsh does not bundle. `scripts/oh-my-zsh.sh` validates the list and clones the external plugins. `.zshrc` makes its `plugins` array from the same ordered list.
- `scripts/stow.sh` does all dotfile and skill setup. It runs the agent verification before it links the skills. It creates `~/.secrets` from `userconfig/local/.secrets.example` only when the file is missing, and keeps an existing file or symbolic link.
- `scripts/update.sh` stops on local changes, then runs `git pull --rebase`. If the install files changed, it runs `setup.sh`. Otherwise, it runs `stow.sh`, and runs `cron.sh` when `userconfig/cron/` changed. Then it runs the agent verification.
- `scripts/cloud-setup.sh` links `~/.agents` to `.agents` and makes the Claude compatibility links. It does not install packages, Stow the home-directory packages, or install cron jobs. A cloud environment keeps the result, so a new push arrives only when the environment runs its setup script again.
- `scripts/sync-agents.ps1` installs only the agent configuration on Windows. It runs `git pull --ff-only` on a clean tree, unless you give `-NoPull`. It makes junctions for directories and hard links for files, so it needs no administrator rights. It moves a changed file that it does not manage to `<name>.bak-<timestamp>`, and skips a skill directory that another installer owns.
- `scripts/setup-gpg-signing.sh` writes the Git identity to `~/.gitconfig.local`, authenticates the GitHub CLI when necessary, uploads the public key, and verifies it with a temporary signed commit. On macOS, it configures `pinentry-mac`. On Linux, it selects an installed pinentry program. It disables GPG agent and Keychain passphrase caching. Git has no absolute `gpg.program`, so each environment finds its own `gpg`. The input `q` stops the script at each prompt.
- `scripts/cron.sh` writes `userconfig/cron/crontab` into the user crontab between `# BEGIN dotfiles cron` and `# END dotfiles cron`, and keeps all other entries. The block sets `DOTFILES_DIR` and `DOTFILES_LOG_DIR` (`~/.local/state/dotfiles`), and jobs append output to `cron.log` there.
- `userconfig/cron/clean-tmp-codebases.sh` runs at 10:00 and 16:00. It removes each clone or worktree in `~/d/.tmp-codebases` whose top directory is older than 3 days, then the empty parent directories. It removes worktrees with `git worktree remove --force`, and keeps a locked worktree.
- `scripts/docker-test.sh shell` runs the setup in the container and then opens an interactive Zsh shell.
- Zsh writes the non-empty `GITHUB_USERNAME` and `GITHUB_EMAIL` values from `~/.secrets` to `~/.gitconfig.local` as the Git `user.name` and `user.email`. `GITHUB_USERNAME` is also the GitHub Packages user name.

## Agent Configuration

- The Stow script and the agent-only scripts make compatibility links: `~/.claude/rules`, `~/.claude/skills`, `~/.claude/agents`, and `~/.claude/CLAUDE.md` point to `.agents`, and `~/.codex/agents` points to `.agents/agents`. Claude does not read `.agents` directly.
- Setup does not download the skills in `skills-lock.json`, because they are tracked.
- To add or update a third-party skill, run `bun x skills add <source> -a codex -a claude-code` or `bun x skills update` at the repository root. Then commit `.agents/skills`, `.claude/skills`, and `skills-lock.json`.
- `./scripts/verify-agents.sh` fails if a tracked skill is not in `skills-lock.json` or `skills/`, or if a link is missing.
- A skill that reads `~/.agents/references` or `~/.agents/agents` does not work after an install with `npx skills`. If you add this dependency to a skill, add the skill to the list in the "Getting skills" section of `README.md`.

## Build, Test, and Development Commands

There is no compilation step. Validate changes from the repository root:

- `./scripts/stow.sh`: prepare the home-directory secrets file, link the `shell`, `git`, and `local` packages, and Stow `.agents` contents into `$HOME/.agents`.
- `stow -n -t "$HOME" shell git && stow -n -t "$HOME/.agents" .agents && stow -n --ignore='\.example$' --ignore='^\.secrets$' -d userconfig -t "$HOME" local`: preview links and detect conflicts without changing files.
- `./scripts/verify-agents.sh`: confirm the canonical agent layout and custom-skill links are valid.
- `./scripts/docker-test.sh`: run setup and validation in a clean Linux container.

## Coding Style & Naming Conventions

Shell scripts use Bash, two-space indentation, quoted variable expansions, and `set -euo pipefail`. Prefer small functions with descriptive `snake_case` names and uppercase names for constants. Keep dotfile syntax native to its tool. Name documentation with lowercase kebab-case, and reserve `.example` for secret templates.

## Testing Guidelines

Every change should pass agent verification. For shell changes, also run `zsh -i -c 'echo ok'`. For link-layout changes, run the Stow dry run and inspect its output for conflicts. New rules can be added directly under `.agents/rules` without registering their filenames in the verification script.

## Commit & Pull Request Guidelines

Follow the `commit-message-format` skill for commit subjects. Keep commits focused. Pull requests should explain the affected package, list validation commands run, and call out new external dependencies or manual setup. Include screenshots only for changes with visible UI impact.

## Security & Configuration

Never commit real credentials or populated `.secrets` files. Tracked configuration such as `.npmrc` must reference environment variables rather than contain tokens. Update `.secrets.example` with empty placeholders and check that no secret or machine-specific value is tracked before you configure a remote or publish.
