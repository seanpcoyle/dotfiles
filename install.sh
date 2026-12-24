#!/usr/bin/env bash

set -e
set -o pipefail

# With --update, only rerun the setup scripts that changed since the last install
update=false
[[ "${1:-}" == "--update" ]] && update=true

# Used by the GitHub Actions checks
skip_packages="${DOTFILES_SKIP_PACKAGES:-false}"
skip_app_store="${DOTFILES_SKIP_APP_STORE:-${skip_packages}}"

# Install Homebrew first, since it also installs git on a new machine
if [[ ! -x /opt/homebrew/bin/brew ]]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

eval "$(/opt/homebrew/bin/brew shellenv)"

# Bootstrap the project
if [[ ! -e ~/.dotfiles ]]; then
  # Clone over HTTPS so no SSH key is needed yet, but push over SSH
  git clone https://github.com/seanpcoyle/dotfiles.git ~/.dotfiles
  git -C ~/.dotfiles remote set-url --push origin git@github.com:seanpcoyle/dotfiles.git
  ~/.dotfiles/install.sh
  exit
fi

# Records the commit that was last installed
installed_file="${HOME}/.dotfiles/.git/last-installed"

create_links() {
  local dir="${1:?dir is missing}"

  if [[ -d "${dir}" ]]; then
    cp -Rsvf "${dir}/." "${HOME}"
  fi
}

# Whether a setup script should run
should_run() {
  local script="${1:?script is missing}"
  local last

  "${update}" || return 0
  last="$(cat "${installed_file}" 2>/dev/null)" || return 0
  ! git -C "${HOME}/.dotfiles" diff --quiet "${last}" HEAD -- "${script}" 2>/dev/null
}

install_script() {
  local source="${1:?source is missing}"
  local target="${2:?target is missing}"

  if ! grep -q "${source}" "${target}"; then
    printf "\n[[ -s \"${source}\" ]] && source \"${source}\"\n" >> "${target}"
  fi
}

if [[ ! -d "${HOME}/.oh-my-zsh" ]]; then
  sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# create_links needs GNU cp
[[ -x /opt/homebrew/opt/coreutils/libexec/gnubin/cp ]] || brew install coreutils
PATH="/opt/homebrew/opt/coreutils/libexec/gnubin:${PATH}"

# Symlink platform-agnostic and platform-specific files to home directory
create_links "${HOME}/.dotfiles/Default"
create_links "${HOME}/.dotfiles/$(uname)"

install_script "${HOME}/.dotfiles/bin/zprofile.sh" "${HOME}/.zprofile"

if [[ "${skip_packages}" != "true" ]]; then
  brew bundle --file="${HOME}/.Brewfile"
fi

mkdir -p "${HOME}/.oh-my-zsh/themes/powerlevel10k"

if [[ ! -e "${HOME}/.oh-my-zsh/themes/powerlevel10k/powerlevel10k.zsh-theme" ]]; then
  ln -sf "$(brew --prefix)/share/powerlevel10k/powerlevel10k.zsh-theme" \
    "${HOME}/.oh-my-zsh/themes/powerlevel10k/powerlevel10k.zsh-theme"
fi

[[ ! -e "${HOME}/.secrets" ]] && touch "${HOME}/.secrets"

# macOS settings don't depend on any app
if should_run bin/macos.sh; then
  sh -c "${HOME}/.dotfiles/bin/macos.sh"
fi

if [[ "${skip_app_store}" != "true" ]] && should_run bin/app_store_apps.sh; then
  sh -c "${HOME}/.dotfiles/bin/app_store_apps.sh" ||
    echo 'Some App Store apps failed. Sign in to the App Store, then rerun ~/.dotfiles/install.sh'
fi

# These need every app to be installed first
if [[ "${skip_packages}" != "true" ]]; then
  for script in bin/app_settings.sh bin/dock.sh bin/login_items.sh; do
    if should_run "${script}"; then
      sh -c "${HOME}/.dotfiles/${script}" || echo "Something in ${script} failed. Continuing."
    fi
  done
fi

git -C "${HOME}/.dotfiles" rev-parse HEAD > "${installed_file}"

echo 'Done!'
