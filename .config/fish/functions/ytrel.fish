function ytrel --description 'ytrel URL_CHAINE GENRE [ARTISTE]'
    set -l artist '%(playlist_uploader)s'
    set -q argv[3]; and set artist $argv[3]
    ~/.dotfiles/scripts/download/yt-dlp --flat-playlist \
        --print "ytmusic -P -n -m 4 -g $argv[2] -a \"$artist\" -A \"%(title)s\" \"%(url)s\"" \
        "$argv[1]/releases"
end