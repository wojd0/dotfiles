---
name: dotfiles-setup
description: Set up and maintain the dotfiles on a machine with the scripts of the dotfiles repository. Use when you set up a new machine, link dotfiles or agent configuration, set a Git identity or commit email for a remote, change GPG signing, install cron jobs, or fix a wrong commit author.
---

# Dotfiles setup

Use the scripts of the dotfiles repository for each machine task. Do not edit files in `$HOME` by hand. Do not copy the script steps into other files.

## Find the repository

1. Use `~/dotfiles`. If it does not exist, run `git -C ~/.agents rev-parse --show-toplevel`.
2. Run `git fetch --prune origin` in the repository. If the working tree is clean, run `git pull --ff-only`.
3. Read `AGENTS.md` in the repository for the script details.

If you cannot find the repository, tell the user and stop.

## Select the task

| The user wants | Run from the repository root |
| --- | --- |
| Install packages | `./scripts/install.sh` |
| Link dotfiles, skills, and agent configuration | `./scripts/stow.sh` |
| Install the cron jobs | `./scripts/cron.sh` |
| Check the agent layout and skill links | `./scripts/verify-agents.sh` |
| Test the setup in a clean container | `./scripts/docker-test.sh` |
| Use a Git identity for a remote | `./scripts/git-identity.sh` (see below) |
| Create, add, remove, or configure a GPG key | `./gpg-signing.sh` (see below) |

For a new machine, run `install.sh`, then `stow.sh`, then `cron.sh`, then `verify-agents.sh`. Run each script again safely. Report a failed script with its output. Do not skip it.

## Git identity

The default identity is in `~/.gitconfig.local`. A remote prefix can select a different email. The one GPG key signs for all emails, if the key has a user ID for each email.

1. Read the remote: `git remote get-url origin`. Take the host and the owner, for example `github.com/Owner`.
2. Run `./scripts/git-identity.sh list`. If a prefix already covers the remote, stop. The identity applies.
3. If no prefix covers the remote, ask the user for the email and a short name for the identity. Do not guess the email.
4. Run `./scripts/git-identity.sh add <name> <email> --match <host/owner>`.
5. Run `./scripts/git-identity.sh check <directory>` and confirm that the repository shows the new email and that no repository sets `user.email` itself.
6. If the email has no user ID on the GPG key, tell the user. The signature then shows as unverified on the Git host. Add the user ID and upload the key again.

If a commit has the wrong author, run `check`. Fix the cause with `add` or `remove`. Never set `user.email`, `user.name`, or `user.signingkey` in a repository, and never pass them with `git -c`.

## GPG signing

`./gpg-signing.sh` is interactive and needs a terminal and a passphrase. You cannot run it. Ask the user to run it in their own terminal on the host, not in a dev container. Then check the result with `git config user.signingkey`, `gpg --list-secret-keys --keyid-format long`, and the `gh api user/gpg_keys` list.

If GitHub shows "Upload your public signing GPG key", the commit key is not on the account. Compare the key ID in the message with the keys in the two lists above. A key that the user removed cannot verify old commits. Re-sign the commits with the current key.

## Rules

- Do not commit the gitignored files `.secrets`, `.gitconfig.local`, `.gitconfig.identities`, and `.gitconfig.identity.*`. Do not read `~/.secrets`.
- Run a force push, a hard reset, or a history rewrite only when the user asks for it.
- For a change to the dotfiles repository, use the `contribute` and `commit-message-format` skills.
- For agent configuration in a project repository, use the `project-setup` skill.
