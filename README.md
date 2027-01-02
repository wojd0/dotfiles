# dotfiles

Public-safe dotfiles managed with GNU Stow, plus a portable agent configuration: rules, skills, and sub-agents for Claude Code, Codex, and other agents.

## Getting skills

Use the [`skills`](https://github.com/vercel-labs/skills) CLI to install single skills without a clone. Node.js is necessary.

1. Show the available skills:

   ```bash
   npx skills add wojd0/dotfiles --list
   ```

2. Install the skills that you select, for all your projects:

   ```bash
   npx skills add wojd0/dotfiles --global --skill commit-message-format --skill coding-principles
   ```

3. To get newer versions later, run:

   ```bash
   npx skills update --global
   ```

Add `--agent claude-code` or `--agent codex` to install for one agent only.

NOTE: These skills read shared files from `~/.agents/references` or `~/.agents/agents`: `ci-checks`, `code-triage`, `review-pr`, `split-to-prs`, `make-spec`, `refresh-spec`, and `implementation-loop`. The `skills` CLI does not install these files. To use these skills, use the [full configuration](#full-configuration). The `dotfiles-setup` skill runs the scripts of this repository, so it also needs the full configuration.

## Full configuration

Use this setup on macOS or Linux.

1. Clone the repository:

   ```bash
   git clone https://github.com/wojd0/dotfiles.git ~/dotfiles
   ```

2. Run the install script:

   ```bash
   ~/dotfiles/install.sh
   ```

3. Fill in the values in `~/.secrets`.
4. Start a new shell.

The setup script does these steps:

- It installs GNU Stow, Bun, pnpm, pre-commit, the GitHub CLI, GnuPG, `fzf`, `jq`, Oh My Zsh, and the Oh My Zsh plugins. It uses Homebrew or APT. If it finds no package manager, it installs Homebrew.
- It links the Zsh startup files, the global Git configuration, and the `.npmrc` file into your home directory.
- It links `~/.agents` to the repository, links the rules, skills, sub-agents, and `CLAUDE.md` into `~/.claude`, links the sub-agents and `AGENTS.md` into `~/.codex`, links `copilot-instructions.md` into `~/.copilot`, and links the rules, skills, and `AGENTS.md` into `~/.gemini/config`.
- It creates `~/.secrets` from a template if the file is missing. Zsh reads this file at startup.
- It adds the cron jobs to your user crontab, and creates `~/d/.tmp-codebases` for temporary clones.

CAUTION: Make sure that you agree with the global agent rules in [`.agents/rules`](.agents/rules) and [`.agents/AGENTS.md`](.agents/AGENTS.md). They apply to all your agent sessions.

### GPG commit signing

```bash
~/dotfiles/gpg-signing.sh
```

Run the script on the host, not in a dev container. The menu can create, register, remove, or configure a signing key. You can create a key without a passphrase. For a key with a passphrase, each signing operation asks for it again, because the setup turns off passphrase caching.

### Git identity for each remote

```bash
~/dotfiles/scripts/git-identity.sh add work you@company.com --match github.com/CompanyOrg
~/dotfiles/scripts/git-identity.sh check
```

A repository whose remote starts with the `--match` prefix commits with that email. All other repositories use the default identity from `~/.gitconfig.local`. Use `list` and `remove <name>` to manage identities. Add `--signing-key <key>` to sign with a different key.

## Contributing

Refer to [`AGENTS.md`](AGENTS.md) for the repository layout, the script details, and the validation commands.
