#!/usr/bin/env bash
# Verify the detached signature and every checksum in SHA256SUMS.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
openssl dgst -sha256 -verify signing.pub -signature SHA256SUMS.sig SHA256SUMS
sha256sum -c SHA256SUMS
