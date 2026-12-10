# prometheus (prom)

Zero-dependency, harness-agnostic agent skill manager and updater. Pulls vetted `SKILL.md` bundles directly from GitHub into `.agents/skills/`, tracks resolved versions and commit SHAs in `prometheus.lock`, and symlinks `.claude/skills/`, `.cursor/skills/`, and `.github/skills/` to them—with no Node.js, Python, or npm required.

## Features

- **Harness-Agnostic:** Installs once to `.agents/skills/` and creates relative symlinks for Claude Code, Cursor, and GitHub Copilot.
- **12-Hour Supply-Chain Quarantine:** Only installs tags or commits at least 12 hours old (`PROMETHEUS_MIN_AGE=43200`) to protect against compromised upstream repositories or malicious pushes.
- **Deterministic Lockfile (`prometheus.lock`):** Tracks resolved GitHub release tags, `SKILL.md` frontmatter versions, and commit SHAs so `prom install` is reproducible and unchanged skills are never re-downloaded.
- **Zero Dependencies:** Uses standard POSIX shell utilities (`curl`, `tar`, `awk`, `sed`).

## Installation

**macOS / Linux / Windows (Git Bash / WSL):**

    curl -fsSL https://raw.githubusercontent.com/The-Code-Monkey/prometheus/main/install.sh | bash

**Windows (PowerShell):**

    irm https://raw.githubusercontent.com/The-Code-Monkey/prometheus/main/install.ps1 | iex

This installs both `prometheus` and the shorthand alias `prom`.

## Usage

Run `prom` inside any repository:

    # Install exact versions recorded in ./prometheus.lock (or resolve from manifest if unlocked)
    prom install

    # Check upstream for newer vetted versions and update ./prometheus.lock
    prom update

    # Add a skill from GitHub to ./prometheus.manifest and install it
    prom add DietrichGebert/ponytail@ponytail
    prom add JuliusBrussee/caveman@caveman

    # Pin a skill to a specific release tag or commit SHA
    prom add DietrichGebert/ponytail@ponytail#v1.2.0

    # Remove a skill from ./prometheus.manifest and ./prometheus.lock
    prom remove JuliusBrussee/caveman@caveman

    # List tracked skills alongside their locked versions and commit SHAs
    prom list

    # Sync skills (skips if checked within the last hour; skips downloads if lockfile SHA matches)
    prom

    # Bypass the 12-hour quarantine for brand-new commits
    prom update --allow-fresh

    # Update the prom / prometheus CLI itself
    prom self-update

    # View all commands and environment variables
    prom --help

## Manifest Format (`prometheus.manifest`)

Commit both `prometheus.manifest` and `prometheus.lock` to your repository so teammates and CI get identical skill versions when running `prom install`:

    # Full repo (installs root SKILL.md or all folders under skills/)
    owner/repo

    # Specific skill folder inside a multi-skill repository
    owner/repo@skill-name

    # Pin to a specific release tag or commit SHA
    owner/repo@skill-name#v1.2.0

    # Track a specific branch (defaults to main)
    owner/repo:branch@skill-name

## Recommended `.gitignore`

Keep `prometheus.manifest` and `prometheus.lock` tracked in Git, and ignore the installed skill folders if you prefer clean diffs:

    .agents/skills/
    .claude/skills/
    .cursor/skills/
    .github/skills/

## Automatic Agent Hook (`AGENTS.md` / `CLAUDE.md`)

Add this instruction to your global or project `AGENTS.md` so your agents keep skills updated automatically:

    ## Skill Maintenance
    Before invoking any skill, run `prom --quiet` to ensure local skills match `./prometheus.manifest`.
