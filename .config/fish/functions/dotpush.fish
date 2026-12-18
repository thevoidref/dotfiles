function dotpush --description 'dotpush MESSAGE : commit + pull + push des dotfiles'
    set -l msg (string join ' ' -- $argv)
    test -n "$msg"; or set msg update
    git -C ~/.dotfiles add -A
    git -C ~/.dotfiles diff --cached --quiet
    or git -C ~/.dotfiles commit -m "$(uname -n): $msg"
    or return
    git -C ~/.dotfiles pull --rebase
    and git -C ~/.dotfiles push
end
