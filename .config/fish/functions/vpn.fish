function vpn --description 'WireGuard: vpn [up|down] [nom]'
    set -l name srv-01
    test (count $argv) -ge 2; and set name $argv[2]

    switch "$argv[1]"
        case up
            nmcli connection up $name; and curl -s ifconfig.me; and echo
        case down
            nmcli connection down $name
        case '*'
            nmcli -t -f NAME,TYPE connection show --active | string match '*wireguard*'
            or echo "VPN off"
    end
end