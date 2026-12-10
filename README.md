# prometheus (prom)

Zero-dependency, harness-agnostic agent skill manager and updater. Pulls vetted `SKILL.md` bundles directly from GitHub into `.agents/skills/` and symlinks `.claude/skills/`, `.cursor/skills/`, and `.github/skills/` to them—with no Node.js, Python, or npm required.

## Features

- **Harness-Agnostic:** Installs once to `.agents/skills/` and creates relative symlinks for Claude Code, Cursor, and GitHub Copilot.
- **12-Hour Supply-Chain Quarantine:** Only installs commits at least 12 hours old (`PROMETHEUS_MIN_AGE=43200`) to protect against compromised upstream repositories or malicious pushes.
- **Repo-Driven Manifest:** Reads `./prometheus.manifest` in your project root (creating a starter file automatically if missing).
- **Zero Dependencies:** Uses standard POSIX shell utilities (`curl`, `tar`, `awk`, `sed`).

## Installation

**macOS / Linux / Windows (Git Bash / WSL):**

    curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/prometheus/main/install.sh | bash

**Windows (PowerShell):**

    irm https://raw.githubusercontent.com/YOUR_USERNAME/prometheus/main/install.ps1 | iex

This installs both `prometheus` and the shorthand alias `prom`.

## Usage

Run `prom` inside any repository:

    # Install all skills listed in ./prometheus.manifest (bypasses sync cooldown)
    prom install

    # Add a skill from GitHub to ./prometheus.manifest and install it
    prom add anthropics/skills@frontend-design
    prom add vercel-labs/agent-skills@web-design-guidelines

    # Remove a skill from ./prometheus.manifest
    prom remove anthropics/skills@frontend-design

    # List tracked skills
    prom list

    # Sync skills (skips if checked within the last hour)
    prom

    # Bypass the 12-hour quarantine for brand-new commits
    prom install --allow-fresh

    # Update the prom / prometheus CLI itself
    prom self-update

    # View all commands and environment variables
    prom --help

## Manifest Format (`prometheus.manifest`)

Commit `prometheus.manifest` to your repository so anyone cloning the project can run `prom install`:

    # Full repo (installs root SKILL.md or all folders under skills/)
    owner/repo

    # Specific skill folder inside a multi-skill repository
    owner/repo@skill-name

    # Pin to a specific branch (defaults to main)
    owner/repo:branch@skill-name

## Recommended `.gitignore`

Keep `prometheus.manifest` tracked in Git, and ignore the installed skill folders if you prefer clean diffs:

    .agents/skills/
    .claude/skills/
    .cursor/skills/
    .github/skills/

## Automatic Agent Hook (`AGENTS.md` / `CLAUDE.md`)

Add this instruction to your global or project `AGENTS.md` so your agents keep skills updated automatically:

    ## Skill Maintenance
    Before invoking any skill, run `prom --quiet` to ensure local skills match `./prometheus.manifest`.
