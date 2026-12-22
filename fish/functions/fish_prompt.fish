# Two-line prompt using the terminal's ANSI palette (Tomorrow Night on #282c34).
# The ╭─ / ╰─ frame marks where each command starts in the scrollback.
#
#   ╭─ ~/p/personal/dot-files  on master ●+  via py .venv
#   ╰─❯

set -g __fish_git_prompt_showdirtystate 1
set -g __fish_git_prompt_showuntrackedfiles 1
set -g __fish_git_prompt_showupstream informative
set -g __fish_git_prompt_char_dirtystate '●'
set -g __fish_git_prompt_char_stagedstate '+'
set -g __fish_git_prompt_char_untrackedfiles '?'
set -g __fish_git_prompt_char_upstream_ahead '↑'
set -g __fish_git_prompt_char_upstream_behind '↓'
set -g __fish_git_prompt_char_upstream_equal ''
# Muted mauve, not bold: the branch stays findable without outshining the command line
set -g __fish_git_prompt_color_branch 9a88b3 magenta
set -g __fish_git_prompt_color_dirtystate bryellow
set -g __fish_git_prompt_color_stagedstate brgreen
set -g __fish_git_prompt_color_untrackedfiles 7f848e brblack
set -g __fish_git_prompt_color_upstream brcyan

function fish_prompt
    set -l last_status $status
    # One Dark comment grey: readable on #282c34 (brblack #666666 is too faint)
    set -l dim 7f848e brblack
    # Frame colour: blue normally, red after a failed command
    set -l frame brblue
    test $last_status -ne 0; and set frame brred

    # Line 1
    set_color $frame
    printf '╭─ '

    # user@host only when it is not obvious (SSH or root)
    if set -q SSH_TTY; or fish_is_root_user
        set_color --bold (fish_is_root_user; and echo brred; or echo brcyan)
        printf '%s@%s ' $USER (prompt_hostname)
    end

    set_color normal
    set_color brblue
    printf '%s' (prompt_pwd -d 1 -D 2)
    set_color normal

    set -l git (fish_git_prompt ' %s')
    if test -n "$git"
        set_color $dim
        printf '  on'
        set_color normal
        printf '%s' $git
    end

    if set -q VIRTUAL_ENV
        set_color $dim
        printf '  via '
        set_color brgreen
        printf 'py %s' (path basename $VIRTUAL_ENV)
    end

    # Line 2: the arrow shows the vi mode
    set_color normal
    set_color $frame
    printf '\n╰─'
    switch $fish_bind_mode
        case default
            set_color --bold bryellow
            printf '❮ '
        case visual
            set_color --bold brmagenta
            printf 'V '
        case replace replace_one
            set_color --bold brred
            printf 'R '
        case '*'
            set_color --bold (test $last_status -ne 0; and echo brred; or echo brgreen)
            printf '❯ '
    end
    set_color normal
end
