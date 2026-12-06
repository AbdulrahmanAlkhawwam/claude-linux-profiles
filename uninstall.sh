#!/usr/bin/env bash
# Remove claude-profiles: restores launchers it converted, deletes the menu
# entries it created, and removes the installed script.
# Your profile data folders are never touched.
#
#   ./uninstall.sh                  keep ~/.config/claude-profiles/profiles.json
#   ./uninstall.sh --purge-config   delete it too
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
installed="${XDG_DATA_HOME:-$HOME/.local/share}/claude-profiles/claude-profiles"

if [[ -x "$installed" ]]; then
    exec python3 "$installed" uninstall "$@"
else
    exec python3 "$here/claude-profiles" uninstall "$@"
fi
