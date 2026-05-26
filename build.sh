#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

SITE_URL="${SITE_URL:-https://dogrush.github.io}"
BASEURL="${BASEURL:-}"
BUILD_DESTINATION="${BUILD_DESTINATION:-_site}"
CLEAN_DESTINATION="${CLEAN_DESTINATION:-1}"
STRICT="${STRICT:-1}"
JEKYLL_ENV="${JEKYLL_ENV:-production}"
EXTRA_JEKYLL_ARGS="${EXTRA_JEKYLL_ARGS:-}"
BUILD_CONFIG=""

cleanup() {
  if [[ -n "$BUILD_CONFIG" && -f "$BUILD_CONFIG" ]]; then
    rm -f "$BUILD_CONFIG"
  fi
}
trap cleanup EXIT

usage() {
  cat <<USAGE
Usage: $(basename "$0")

Build the production static site with explicit, reviewable settings.

Environment:
  SITE_URL            Production URL, no trailing slash preferred (default: https://dogrush.github.io)
  BASEURL             Site base path for project pages (default: empty)
  BUILD_DESTINATION   Output directory (default: _site)
  CLEAN_DESTINATION   Clean before building, 1 or 0 (default: 1)
  STRICT              Run post-build checks, 1 or 0 (default: 1)
  JEKYLL_ENV          Jekyll environment (default: production)
  EXTRA_JEKYLL_ARGS   Extra flags passed to jekyll build

Examples:
  ./build.sh
  SITE_URL=https://dogrush.github.io BASEURL= ./build.sh
  BUILD_DESTINATION=/tmp/dogrush-build CLEAN_DESTINATION=0 ./build.sh
  EXTRA_JEKYLL_ARGS="--future" ./build.sh
USAGE
}

fail() {
  echo "Error: $*" >&2
  exit 1
}

validate_config_value() {
  local name="$1"
  local value="$2"

  if [[ "$value" == *"'"* || "$value" == *$'\n'* || "$value" == *$'\r'* ]]; then
    fail "$name contains a quote or newline that cannot be safely written to the temporary Jekyll config."
  fi
}

confirm_settings() {
  cat <<SETTINGS
Production build settings:
  SITE_URL:          $SITE_URL
  BASEURL:           ${BASEURL:-<empty>}
  BUILD_DESTINATION: $BUILD_DESTINATION
  CLEAN_DESTINATION: $CLEAN_DESTINATION
  STRICT:            $STRICT
  JEKYLL_ENV:        $JEKYLL_ENV
  EXTRA_JEKYLL_ARGS: ${EXTRA_JEKYLL_ARGS:-<none>}
SETTINGS

  if [[ "$SITE_URL" != https://* ]]; then
    fail "SITE_URL should be an https:// URL for production. Override SITE_URL only if you are intentionally testing."
  fi

  if [[ "$BUILD_DESTINATION" == "/" || "$BUILD_DESTINATION" == "." || "$BUILD_DESTINATION" == "$ROOT_DIR" ]]; then
    fail "Refusing unsafe BUILD_DESTINATION: $BUILD_DESTINATION"
  fi
}

clean_destination() {
  if [[ "$CLEAN_DESTINATION" != "1" ]]; then
    echo "Skipping clean step."
    return
  fi

  mkdir -p "$BUILD_DESTINATION"

  if [[ -d "$BUILD_DESTINATION" ]]; then
    case "$BUILD_DESTINATION" in
      _site|"$ROOT_DIR"/_site|/tmp/*|"$ROOT_DIR"/.build/*)
        echo "Cleaning destination: $BUILD_DESTINATION"
        find "$BUILD_DESTINATION" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
        ;;
      *)
        fail "Refusing to clean custom destination outside /tmp, _site, or .build: $BUILD_DESTINATION"
        ;;
    esac
  fi
}

build_site() {
  validate_config_value "SITE_URL" "$SITE_URL"
  validate_config_value "BASEURL" "$BASEURL"

  BUILD_CONFIG="$(mktemp /tmp/dogrush-jekyll-config.XXXXXX.yml)"
  {
    printf "url: '%s'\n" "$SITE_URL"
    printf "baseurl: '%s'\n" "$BASEURL"
  } > "$BUILD_CONFIG"

  build_args=(build --destination "$BUILD_DESTINATION" --config "_config.yml,$BUILD_CONFIG")

  if [[ -n "$EXTRA_JEKYLL_ARGS" ]]; then
    # shellcheck disable=SC2206
    extra_args=( $EXTRA_JEKYLL_ARGS )
    build_args+=("${extra_args[@]}")
  fi

  echo "Running: JEKYLL_ENV=$JEKYLL_ENV bundle exec jekyll ${build_args[*]}"
  JEKYLL_ENV="$JEKYLL_ENV" bundle exec jekyll "${build_args[@]}"
}

check_output() {
  [[ "$STRICT" == "1" ]] || {
    echo "Skipping strict checks."
    return
  }

  echo "Running post-build checks ..."

  for required in index.html sitemap.xml robots.txt; do
    [[ -f "$BUILD_DESTINATION/$required" ]] || fail "Missing required output: $required"
  done

  unexpected=(
    CHECK.md
    CODEX.md
    AGENTS.md
    CLAUDE.md
    README.md
    Gemfile
    Gemfile.lock
    build.sh
    preview.sh
  )

  for path in "${unexpected[@]}"; do
    [[ ! -e "$BUILD_DESTINATION/$path" ]] || fail "Unexpected maintenance file in build output: $path"
  done

  if find "$BUILD_DESTINATION" \( -name 'cv.json' -o -name '*json_cv*' \) | grep -q .; then
    fail "Unexpected CV artifact found in build output."
  fi

  if grep -R --include='*.html' -n '\.\./images' "$BUILD_DESTINATION" >/tmp/dogrush-build-relative-images.txt 2>/dev/null; then
    cat /tmp/dogrush-build-relative-images.txt >&2
    fail "Generated HTML still contains ../images references."
  fi

  echo "Post-build checks passed."
}

case "${1:-}" in
  -h|--help|help)
    usage
    exit 0
    ;;
  "")
    ;;
  *)
    usage
    exit 1
    ;;
esac

confirm_settings
clean_destination
build_site
check_output

echo "Build complete: $BUILD_DESTINATION"
