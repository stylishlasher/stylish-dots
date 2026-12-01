#!/usr/bin/env bash
# Sign a SHA-256 manifest of every tracked file in the repository.
# The bootstrap bundle (bundle.sha256) still covers only the files that are
# downloaded by install/install.sh; this manifest covers the whole repo.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

KEY="${STYLISH_SIGNING_KEY:-$HOME/.local/share/stylish-dots/signing.key}"
[[ -f "$KEY" ]] || { echo "No signing key: $KEY" >&2; exit 1; }

# Signature artifacts and generated bundle files are not part of the manifest.
EXCLUDE='^(SHA256SUMS|SHA256SUMS\.sig|signing\.pub|bundle\.sha256|bundle\.sha256\.sig|bundle\.pub)$'

git ls-files -z \
    | grep -zvE "$EXCLUDE" \
    | sort -z \
    | xargs -0 sha256sum > SHA256SUMS

openssl dgst -sha256 -sign "$KEY" -out SHA256SUMS.sig SHA256SUMS
openssl pkey -in "$KEY" -pubout -out signing.pub
echo "OK: SHA256SUMS ($(wc -l < SHA256SUMS) files), SHA256SUMS.sig, signing.pub"
