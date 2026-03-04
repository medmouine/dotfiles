# Portable Oh My Zsh location.
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"

# Keep PATH entries unique while preferring user-level toolchains.
typeset -U path PATH
path=(
  "$HOME/.jenv/bin"
  "$HOME/.deno/bin"
  $path
)
export PATH

# History behavior tuned for practical long-term usage.
HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS HIST_VERIFY EXTENDED_HISTORY

# Additional local completion directory.
[[ -d "$HOME/.zsh/completion" ]] && fpath=("$HOME/.zsh/completion" $fpath)

# Use Starship when available, otherwise keep an Oh My Zsh fallback theme.
if command -v starship >/dev/null 2>&1; then
  ZSH_THEME=""
else
  ZSH_THEME="dst"
fi

# Keep plugin list, but load only plugins that exist to avoid startup noise.
typeset -a _wanted_plugins _resolved_plugins
_wanted_plugins=(
  git
  git-flow
  brew
  history
  node
  npm
  kubectl
  dotenv
  docker
  docker-compose
  zsh-autosuggestions
  zsh-syntax-highlighting
)

for _plugin in "${_wanted_plugins[@]}"; do
  if [[ -d "$ZSH/plugins/${_plugin}" || -d "${ZSH_CUSTOM:-$ZSH/custom}/plugins/${_plugin}" ]]; then
    _resolved_plugins+=("${_plugin}")
  fi
done
plugins=("${_resolved_plugins[@]}")
unset _wanted_plugins _resolved_plugins _plugin

[[ -r "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

# Completion preference.
zstyle ':completion:*:*:make:*' tag-order 'targets'

# Convenience aliases.
alias rszsh='source ~/.zshrc'
alias k='kubectl'
(( $+functions[compdef] )) && compdef k=kubectl

# Toolchain setup.
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
[[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"

if command -v jenv >/dev/null 2>&1; then
  eval "$(jenv init -)"
fi

[[ -r "${HOME}/.iterm2_shell_integration.zsh" ]] && source "${HOME}/.iterm2_shell_integration.zsh"

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

[[ -r "$HOME/.opam/opam-init/init.zsh" ]] && source "$HOME/.opam/opam-init/init.zsh" >/dev/null 2>&1

for _gcloud_path in \
  "$HOME/google-cloud-sdk/path.zsh.inc" \
  "$HOME/Downloads/google-cloud-sdk/path.zsh.inc"; do
  [[ -r "$_gcloud_path" ]] && source "$_gcloud_path" && break
done

for _gcloud_completion in \
  "$HOME/google-cloud-sdk/completion.zsh.inc" \
  "$HOME/Downloads/google-cloud-sdk/completion.zsh.inc"; do
  [[ -r "$_gcloud_completion" ]] && source "$_gcloud_completion" && break
done
unset _gcloud_path _gcloud_completion

# Optional zinit plugin load (only if zinit is already installed).
if [[ -r "$HOME/.zinit/bin/zinit.zsh" ]]; then
  source "$HOME/.zinit/bin/zinit.zsh"
  zinit light g-plane/zsh-yarn-autocompletions
fi
