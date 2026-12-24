# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Update the dotfiles from GitHub without losing local changes
dotpull() {
  local dir="${HOME}/.dotfiles"
  local branch="$(git -C "${dir}" branch --show-current)"

  if [[ "${branch}" != "master" ]]; then
    echo "dotpull: ${dir} is on '${branch}', not master. Nothing was changed."
    return 1
  fi

  if [[ -n "$(git -C "${dir}" status --porcelain)" ]]; then
    echo "dotpull: ${dir} has local changes:"
    git -C "${dir}" status --short

    if ! read -q "?Stash them and continue? [y/N] "; then
      echo "\nNothing was changed."
      return 1
    fi

    echo
    git -C "${dir}" stash push --include-untracked -m "dotpull" || return 1
    echo "To get them back: git -C ${dir} stash pop"
  fi

  if ! git -C "${dir}" pull --ff-only origin master; then
    echo "dotpull: couldn't update. Any local commits are still in ${dir}."
    return 1
  fi

  "${dir}/install.sh" --update
}

[[ -r "/opt/homebrew/etc/profile.d/z.sh" ]] && source "/opt/homebrew/etc/profile.d/z.sh"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

[[ -e "${HOME}/.secrets" ]] && source "${HOME}/.secrets"

export REACT_EDITOR=code

export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/emulator
export PATH=$PATH:$ANDROID_HOME/platform-tools

command -v mise >/dev/null && eval "$(mise activate zsh)"
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

# yarn needs node, which mise provides
command -v node >/dev/null && command -v yarn >/dev/null && export PATH="$(yarn global bin):$PATH"

[[ -s "${HOME}/.aliases" ]] && source "${HOME}/.aliases"
[[ -s "${HOME}/.oh-my-zsh/config" ]] && source "${HOME}/.oh-my-zsh/config"
