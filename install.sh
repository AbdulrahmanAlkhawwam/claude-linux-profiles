#!/usr/bin/env bash
# Install claude-profiles for the current user (no sudo needed).
#
#   ./install.sh                                  import existing launchers, add menu entries
#   ./install.sh --add Personal --add Work        start from scratch with two profiles
#   ./install.sh --add "Client=~/claude/client"   pick the data folder yourself
#   ./install.sh --no-convert                     leave existing .desktop files alone
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
install_dir="$data_home/claude-profiles"
bin_dir="$HOME/.local/bin"

if ! command -v python3 >/dev/null; then
    echo "python3 is required: sudo apt install python3" >&2
    exit 1
fi
if ! python3 -c 'import gi; gi.require_version("Gtk", "3.0"); from gi.repository import Gtk' 2>/dev/null; then
    echo "  [!]  GTK 3 bindings for Python are missing; the picker window needs them."
    echo "       sudo apt install python3-gi gir1.2-gtk-3.0"
    echo "       (the command-line tool works without them)"
fi

mkdir -p "$install_dir" "$bin_dir"
install -m 755 "$here/claude-profiles" "$install_dir/claude-profiles"
ln -sfn "$install_dir/claude-profiles" "$bin_dir/claude-profiles"
echo "  [ok] Installed to $install_dir (command: $bin_dir/claude-profiles)"

case ":$PATH:" in
    *":$bin_dir:"*) ;;
    *) echo "  [!]  $bin_dir is not on your PATH yet. Log out and back in, or add it in ~/.profile." ;;
esac

exec "$install_dir/claude-profiles" setup "$@"
