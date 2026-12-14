#!/bin/sh

# Warn if the Mac is on the home Wi-Fi using a private (randomized) MAC address.
#
# The UniFi VPN policy route matches this Mac by its hardware MAC address. With
# a private address the rule doesn't match, and traffic silently goes out the
# normal WAN instead of Mullvad.

# The home network is recognized by its DHCP lease (the SSID is redacted).
HOME_ROUTER="192.168.1.1"
HOME_DOMAIN="home"

# Pad each octet to two digits (ipconfig drops leading zeros) and lowercase it.
normalize_mac() {
  echo "$1" | tr 'A-F' 'a-f' | awk -F: '{
    for (i = 1; i <= NF; i++) printf "%s%s", (i > 1 ? ":" : ""), (length($i) == 1 ? "0" $i : $i)
    print ""
  }'
}

device=$(networksetup -listallhardwareports | awk '/^Hardware Port: Wi-Fi$/ { getline; print $2 }')
[ -n "$device" ] || exit 0

# Not connected or no DHCP lease: nothing to check.
packet=$(ipconfig getpacket "$device" 2>/dev/null) || exit 0

router=$(echo "$packet" | sed -n 's/^router (ip_mult): {\([^,}]*\).*/\1/p')
domain=$(echo "$packet" | sed -n 's/^domain_name (string): //p')
[ "$router" = "$HOME_ROUTER" ] && [ "$domain" = "$HOME_DOMAIN" ] || exit 0

current=$(normalize_mac "$(echo "$packet" | sed -n 's/^chaddr = //p')")
hardware=$(normalize_mac "$(networksetup -getmacaddress "$device" | awk '{ print $3 }')")

if [ "$current" != "$hardware" ]; then
  cat <<EOF

WARNING: Wi-Fi is using a private MAC address on the home network.
  Current:  $current
  Hardware: $hardware
The UniFi VPN policy route won't match this Mac, so traffic won't use Mullvad.
To fix: System Settings > Wi-Fi > ... next to the network > Forget This Network,
rejoin, then set Private Wi-Fi Address to Off in Details.

EOF
  exit 1
fi
