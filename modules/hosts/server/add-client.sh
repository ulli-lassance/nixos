#!/usr/bin/env bash
set -euo pipefail

# Home WireGuard gateway settings.
tunnel=wg0
tunnel_prefix=10.100.0
gateway_ip=$tunnel_prefix.1
endpoint=vpn.lassance.net.br:51820
lan_subnet=192.168.15.0/24

usage() {
  printf 'Usage: run0 bash %s <client-name> <unused-ip-last-octet>\n' "$0"
  printf 'Example: run0 bash %s ipad 3\n' "$0"
}

fail() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

if [[ $# == 1 && ( $1 == -h || $1 == --help ) ]]; then
  usage
  exit 0
fi
if [[ $# != 2 ]]; then
  usage >&2
  exit 1
fi

name=$1
octet=$2
[[ $name =~ ^[a-zA-Z0-9][a-zA-Z0-9_-]*$ ]] || fail "Use letters, digits, hyphens or underscores for the client name."
[[ $octet =~ ^[1-9][0-9]{0,2}$ ]] && (( octet <= 254 )) ||
  fail "The last octet must be between 1 and 254."

client_ip=$tunnel_prefix.$octet
[[ $client_ip != "$gateway_ip" ]] || fail "$client_ip is the gateway address."

if ! server_public_key=$(wg show "$tunnel" public-key) || [[ -z $server_public_key ]]; then
  fail "Could not read the public key for $tunnel. Run this on the server with the gateway up."
fi
client_private_key=$(wg genkey)
client_public_key=$(printf '%s\n' "$client_private_key" | wg pubkey)

cat <<EOF
Add this peer to the $tunnel peer list in
modules/hosts/server/vpn.nix, then rebuild the server to enable it:

        {
          # $name
          publicKey = "$client_public_key";
          allowedIPs = [ "$client_ip/32" ];
        }

EOF

client_config=$(cat <<EOF
[Interface]
PrivateKey = $client_private_key
Address = $client_ip/32
DNS = $gateway_ip

[Peer]
PublicKey = $server_public_key
Endpoint = $endpoint
AllowedIPs = $tunnel_prefix.0/24, $lan_subnet
PersistentKeepalive = 25
EOF
)

printf 'Scan the QR code or copy the config below. Both contain the client private key.\n\n'
if ! printf '%s\n' "$client_config" | qrencode -t ansiutf8; then
  printf 'Could not render the QR code; use the config below.\n' >&2
fi
printf '\n%s\n' "$client_config"
