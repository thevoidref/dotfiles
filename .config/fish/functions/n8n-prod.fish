function n8n-prod
    ssh -fN srv-01-n8n; and xdg-open http://localhost:5690
end

function wireguard-prod
    ssh -fN srv-01-wireguard; and xdg-open http://localhost:51821
end