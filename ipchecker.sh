#!/bin/bash

cat /etc/hosts | while read -r ip names; do
    # Skip blank lines and comments.
    [[ -z "$ip" || "$ip" == \#* ]] && continue

    # Check each hostname before any inline comment.
    for name in ${names%%#*}; do
        addresses=$(nslookup "$name" 8.8.8.8 |
            awk '$1 == "Address:" && $2 !~ /#/ { print $2 }')

        # Skip names that have no DNS answer.
        [ -z "$addresses" ] && continue

        if ! grep -Fxiq -- "$ip" <<< "$addresses"; then
            echo "Bogus IP for $name in /etc/hosts!"
        fi
    done
done
