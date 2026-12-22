#!/usr/bin/env bash
#
# bootstrap installs things.
# Modified from https://github.com/holman/dotfiles/blob/master/script/bootstrap

# cd "$(dirname "$0")/.."
DOTFILES_ROOT=$(pwd -P)

RESET=$"\e[0m"
RED=$"\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
BLUE="\e[34m"

set -e

echo ''

info () {
    printf "\r  [ ${BLUE}..${RESET} ] $1\n"
}

user () {
    printf "\r  [ ${YELLOW}??${RESET} ] $1\n"
}

success () {
    printf "\r\033[2K  [ ${GREEN}OK${RESET} ] $1\n"
}

fail () {
    printf "\r\033[2K  [${RED}FAIL${RESET}] $1\n"
    echo ''
    exit
}

link_file () {
  local src=$1 dst=$2

  local overwrite='' backup='' skip=''
  local action=''

  if [ -f "$dst" ] || [ -d "$dst" ] || [ -L "$dst" ]
  then

    if [ "$overwrite_all" == "false" ] && [ "$backup_all" == "false" ] && [ "$skip_all" == "false" ]
    then

      local currentSrc
      currentSrc="$(readlink "$dst" || true)"

      if [ "$currentSrc" == "$src" ]
      then

        skip=true;

      else

        user "File already exists: $dst ($(basename "$src")), what do you want to do?\n\
        [s]kip, [S]kip all, [o]verwrite, [O]verwrite all, [b]ackup, [B]ackup all?"
        read -n 1 action

        case "$action" in
          o )
            overwrite=true;;
          O )
            overwrite_all=true;;
          b )
            backup=true;;
          B )
            backup_all=true;;
          s )
            skip=true;;
          S )
            skip_all=true;;
          * )
            ;;
        esac

      fi

    fi

    overwrite=${overwrite:-$overwrite_all}
    backup=${backup:-$backup_all}
    skip=${skip:-$skip_all}

    if [ "$overwrite" == "true" ]
    then
      rm -rf "$dst"
      success "removed $dst"
    fi

    if [ "$backup" == "true" ]
    then
      mv "$dst" "${dst}.backup"
      success "moved $dst to ${dst}.backup"
    fi

    if [ "$skip" == "true" ]
    then
      success "skipped $src"
    fi
  fi

  if [ "$skip" != "true" ]  # "false" or empty
  then
    ln -s "$1" "$2"
    success "linked $1 to $2"
  fi
}

install_dotfiles () {
  info 'installing dotfiles'

  local overwrite_all=false backup_all=false skip_all=false

  # shellcheck disable=SC2044
  for src in $(find -H "$DOTFILES_ROOT" -maxdepth 2 -name '*.symlink' -not -path '*.git*')
  do
    dst="$HOME/.$(basename "${src%.*}")"
    link_file "$src" "$dst"
  done
}

install_binfiles () {
    info 'installing binfiles'

    local overwrite_all=false backup_all=false skip_all=false

    # shellcheck disable=SC2044
    for src in $(find -H "$PWD/bin/" -type f -mindepth 1 -maxdepth 2)
    do
        dst="$HOME/.local/bin/$(basename "${src}")"
        link_file "$src" "$dst"
    done
}

install_zed () {
    info 'installing zed config'

    local overwrite_all=false backup_all=false skip_all=false

    mkdir -p ~/.config/zed
    link_file "$PWD/zed/settings.json" ~/.config/zed/settings.json
}

install_ghostty () {
    info 'installing ghostty config'

    local overwrite_all=false backup_all=false skip_all=false

    mkdir -p ~/.config/ghostty
    link_file "$PWD/ghostty/config" ~/.config/ghostty/config
}

install_dotfiles

# Zed editor config
install_zed

# Ghostty
install_ghostty

# local bin utilities
install_binfiles

# TODO - Lots of interesting MacOS configuration options
# https://github.com/mathiasbynens/dotfiles/blob/master/.macos

echo ''
echo '  All installed!'
