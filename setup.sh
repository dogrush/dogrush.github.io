#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
case "${1:-}" in
  ""|--js) ;;
  *) echo "Usage: ./setup.sh [--js]" >&2; exit 2 ;;
esac
[[ -r scripts/env.sh ]] || { echo "Missing scripts/env.sh" >&2; exit 1; }
source scripts/env.sh

ruby --version
bundle config set --local path vendor/bundle
if [[ "$OSTYPE" == darwin* ]] && command -v brew >/dev/null 2>&1; then
  # Native gem builds need to find OpenSSL even without pkg-config.
  if openssl_prefix="$(brew --prefix openssl 2>/dev/null)" && [[ -f "$openssl_prefix/include/openssl/ssl.h" ]]; then
    bundle config set --local build.openssl "--with-openssl-dir=$openssl_prefix"
  fi
fi
bundle install
bundle exec jekyll --version

if [[ "${1:-}" == --js ]]; then
  if ! command -v npm >/dev/null 2>&1; then
    echo "Install Node.js and npm first. See .nvmrc for the recommended Node.js version." >&2
    exit 1
  fi
  npm ci --ignore-scripts
fi
