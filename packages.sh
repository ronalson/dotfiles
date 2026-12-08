# ===========================================================================
# Stow packages
# ===========================================================================
# install.sh stows these by default, bootstrap.sh stows them on a new machine,
# and verify.sh checks them.

PACKAGES=(aerospace claude ghostty git herdr karabiner pi zed zsh)

# Stow flags for a package. Everything uses --no-folding (file-level links),
# except karabiner: Karabiner only notices config changes, and keeps the link
# intact when it saves, if the whole ~/.config/karabiner directory is the link.
stow_flags() {
    [[ "$1" == karabiner ]] || echo --no-folding
}
