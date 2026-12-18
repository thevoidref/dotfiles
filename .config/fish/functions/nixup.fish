function nixup --description "MAJ packages : flake update + rebuild + push du lock"
    set -l d ~/Code/Nixos/main
    git -C $d pull --rebase --autostash; or return
    nix flake update --flake $d; or return
    if not sudo nixos-rebuild switch --flake $d
        echo "Echec : retour au lock precedent"
        git -C $d restore flake.lock
        return 1
    end
    git -C $d diff --quiet HEAD -- flake.lock; and return
    git -C $d commit -m "flake update" -- flake.lock
    and git -C $d push
end
