#!/usr/bin/env bash

# Logging helpers, shared by the setup scripts

section() {
  printf '\n==> [%s] %s\n' "$(date +%H:%M:%S)" "$*"
}

log() {
  printf '    [%s] %s\n' "$(date +%H:%M:%S)" "$*"
}
