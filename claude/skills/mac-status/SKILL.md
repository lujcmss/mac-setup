---
name: mac-status
description: Read-only health check of this Mac's dev setup — git identity, GitHub SSH and gh auth, MacSetup symlink drift and unpushed commits, Homebrew outdated packages, LaunchAgent services, disk. Use when the user asks to check their git connection, whether the Mac is set up right, or for a general status or health check.
---

# Mac status

Run every check below, then report one line per area with ✓ or ✗ and the
fix for anything wrong. This skill changes nothing; fixes go through
`/sync-setup` or an explicit request.

1. Git identity and GitHub
   ```bash
   git config --show-origin --get user.name; git config --global user.email
   ssh -T git@github.com -o BatchMode=yes -o ConnectTimeout=10 2>&1
   gh auth status 2>&1
   ```
2. MacSetup drift and publish state
   ```bash
   ~/MacSetup/scripts/link-dotfiles.sh --check
   ~/MacSetup/scripts/link-claude.sh --check
   git -C ~/MacSetup status --short --branch
   git -C ~/MacSetup log --oneline origin/main..main
   ```
   Any line that is not `ok` is a problem. `PLAIN` is drift: a managed path
   became a real file. `STALE` and `MISSING` are links that point elsewhere
   or are gone, which re-running the script without `--check` repairs. Drift
   and uncommitted or unpushed changes need `/sync-setup`.
3. Homebrew (list only; never upgrade from here)
   ```bash
   brew outdated
   ```
4. Services
   ```bash
   launchctl list | grep com.lujcmss
   ```
   Column 1 is the PID (`-` means not running), column 2 the last exit code.
5. Disk
   ```bash
   df -h / | tail -1
   ```
