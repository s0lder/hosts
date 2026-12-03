#!/usr/bin/env bash

echo bruh

# get the system's DNS server
RESOLVECTL=$(resolvectl status)
REGEX="Current DNS Server: (([0-9]{1,3}\.){3}[0-9]{1,3})"

if [[ ! $RESOLVECTL =~ $REGEX ]]; then
	echo "Output doesn't match." >&2
	exit
fi

DNS="${BASH_REMATCH[1]}"

while read -r IP NAME REST; do
	if [[ "${IP:0:1}" = "#" ]] || [[ -z "$IP" ]] || [[ "$NAME" = "localhost" ]]; then
		continue
	fi

	FOUND_FLAG=0
	NAME_FLAG=0
	
	while read -r TYPE NS_ADDRESS; do
		if [[ "$TYPE" = "Name:" ]]; then
			NAME_FLAG=1
		fi

		if [[ "$TYPE" = "Address:" ]] && [[ "$NAME_FLAG" = "1" ]]; then
			if [[ "$IP" = "$NS_ADDRESS" ]]; then
				FOUND_FLAG=1
				break
			fi
			NAME_FLAG=0
		fi
	done < <(nslookup "$NAME" "$DNS")

	if [[ "$FOUND_FLAG" = "0" ]]; then
		echo "Bogus IP for $NAME in /etc/hosts!"
	fi
done < /etc/hosts
