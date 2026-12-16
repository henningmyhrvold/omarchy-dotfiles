#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")

#Install go
omarchy install dev-env go

#Install rust
omarchy install dev-env rust

#Install python
omarchy install dev-env python

#Install vscode
omarchy install editor vscode

#Install signal
omarchy install service signal

#Install claude desktop
omarchy install ai claude

#Install chatgpt desktop
omarchy install ai chatgpt

#Install herdr
omarchy install ai herdr

#Install hermes
omarchy install ai hermes

#Install codex
omarchy install ai cli codex

#Install opencode
omarchy install ai cli opencode

#Install oh-my-pi
omarchy install ai cli omp
