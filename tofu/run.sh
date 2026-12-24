#!/usr/bin/env bash
set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
acct="dfe0ebe64d7d3b700579c1c22ea3c4b6"
zone="b275906925f5101a9af8483237748358"
expires="$(date -u -v+15M +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || date -u -d '+15 minutes' +%Y-%m-%dT%H:%M:%SZ)"

policies="$(cat <<EOF
[
  {
    "effect": "allow",
    "permission_groups": [
      {"id": "e247aedd66bd41cc9193af0213416666"},
      {"id": "8d28297797f24fb8a0c332fe0866ec89"},
      {"id": "5272e56105d04b5897466995b9bd4643"},
      {"id": "e4589eb09e63436686cd64252a3aebeb"}
    ],
    "resources": {"com.cloudflare.api.account.${acct}": "*"}
  },
  {
    "effect": "allow",
    "permission_groups": [
      {"id": "82e64a83756745bbbb1c9c2701bf816b"},
      {"id": "4755a26eedb94da69e1066d98aa820be"},
      {"id": "1b600d9d8062443e986a973f097e728a"},
      {"id": "79b3ec0d10ce4148a8f8bdc0cc5f97f2"},
      {"id": "c8fed203ed3043cba015a93ad1616f1f"}
    ],
    "resources": {"com.cloudflare.api.account.zone.${zone}": "*"}
  }
]
EOF
)"

resp="$(cf -q user tokens create --name tmp-tofu --expires-on "${expires}" --policies "${policies}")"
tok_id="$(printf '%s' "${resp}" | jq -r '.id')"
CLOUDFLARE_API_TOKEN="$(printf '%s' "${resp}" | jq -r '.value')"
export CLOUDFLARE_API_TOKEN
unset resp

cleanup() {
  unset CLOUDFLARE_API_TOKEN
  [[ -n "${tok_id:-}" && "${tok_id}" != "null" ]] && cf -q user tokens delete "${tok_id}" -f >/dev/null || true
}
trap cleanup EXIT

tofu -chdir="${dir}" "${@:-plan}"
