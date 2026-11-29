# Instructions for Claude Code

The image for vibe-code-haven, the Linux x86 worker container in Vibe Code Haven (PlanHaven project
"Vibe Code Haven", Setup guides 2 and 3). The design lives there; this repo is its files.

- **Public repo** (decided 29 Nov 2026): github.com/dannyelson82/vibe-code-haven. GitHub Actions
  (`.github/workflows/image.yml`) builds ghcr.io/dannyelson82/vibe-code-haven on every push to main and
  every Monday. Changes go through a branch and a pull request.
- No secrets, tokens, passwords, real IPs, tailnet names or personal details in tracked files. Real
  values go in the gitignored `LOCAL_NOTES.md`. Passwords (TTYD_PASSWORD) come from the Unraid template.
- Commits are signed, author email `186242125+dannyelson82@users.noreply.github.com`, conventional
  commit messages.
- Run `scripts/check.sh` before committing.
- The container must stay boxed in: no Docker socket, no `--privileged`, no host paths beyond its own
  shares, no port mappings (Tailscale only). Claude runs as `claude`, never root.
