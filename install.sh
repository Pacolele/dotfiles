#!/usr/bin/env bash
# Bootstrap: install chezmoi, back up existing configs, apply this repo.
# Safe to re-run. Day-to-day use is plain `chezmoi` (see README).
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR=""
chezmoi_cmd() { chezmoi --source "$DOTFILES_DIR" "$@"; }
platform="$(uname -s)"
export PATH="$HOME/.local/bin:$HOME/.pixi/bin:$PATH"

echo "Dotfiles installer (chezmoi)"
echo "Repo:   $DOTFILES_DIR"
echo ""

if [[ "$platform" == Darwin && -x /opt/homebrew/bin/brew ]]; then
  export PATH="$PATH:/opt/homebrew/bin"
fi

if ! command -v chezmoi >/dev/null 2>&1; then
  if [[ "$platform" == Darwin ]] && command -v brew >/dev/null 2>&1; then
    brew install chezmoi
  else
    echo "Installing chezmoi to ~/.local/bin..."
    installer="$(curl -fsSL https://get.chezmoi.io)"
    sh -c "$installer" -- -b "$HOME/.local/bin"
  fi
fi

choose() {
  local title="$1" preferred="$2"
  shift 2
  local options=("$@") selected=0 index key option
  local heading=$'\033[1m' highlight=$'\033[7m' hint="" reset=$'\033[0m'
  if [[ -z "${NO_COLOR:-}" ]]; then
    case "${TERM:-}" in
      *256color*|xterm*|wezterm*)
        heading=$'\033[1;38;5;117m'
        highlight=$'\033[1;38;5;235;48;5;117m'
        hint=$'\033[38;5;249m'
        ;;
    esac
  fi
  for index in "${!options[@]}"; do
    option="${options[index]}"
    if [[ "${option%%|*}" == "$preferred" ]]; then
      selected="$index"
      break
    fi
  done

  printf '\n  %s%s%s\n  %s↑/↓ Move   Enter Select   Esc Cancel%s\n\n' \
    "$heading" "$title" "$reset" "$hint" "$reset" >&2
  while :; do
    for index in "${!options[@]}"; do
      option="${options[index]}"
      if [[ "$index" == "$selected" ]]; then
        printf '\033[K  %s ▸ %-14s %s\n' \
          "$highlight" "${option#*|}" "$reset" >&2
      else
        printf '\033[K    %s\n' "${option#*|}" >&2
      fi
    done

    IFS= read -rsn 1 key || return 1
    case "$key" in
      "")
        option="${options[selected]}"
        printf '%s\n' "${option%%|*}"
        return
        ;;
      $'\e')
        if ! IFS= read -rsn 2 -t 1 key; then
          printf '\nSetup canceled.\n' >&2
          return 1
        fi
        case "$key" in
          '[A'|'OA') selected=$(( (selected + $# - 1) % $# )) ;;
          '[B'|'OB') selected=$(( (selected + 1) % $# )) ;;
        esac
        ;;
    esac
    printf '\033[%dA' "$#" >&2
  done
}

if [[ $# == 1 && "$1" == --prompt ]]; then
  shift
fi

# Explicit chezmoi arguments still support unattended installation.
if [[ $# == 0 && -t 0 && -t 2 ]]; then
  defaults="$(chezmoi_cmd execute-template '{{ get . "platform" }}|{{ get . "linuxProfile" }}|{{ get . "terminal" }}|{{ get . "java" }}')"
  IFS='|' read -r saved_platform saved_profile saved_terminal saved_java <<< "$defaults"
  host_platform=linux
  if [[ "$platform" == Darwin ]]; then
    host_platform=macos
  fi
  selected_platform="$(choose 'Operating system' "${saved_platform:-$host_platform}" 'macos|macOS' 'linux|Linux')"
  selected_profile=""
  java=""
  if [[ "$selected_platform" == linux ]]; then
    default_profile=local
    kernel_release="$(uname -r | tr '[:upper:]' '[:lower:]')"
    if [[ "$kernel_release" == *microsoft* || "$kernel_release" == *wsl* ]]; then
      default_profile=wsl
    fi
    selected_profile="$(choose 'Linux profile' "${saved_profile:-$default_profile}" 'local|Local desktop' 'aws|AWS machine' 'wsl|Windows WSL')"
  else
    java="$(choose 'Java and Maven' "${saved_java:-false}" 'false|Skip Java' 'true|Install Java')"
  fi
  selected_terminal="$(choose 'Terminal' "${saved_terminal:-alacritty}" 'alacritty|Alacritty' 'wezterm|WezTerm')"
  DOTFILES_INSTALL_PLATFORM="$selected_platform" \
  DOTFILES_INSTALL_LINUX_PROFILE="$selected_profile" \
  DOTFILES_INSTALL_TERMINAL="$selected_terminal" \
  DOTFILES_INSTALL_JAVA="$java" \
    chezmoi_cmd init
else
  chezmoi_cmd init "$@"
fi

backup() {
  local rel="$1"
  if [[ -z "$BACKUP_DIR" ]]; then
    mkdir -p "$HOME/.dotfiles-backup"
    BACKUP_DIR="$(mktemp -d "$HOME/.dotfiles-backup/$(date +%Y%m%d_%H%M%S).XXXXXX")"
    echo "Backing up existing files to $BACKUP_DIR"
  fi
  mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
  cp -pP "$HOME/$rel" "$BACKUP_DIR/$rel"
}

# Capture status first so a failed template or external download stops the install.
changes="$(chezmoi_cmd status --include dirs,files,symlinks --path-style relative --color=false)"
while IFS= read -r line; do
  [[ -n "${line:1:1}" && "${line:1:1}" != " " ]] || continue
  rel="${line:3}"
  # A backed-up directory link already preserves access to its original contents.
  parent="$(dirname "$rel")"
  while [[ "$parent" != "." && ! -L "$HOME/$parent" ]]; do
    parent="$(dirname "$parent")"
  done
  if [[ "$parent" == "." && ( -L "$HOME/$rel" || -f "$HOME/$rel" ) ]]; then
    backup "$rel"
  fi
done <<< "$changes"

if [[ -t 0 && -t 1 ]]; then
  printf '\nIf chezmoi asks about a conflict, type a shortcut and press Enter.\n'
  printf '  (a) Overwrite all   (o) Overwrite   (d) Diff\n'
  printf '  (s) Skip            (S) Skip all conflicts   (q) Quit\n\n'
  chezmoi_cmd apply --no-tty --no-pager
else
  chezmoi_cmd apply
fi

echo ""
if [[ -x /usr/bin/zsh ]]; then
  echo "Done. Restart your terminal or run: exec /usr/bin/zsh"
elif [[ -x /bin/zsh ]]; then
  echo "Done. Restart your terminal or run: exec /bin/zsh"
else
  echo "Done. Restart your terminal."
fi
echo "Tmux plugins: open tmux and press prefix + I"
