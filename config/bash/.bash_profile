#!/bin/bash
# shellcheck disable=SC1091

# https://support.apple.com/en-us/HT208050
export BASH_SILENCE_DEPRECATION_WARNING="${BASH_SILENCE_DEPRECATION_WARNING:-1}"

# Set XDG base directory
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-${HOME}/.cache}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-${HOME}/.local/state}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"

# Load Homebrew shellenv
for HOMEBREW_PREFIX in ${HOMEBREW_PREFIX:+"${HOMEBREW_PREFIX}"} "/opt/homebrew" "/home/linuxbrew/.linuxbrew"; do
    if [[ ! -x "${HOMEBREW_PREFIX}/bin/brew" ]]; then
        continue
    fi

    eval "$("${HOMEBREW_PREFIX}/bin/brew" shellenv)"

    # Add libexec/gnubin to PATH
    for GNUBIN_PATH in "${HOMEBREW_PREFIX}/opt/"*"/libexec/gnubin"; do
        if [[ -d "${GNUBIN_PATH}" ]]; then
            export PATH="${GNUBIN_PATH}:${PATH}"
        fi
    done

    # Add libexec/gnuman to MANPATH
    for GNUMAN_PATH in "${HOMEBREW_PREFIX}/opt/"*"/libexec/gnuman"; do
        if [[ -d "${GNUMAN_PATH}" ]]; then
            export MANPATH="${GNUMAN_PATH}:${MANPATH}"
        fi
    done

    unset GNUBIN_PATH
    unset GNUMAN_PATH
    break
done

# Add ~/.local/bin to PATH
export PATH="${HOME}/.local/bin:${PATH}"

# Load ~/.bash_profile.local
if [[ -r "${HOME}/.bash_profile.local" ]]; then
  source "${HOME}/.bash_profile.local"
fi

# Load ~/.bashrc
if [[ -r "${HOME}/.bashrc" ]]; then
  source "${HOME}/.bashrc"
fi
