#!/usr/bin/env bash
# install.sh — Cross-platform one-line installer for prometheus (prom)
# Supports macOS, Linux, and Windows (Git Bash / MSYS2 / WSL)

set -euo pipefail

REPO_OWNER="${PROMETHEUS_REPO_OWNER:-YOUR_USERNAME}"
REPO_NAME="${PROMETHEUS_REPO_NAME:-prometheus}"
REPO_BRANCH="${PROMETHEUS_REPO_BRANCH:-main}"
REPO_RAW="https://raw.githubusercontent.com/${REPO_OWNER}/${REPO_NAME}/${REPO_BRANCH}/prometheus"

INSTALL_DIR="${PROMETHEUS_INSTALL_DIR:-$HOME/.local/bin}"
BIN_PATH="$INSTALL_DIR/prometheus"
ALIAS_PATH="$INSTALL_DIR/prom"

printf 'Installing prometheus (shorthand: prom)...\n'

# 1. Check required system utilities
for cmd in curl tar awk sed; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    printf 'Error: Required utility "%s" is not installed.\n' "$cmd" >&2
    exit 1
  fi
done

# 2. Download the prometheus executable
mkdir -p "$INSTALL_DIR"
TMP_BIN="${BIN_PATH}.tmp.$$"

if ! curl -fsSL "$REPO_RAW" -o "$TMP_BIN"; then
  rm -f "$TMP_BIN"
  printf 'Error: Failed to download prometheus from %s\n' "$REPO_RAW" >&2
  exit 1
fi

chmod +x "$TMP_BIN"
mv "$TMP_BIN" "$BIN_PATH"

# 3. Create the 'prom' shorthand symlink (fallback to copy on restricted Windows filesystems)
rm -f "$ALIAS_PATH"
if ! ln -s "$BIN_PATH" "$ALIAS_PATH" 2>/dev/null; then
  cp "$BIN_PATH" "$ALIAS_PATH"
  chmod +x "$ALIAS_PATH"
fi

# 4. Ensure INSTALL_DIR is on PATH
add_to_path() {
  profile_file="$1"
  if [ -f "$profile_file" ]; then
    if ! grep -Fq "$INSTALL_DIR" "$profile_file" 2>/dev/null; then
      printf '\n# Added by prometheus installer\nexport PATH="%s:$PATH"\n' "$INSTALL_DIR" >> "$profile_file"
      printf ' -> Added %s to PATH in %s\n' "$INSTALL_DIR" "$profile_file"
    fi
    return 0
  fi
  return 1
}

case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    UPDATED_PROFILE=0
    case "$(uname -s)" in
      Darwin)
        # macOS defaults to zsh, fallback to bash_profile
        add_to_path "$HOME/.zshrc" && UPDATED_PROFILE=1 || true
        [ "$UPDATED_PROFILE" -eq 0 ] && add_to_path "$HOME/.bash_profile" && UPDATED_PROFILE=1 || true
        ;;
      MINGW*|MSYS*|CYGWIN*)
        # Windows Git Bash / MSYS2
        add_to_path "$HOME/.bashrc" && UPDATED_PROFILE=1 || true
        [ "$UPDATED_PROFILE" -eq 0 ] && add_to_path "$HOME/.bash_profile" && UPDATED_PROFILE=1 || true
        ;;
      *)
        # Linux / BSD / WSL
        add_to_path "$HOME/.bashrc" && UPDATED_PROFILE=1 || true
        [ "$UPDATED_PROFILE" -eq 0 ] && add_to_path "$HOME/.zshrc" && UPDATED_PROFILE=1 || true
        [ "$UPDATED_PROFILE" -eq 0 ] && add_to_path "$HOME/.profile" && UPDATED_PROFILE=1 || true
        ;;
    esac

    if [ "$UPDATED_PROFILE" -eq 0 ]; then
      printf '\nNote: %s is not in your PATH.\n' "$INSTALL_DIR"
      printf 'Add this line to your shell config:\n  export PATH="%s:$PATH"\n' "$INSTALL_DIR"
    fi
    ;;
esac

printf '\nSuccess! prometheus is installed at %s (alias: prom).\n' "$BIN_PATH"
printf 'Restart your terminal (or run: export PATH="%s:$PATH") and test with:\n' "$INSTALL_DIR"
printf '  prom --help\n'#!/usr/bin/env bash
# install.sh — Cross-platform one-line installer for prometheus (prom)
# Supports macOS, Linux, and Windows (Git Bash / MSYS2 / WSL)

