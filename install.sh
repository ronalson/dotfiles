#!/usr/bin/env bash
# ===========================================================================
# Dotfiles Installer (GNU Stow)
# ===========================================================================
# Symlinks dotfile packages from this repo into $HOME using GNU Stow.
#
# Usage:
#   ./install.sh                        # Stow every package in packages.sh
#   ./install.sh aerospace git          # Stow specific package(s)
#   ./install.sh --dry aerospace        # Simulate (no changes)
#   ./install.sh --delete aerospace     # Unstow package(s)
# ===========================================================================

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DOTFILES_DIR/packages.sh"

usage() {
    echo "Usage: ./install.sh [--dry] [--delete] [--verbose] [<package>...]"
    echo ""
    echo "With no packages, acts on every package in packages.sh:"
    echo "  ${PACKAGES[*]}"
}

# --- Parse flags -----------------------------------------------------------
# --no-folding is added per package (see stow_flags in packages.sh)
STOW_FLAGS=("--target=$HOME" "--dir=$DOTFILES_DIR")
ACTION="stow"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry|--dry-run|--simulate)
            STOW_FLAGS+=("--simulate" "--verbose")
            shift
            ;;
        --delete|--unstow)
            ACTION="unstow"
            STOW_FLAGS+=("-D")
            shift
            ;;
        --verbose|-v)
            STOW_FLAGS+=("--verbose")
            shift
            ;;
        --help|-h)
            usage
            exit 0
            ;;
        -*)
            echo "Unknown flag: $1"
            echo ""
            usage
            exit 1
            ;;
        *)
            break
            ;;
    esac
done

# --- Packages: the ones named, or all of packages.sh -----------------------
(( $# > 0 )) && PACKAGES=("$@")

# --- Ensure stow is available ----------------------------------------------
if ! command -v stow &>/dev/null; then
    echo "GNU Stow not found. Installing via Homebrew..."
    if command -v brew &>/dev/null; then
        brew install stow
    else
        echo "Error: Homebrew not found. Install stow manually: https://www.gnu.org/software/stow/"
        exit 1
    fi
fi

# --- Run stow --------------------------------------------------------------
if [[ "$ACTION" == "unstow" ]]; then
    echo "Unstowing packages from $HOME..."
else
    echo "Stowing packages to $HOME..."
fi

for pkg in "${PACKAGES[@]}"; do
    if [[ ! -d "$DOTFILES_DIR/$pkg" ]]; then
        echo "  [SKIP] Package not found: $pkg"
        continue
    fi
    echo "  -> $pkg"
    stow "${STOW_FLAGS[@]}" $(stow_flags "$pkg") "$pkg"
done

echo ""
echo "Done."
