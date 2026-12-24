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
  echo "==> Installing Homebrew. This also installs Apple's command line tools, which can take several minutes."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

eval "$(/opt/homebrew/bin/brew shellenv)"

# Bootstrap the project
if [[ ! -e ~/.dotfiles ]]; then
  echo "==> Downloading the dotfiles to ~/.dotfiles"
  # Clone over HTTPS so no SSH key is needed yet, but push over SSH
  git clone https://github.com/seanpcoyle/dotfiles.git ~/.dotfiles
  git -C ~/.dotfiles remote set-url --push origin git@github.com:seanpcoyle/dotfiles.git
  ~/.dotfiles/install.sh
  exit
fi

# Save a copy of everything on screen. `script` keeps progress bars and prompts working.
if [[ -z "${DOTFILES_LOG:-}" && -t 0 && -t 1 ]]; then
  export DOTFILES_LOG="${HOME}/Library/Logs/dotfiles-install.log"
  mkdir -p "$(dirname "${DOTFILES_LOG}")"
  exec /usr/bin/script -q "${DOTFILES_LOG}" "${HOME}/.dotfiles/install.sh" "$@"
fi

# shellcheck source=bin/lib.sh
source "${HOME}/.dotfiles/bin/lib.sh"

failures=()

# Run a step, and carry on with the rest if it fails
run_step() {
  local name="${1:?name is missing}"
  local start="${SECONDS}"
  shift

  section "${name}"

  if "$@"; then
    log "Finished in $((SECONDS - start))s"
  else
    log "FAILED: ${name}. Carrying on."
    failures+=("${name}")
  fi
}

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

  if ! grep -qs "${source}" "${target}"; then
    printf "\n[[ -s \"${source}\" ]] && source \"${source}\"\n" >> "${target}"
  fi
}

install_packages() {
  local bundle=(brew bundle --verbose --file="${HOME}/.Brewfile")

  log "Installing apps, tools and VS Code extensions. The first time, this takes a while."
  "${bundle[@]}" && return

  log "Some didn't install. Trying those again."
  "${bundle[@]}" && return

  log "Still missing:"
  brew bundle check --verbose --no-upgrade --file="${HOME}/.Brewfile" || true
  return 1
}

section "Shell and config files"

if [[ ! -d "${HOME}/.oh-my-zsh" ]]; then
  log "Installing Oh My Zsh"
  sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# create_links needs GNU cp
if [[ ! -x /opt/homebrew/opt/coreutils/libexec/gnubin/cp ]]; then
  log "Installing coreutils"
  brew install coreutils
fi
PATH="/opt/homebrew/opt/coreutils/libexec/gnubin:${PATH}"

log "Linking config files to your home folder"
create_links "${HOME}/.dotfiles/Default"
create_links "${HOME}/.dotfiles/$(uname)"

install_script "${HOME}/.dotfiles/bin/zprofile.sh" "${HOME}/.zprofile"

[[ ! -e "${HOME}/.secrets" ]] && touch "${HOME}/.secrets"

if [[ "${skip_packages}" != "true" ]]; then
  run_step "Homebrew packages" install_packages
fi

mkdir -p "${HOME}/.oh-my-zsh/themes/powerlevel10k"

if [[ ! -e "${HOME}/.oh-my-zsh/themes/powerlevel10k/powerlevel10k.zsh-theme" ]]; then
  log "Linking the Powerlevel10k theme"
  ln -sf "$(brew --prefix)/share/powerlevel10k/powerlevel10k.zsh-theme" \
    "${HOME}/.oh-my-zsh/themes/powerlevel10k/powerlevel10k.zsh-theme"
fi

# macOS settings don't depend on any app
if should_run bin/macos.sh; then
  run_step "macOS settings" "${HOME}/.dotfiles/bin/macos.sh"
fi

if [[ "${skip_app_store}" != "true" ]] && should_run bin/app_store_apps.sh; then
  run_step "App Store apps" "${HOME}/.dotfiles/bin/app_store_apps.sh"
fi

# These need every app to be installed first
if [[ "${skip_packages}" != "true" ]]; then
  if should_run bin/app_settings.sh; then
    run_step "App settings" "${HOME}/.dotfiles/bin/app_settings.sh"
  fi

  if should_run bin/dock.sh; then
    run_step "Dock" "${HOME}/.dotfiles/bin/dock.sh"
  fi

  if should_run bin/login_items.sh; then
    run_step "Login items" "${HOME}/.dotfiles/bin/login_items.sh"
  fi
fi

if [[ "${#failures[@]}" -gt 0 ]]; then
  section "Finished in $((SECONDS / 60))m, but these steps failed:"
  printf '    - %s\n' "${failures[@]}"
  log "Run ~/.dotfiles/install.sh to try again"
  [[ -n "${DOTFILES_LOG:-}" ]] && log "Full log: ${DOTFILES_LOG}"
  exit 1
fi

git -C "${HOME}/.dotfiles" rev-parse HEAD > "${installed_file}"

section "All done in $((SECONDS / 60))m"
if [[ -n "${DOTFILES_LOG:-}" ]]; then
  log "Full log: ${DOTFILES_LOG}"
fi
