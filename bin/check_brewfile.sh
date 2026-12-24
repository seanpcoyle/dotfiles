#!/usr/bin/env bash

# Check that everything in the Brewfile can still be installed, without installing it

set -e
set -o pipefail

brewfile="$(cd "$(dirname "$0")/.." && pwd)/Darwin/.Brewfile"
status=0

names() {
  sed -nE "s/^$1 '([^']+)'.*/\1/p" "${brewfile}"
}

brew update --quiet
brew tap hashicorp/tap
brew trust --formula hashicorp/tap/terraform

for type in formula cask; do
  key="${type/formula/brew}"

  while read -r name; do
    if ! info="$(brew info --json=v2 "--${type}" "${name}")"; then
      echo "Not found: ${name}"
      status=1
    elif jq -e '(.formulae + .casks)[0].disabled' <<< "${info}" >/dev/null; then
      echo "Disabled in Homebrew: ${name}"
      status=1
    fi
  done < <(names "${key}")
done

while read -r name; do
  url="https://marketplace.visualstudio.com/items?itemName=${name}"

  if ! curl -fsSL --retry 3 -o /dev/null "${url}"; then
    echo "VS Code extension not found: ${name}"
    status=1
  fi
done < <(names vscode)

[[ "${status}" == 0 ]] && echo 'Everything in the Brewfile is available.'
exit "${status}"