set -euo pipefail

REPO_OWNER="${PROMETHEUS_REPO_OWNER:-YOUR_USERNAME}"
REPO_NAME="${PROMETHEUS_REPO_NAME:-prometheus}"
REPO_BRANCH="${PROMETHEUS_REPO_BRANCH:-main}"
REPO_RAW="https://raw.githubusercontent.com/${REPO_OWNER}/${REPO_NAME}/${REPO_BRANCH}/prometheus"

INSTALL_DIR="${PROMETHEUS_INSTALL_DIR:-$HOME/.local/bin}"
BIN_PATH="$INSTALL_DIR/prometheus"
ALIAS_PATH="$INSTALL_DIR/prom"

printf 'Installing prometheus (shorthand: prom)...\n'

# 1. Check required system utilities
for cmd in curl tar awk sed; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    printf 'Error: Required utility "%s" is not installed.\n' "$cmd" >&2
    exit 1
  fi
done

# 2. Download the prometheus executable
mkdir -p "$INSTALL_DIR"
TMP_BIN="${BIN_PATH}.tmp.$$"

if ! curl -fsSL "$REPO_RAW" -o "$TMP_BIN"; then
  rm -f "$TMP_BIN"
  printf 'Error: Failed to download prometheus from %s\n' "$REPO_RAW" >&2
  exit 1
fi

chmod +x "$TMP_BIN"
mv "$TMP_BIN" "$BIN_PATH"

# 3. Create the 'prom' shorthand symlink (fallback to copy on restricted Windows filesystems)
rm -f "$ALIAS_PATH"
if ! ln -s "$BIN_PATH" "$ALIAS_PATH" 2>/dev/null; then
  cp "$BIN_PATH" "$ALIAS_PATH"
  chmod +x "$ALIAS_PATH"
fi

# 4. Ensure INSTALL_DIR is on PATH
add_to_path() {
  profile_file="$1"
  if [ -f "$profile_file" ]; then
    if ! grep -Fq "$INSTALL_DIR" "$profile_file" 2>/dev/null; then
      printf '\n# Added by prometheus installer\nexport PATH="%s:$PATH"\n' "$INSTALL_DIR" >> "$profile_file"
      printf ' -> Added %s to PATH in %s\n' "$INSTALL_DIR" "$profile_file"
    fi
    return 0
  fi
  return 1
}

case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    UPDATED_PROFILE=0
    case "$(uname -s)" in
      Darwin)
        # macOS defaults to zsh, fallback to bash_profile
        add_to_path "$HOME/.zshrc" && UPDATED_PROFILE=1 || true
        [ "$UPDATED_PROFILE" -eq 0 ] && add_to_path "$HOME/.bash_profile" && UPDATED_PROFILE=1 || true
        ;;
      MINGW*|MSYS*|CYGWIN*)
        # Windows Git Bash / MSYS2
        add_to_path "$HOME/.bashrc" && UPDATED_PROFILE=1 || true
        [ "$UPDATED_PROFILE" -eq 0 ] && add_to_path "$HOME/.bash_profile" && UPDATED_PROFILE=1 || true
        ;;
      *)
        # Linux / BSD / WSL
        add_to_path "$HOME/.bashrc" && UPDATED_PROFILE=1 || true
        [ "$UPDATED_PROFILE" -eq 0 ] && add_to_path "$HOME/.zshrc" && UPDATED_PROFILE=1 || true
        [ "$UPDATED_PROFILE" -eq 0 ] && add_to_path "$HOME/.profile" && UPDATED_PROFILE=1 || true
        ;;
    esac

    if [ "$UPDATED_PROFILE" -eq 0 ]; then
      printf '\nNote: %s is not in your PATH.\n' "$INSTALL_DIR"
      printf 'Add this line to your shell config:\n  export PATH="%s:$PATH"\n' "$INSTALL_DIR"
    fi
    ;;
esac

printf '\nSuccess! prometheus is installed at %s (alias: prom).\n' "$BIN_PATH"
printf 'Restart your terminal (or run: export PATH="%s:$PATH") and test with:\n' "$INSTALL_DIR"
printf '  prom --help\n'
