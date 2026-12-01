# ╭──────────────────────────────────────╮
# │  fish — Mochi OS                     │
# ╰──────────────────────────────────────╯

fish_add_path -g ~/.local/bin ~/.cargo/bin ~/go/bin

set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
set -gx BAT_THEME ansi

# fzf aux couleurs mochi
set -gx FZF_DEFAULT_OPTS "\
--color=bg+:#313244,bg:#1E1E2E,spinner:#F5E0DC,hl:#F38BA8 \
--color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5C2E7 \
--color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
--color=selected-bg:#45475A,border:#6C7086 \
--border=rounded --prompt='❀ ' --pointer='›' --marker='•'"

if status is-interactive
    set -g fish_greeting

    # — Couleurs de la ligne de commande —
    set -g fish_color_normal          cdd6f4
    set -g fish_color_command         f5c2e7
    set -g fish_color_keyword         cba6f7
    set -g fish_color_param           f2cdcd
    set -g fish_color_quote           a6e3a1
    set -g fish_color_redirection     94e2d5
    set -g fish_color_end             fab387
    set -g fish_color_comment         7f849c
    set -g fish_color_error           f38ba8
    set -g fish_color_operator        89b4fa
    set -g fish_color_escape          eba0ac
    set -g fish_color_autosuggestion  6c7086
    set -g fish_color_valid_path      --underline
    set -g fish_color_selection       --background=313244
    set -g fish_color_search_match    --background=313244
    set -g fish_pager_color_prefix    f5c2e7
    set -g fish_pager_color_completion cdd6f4
    set -g fish_pager_color_description 6c7086
    set -g fish_pager_color_progress  6c7086

    # — Alias doux —
    alias ls  'eza --icons --group-directories-first'
    alias ll  'eza -l --icons --git --group-directories-first'
    alias la  'eza -la --icons --git --group-directories-first'
    alias tree 'eza --tree --icons --level=3'
    alias cat 'bat --style=plain --paging=never'
    alias vim nvim
    alias lg  lazygit

    # — Abréviations git —
    abbr -a gs  git status
    abbr -a ga  git add
    abbr -a gc  git commit
    abbr -a gp  git push
    abbr -a gl  git pull
    abbr -a gd  git diff
    abbr -a gco git checkout

    # — Gaming —
    # `jeu <commande>` lance n'importe quoi avec gamemode + MangoHud
    function jeu --description 'Lance une commande avec gamemode et MangoHud'
        gamemoderun mangohud $argv
    end

    command -q starship; and starship init fish | source
    command -q zoxide;   and zoxide init fish --cmd cd | source
    command -q fzf;      and fzf --fish | source

    # petit fastfetch à l'ouverture (désactive avec : set -U MOCHI_NO_FETCH 1)
    if not set -q MOCHI_NO_FETCH; and command -q fastfetch; and test $COLUMNS -ge 70
        fastfetch
    end
end
