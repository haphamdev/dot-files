#!/usr/local/bin/fish
set -a fish_function_path /Users/hapham/projects/personal/dot-files/fish/functions/hplib

eval (/opt/homebrew/bin/brew shellenv)

set -x PATH $PATH $HOME/.cargo/bin
set -x PATH '/Users/hapham/.asdf/installs/python/3.11.6/bin' $PATH
set -x PATH $PATH '/Users/hapham/.bun/bin'
set -x PATH $PATH /opt/homebrew/opt/mysql-client/bin
set -x PATH $PATH /opt/homebrew/opt/libpq/bin
set -x PATH $PATH /Users/hapham/mongosh/bin
set -x PATH $PATH $HOME/.local/bin
set -x PATH $PATH $HOME/.config/composer/vendor/bin
set -x PATH /opt/workbrew/bin $PATH

# pnpm
set -gx PNPM_HOME /Users/hapham/Library/pnpm
set -gx PATH "$PNPM_HOME" $PATH

set -x LC_AL en_US.UTF-8
set -x LANG en_US.UTF-8
set -x GPG_TTY (tty)
set -x MANPAGER "sh -c 'col -bx | bat -l man -p'"
set -x EDITOR (which nvim)
set -x CLAUDE_CONFIG_DIR "$HOME/.claude"

# Configure less to clear screen after exit and case-insensitive search
set -x DELTA_PAGER "/opt/homebrew/bin/less -R -i"
set -x LESS Ri

set -x DELTA_NAVIGATE 1 # use n/N to navigate file by file in delta

# Personio
set -x AWS_VAULT_KEYCHAIN_NAME login
set -x AWS_VAULT_KEYCHAIN_NAME 12h

abbr -a rl 'source ~/.config/fish/config.fish'
abbr -a x exit
abbr -a ef 'nvim ~/projects/dot-files/fish/config.fish'
abbr -a effn 'nvim ~/.config/fish/functions/'
abbr -a ea 'nvim ~/.aws'
abbr -a ls eza
abbr -a ll eza -l
abbr -a lt eza --tree --level=3
abbr -a ltl eza --tree -l --level=3
abbr -a ltg eza --tree -l --git-ignore --level=3

# Git abbreviations
abbr -a gf 'git fetch -p'
abbr -a gc 'git commit'
abbr -a gst 'git status'
abbr -a gm 'git merge'
abbr -a gma 'git stash; git checkout master || git checkout main;'
abbr -a gbr 'git checkout -b'
abbr -a gp 'git stash pop'
abbr -a gdc 'git checkout -- .'
abbr -a grm 'git rebase master -i; or git rebase main -i'
abbr -a gs 'git status'
abbr -a gbk 'git checkout -'
abbr -a gbp 'git checkout -; git pop'
abbr -a gl 'git log --oneline --no-merges'
abbr -a glm 'git log --oneline'
abbr -a gdf 'git diff'
abbr -a gdfs 'git diff --staged'
abbr -a gu gitui
abbr -a gfu 'git rebase -i HEAD~10'
abbr -a cbr 'git branch --show-current | pbcopy'
abbr -a k kubectl
abbr -a gback 'git checkout -'
abbr -a gcm 'git commit -m'
abbr -a gcma 'git commit -am'
abbr -a gd 'git diff'
abbr -a batdiff 'git diff --name-only --diff-filter=d | xargs bat --diff'
abbr -a r ranger
abbr -a cln 'nono run --profile nolabs-ai/claude --allow-cwd -- claude'
abbr -a ompn 'nono run --profile nolabs-ai/omp --allow-cwd -- omp'

abbr -a e nvim
abbr -a lg lazygit
abbr -a pc /opt/homebrew/bin/perctl
abbr -a mc '~/projects/personio/monolith-cli'
abbr -a plg 'lnav ~/projects/personio/app/storage-local/logs/laravel.log'
abbr -a psn 'cd ~/projects/personio'
abbr -a kgp 'kubectl get pods'
abbr -a kct 'kubectl config set current-context'
abbr -a wkgp 'watch kubectl get pods'
abbr -a kdc 'kubectl describe'
abbr -a proj 'cd ~/projects'
abbr -a ev 'nvim ~/projects/dot-files/nvim/init.vim'
abbr -a etm 'nvim ~/projects/dot-files/tmux/tmux.conf'
abbr -a eal 'nvim ~/projects/dot-files/alacritty.yml'
abbr -a tm 'tmux attach || tmux'
abbr -a psql /opt/homebrew/opt/libpq/bin/psql

abbr -a pre 'pr e'
abbr -a prc 'pr c'
abbr -a pr 'pr cd'

abbr -a glc './gradlew.local'
abbr -a grd './gradlew'
abbr -a edb edgedb

# In vi mode, press Ctrl+f to accept autocompletion
bind -M insert \cf forward-char

# In vi mode, press Ctrl-p/Ctrl-n to search history backward and forward
bind -M insert \cp history-search-backward
bind -M insert \cn history-search-forward

# Set color for fish command to make it highlighted
# Hex so the terminal theme cannot repaint them: bright orange command, warm cream arguments
set fish_color_command ff9e64 yellow --bold
set fish_color_param e0c9a6 white

function add_newlines --on-event fish_postexec
    set -l last_command_status $status
    if test "$argv[1]" = clear
        # Do nothing
        return
    end

    echo
    echo

    # Check if the last command failed
    if test $last_command_status -ne 0
        set_color red
        echo "🔥 Execution time: $__execution_time. Exit code: $last_command_status"
    else
        set_color green
        echo "✅ Execution time: $__execution_time"
    end
    echo
    set_color normal
end

function pre_execution --on-event fish_preexec
    set -g __execution_time (date "+%Y-%m-%d %H:%M:%S")
end

# aikido-endpoint-cert-config-start
# Allow Node.js tooling to trust the SafeChain MITM CA while preserving public roots.
set -gx NODE_EXTRA_CA_CERTS "/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-node-combined-ca.pem"
if string match -q -- '*--use-openssl-ca*' "$NODE_OPTIONS"
  set -e NODE_USE_SYSTEM_CA
else
  set -gx NODE_USE_SYSTEM_CA 1
end
# aikido-endpoint-cert-config-end
# aikido-endpoint-pip-cert-config-start
# Allow Python package managers to trust the SafeChain MITM CA while preserving user-provided roots.
set -gx PIP_CERT "/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-pip-combined-ca.pem"
set -gx REQUESTS_CA_BUNDLE "/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-pip-combined-ca.pem"
set -gx POETRY_CERTIFICATES_PYPI_CERT "/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-pip-combined-ca.pem"
set -gx UV_SYSTEM_CERTS true
# aikido-endpoint-pip-cert-config-end
# aikido-endpoint-ruby-cert-config-start
# Allow Ruby Bundler to trust the SafeChain MITM CA while preserving public roots.
set -gx BUNDLE_SSL_CA_CERT "/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-ruby-combined-ca.pem"
# aikido-endpoint-ruby-cert-config-end
# aikido-endpoint-curl-cert-config-v2-start
# Allow curl and other OpenSSL-linked tools to trust the SafeChain MITM CA while preserving the system roots.
set -gx SSL_CERT_FILE "/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-openssl-combined-ca.pem"
set -gx CURL_CA_BUNDLE "/Library/Application Support/AikidoSecurity/EndpointProtection/run/endpoint-protection-openssl-combined-ca.pem"
# aikido-endpoint-curl-cert-config-v2-end
# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init2.fish 2>/dev/null || :
