#!/bin/bash

check_ip() {
    local name="$1"
    local ip="$2"
    local dns="$3"
    local addresses

    addresses=$(nslookup "$name" "$dns" |
        awk '$1 == "Address:" && $2 !~ /#/ { print $2 }')

    [ -z "$addresses" ] && return

    if ! grep -Fxiq -- "$ip" <<< "$addresses"; then
        echo "Bogus IP for $name in /etc/hosts!"
    fi
}

cat /etc/hosts | while read -r ip names; do
    [[ -z "$ip" || "$ip" == \#* ]] && continue

    for name in ${names%%#*}; do
        check_ip "$name" "$ip" 8.8.8.8
    done
done
