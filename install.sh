#!/usr/bin/env bash
set -euo pipefail
umask 077

base_url=https://raw.githubusercontent.com/Seba-T/slurm-utils/main
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT

# Download everything before changing an existing installation.
curl -sfL "$base_url/slurm-utils" -o "$stage/slurm-utils"
curl -sfL "$base_url/config.example.sh" -o "$stage/config.example.sh"
curl -sfL "$base_url/completions/_slurm-utils" -o "$stage/_slurm-utils"
bash -n "$stage/slurm-utils" "$stage/config.example.sh"

completion_dir="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions"
mkdir -p -- "$HOME/.local/bin" "$HOME/.config/slurm-utils" "$completion_dir"
install -m 755 "$stage/slurm-utils" "$HOME/.local/bin/slurm-utils"
install -m 644 "$stage/_slurm-utils" "$completion_dir/_slurm-utils"
if [[ ! -e $HOME/.config/slurm-utils/config.sh && ! -L $HOME/.config/slurm-utils/config.sh ]]; then
    install -m 600 "$stage/config.example.sh" "$HOME/.config/slurm-utils/config.sh"
fi
printf 'Installed %s\nConfigure %s before scheduling.\n' \
    "$HOME/.local/bin/slurm-utils" "$HOME/.config/slurm-utils/config.sh"
printf 'For zsh completion, add %s to fpath before compinit.\n' "$completion_dir"
