# Dotfiles

One chezmoi setup for macOS and Linux. Zsh with Prezto and Powerlevel10k, Neovim with LazyVim, and tmux are shared across profiles. Pixi manages the development tools.

## Install

Run from this checkout with Git, curl, Bash and Zsh available.

```bash
cd ~/dotfiles
./install.sh
```

Use **↑/↓** to move, **Enter** to select, and **Esc** to cancel. Choose **macos** or **linux**, answer the platform-specific menu, then select **alacritty** or **wezterm**. AWS account and profile details use text prompts.

| Profile | Included |
| --- | --- |
| macOS | AeroSpace, SketchyBar Island, Raycast extensions and VS Code styling. AeroSpace opens the selected terminal with Cmd+Enter and starts JankyBorders with Catppuccin Macchiato colors. |
| Linux local | Hyprland, Waybar with Mechabar, and Rofi. The selected terminal is used by Hyprland and Mechabar's terminal-based menus. |
| Linux AWS | CodeArtifact token refresh, Atlas and M3 shell shortcuts, and software OpenGL rendering. The installer prompts for the AWS SSO session, CLI profile and CodeArtifact account IDs. |
| Linux WSL | Shell tools and tmux with Windows clipboard integration via `clip.exe`. Terminal config is written inside WSL. For a Windows-native terminal, use the generated config as a starting point and adapt its shell and paths on Windows. |

The installer bootstraps chezmoi if needed, stores choices in the local chezmoi config, and applies the selected profile. It backs up files and symlinks it replaces to `~/.dotfiles-backup/`.

For unattended setup, supply each applicable answer.

```bash
./install.sh --promptChoice 'platform=macos,terminal=wezterm' \
  --promptBool 'install Java and Maven=false'

./install.sh --promptChoice 'platform=linux,linux profile=wsl,terminal=alacritty'
```

For AWS, also pass `--promptString 'aws sso session=SESSION,aws profile=PROFILE,m3dsa owner account=ID,m3msa owner account=ID'` or answer interactively. The AWS profile requires a configured AWS CLI and SSO session.

## Desktop dependencies

Install the selected terminal app and the desktop apps you use through your system package manager. Alacritty uses JetBrainsMono Nerd Font on macOS and FiraMono Nerd Font on Linux. On macOS, the AeroSpace borders require JankyBorders. [JankyBorders installation](https://github.com/FelixKratz/JankyBorders#install)

SketchyBar Island uses Catppuccin Macchiato blue in dark mode and Catppuccin Latte in light mode. Install SketchyBar, Hack Nerd Font, and `media-control` for the media island. Chezmoi builds the Swift helpers using Xcode Command Line Tools. Run `sketchybar --reload` after applying updates. The Wi-Fi and calendar popups may prompt for macOS permissions. [SketchyBar Island](https://github.com/garamnohhh/sketchybar-island)

Linux local installs Mechabar with Catppuccin Mocha and a system tray on fresh Waybar setups. Install GoogleSansCode Nerd Font for Mechabar's icons and typography. On Arch Linux, the updates widget uses `checkupdates` from `pacman-contrib`. Chezmoi preserves existing Waybar setups and lets you edit the installed Mechabar layout and stylesheet at `~/.config/waybar/config.jsonc` and `~/.config/waybar/style.css`. The previous layouts are in `linux/waybar/`. [Mechabar](https://github.com/sejjy/mechabar)

Install Hyprland, Waybar, Rofi, fontconfig and Pyprland for the desktop and scratchpad. Check `~/.config/hypr/UserConfigs/Monitors.conf` against your hardware.

## Shell, tmux and Java

- Restart the terminal or run `exec zsh`. Set `NO_TMUX=1` to open a shell without the tmux session picker.
- tmux uses **Ctrl+a** as its prefix. Press `prefix + I` once to install the remaining TPM plugins. Use `prefix + w` for windows, `prefix + s` for sessions, `prefix + h/j/k/l` to navigate panes, and `prefix + |` or `prefix + -` to split.
- Java includes OpenJDK 17, 21 and 25, Maven, and Neovim's Java language server configuration. Java is enabled on Linux and defaults off on macOS.

## Update or switch profiles

Use `chezmoi diff` to review pending changes and `chezmoi apply` to apply them. Run `./install.sh --prompt` to choose again. When switching profiles or terminals, chezmoi leaves previously installed configuration files in place. Remove any obsolete files manually if desired.

The installer reads from `chezmoi_config/`. The original `mac/`, `linux/`, `nvim/`, `zsh/` and `code/` directories remain available for reference and existing symlinks.
