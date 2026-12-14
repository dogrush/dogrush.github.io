#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$ROOT_DIR"

SITE_URL="${SITE_URL:-https://dogrush.github.io}"
BASEURL="${BASEURL:-}"
BUILD_DESTINATION="${BUILD_DESTINATION:-_site}"
CLEAN_DESTINATION="${CLEAN_DESTINATION:-1}"
STRICT="${STRICT:-1}"
JEKYLL_ENV="${JEKYLL_ENV:-production}"
EXTRA_JEKYLL_ARGS="${EXTRA_JEKYLL_ARGS:-}"
BUILD_TMPDIR=""

cleanup() {
  if [[ -n "$BUILD_TMPDIR" ]]; then
    rm -f "$BUILD_TMPDIR/config.yml"
    rmdir "$BUILD_TMPDIR"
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

  validate_config_value "SITE_URL" "$SITE_URL"
  validate_config_value "BASEURL" "$BASEURL"
}

prepare_destination() {
  # Jekyll can remove stale files even when the explicit clean step is off.
  local requested="$BUILD_DESTINATION"
  [[ "$requested" != -* && "/$requested/" != */../* && ! -L "${requested%/}" ]] ||
    fail "Unsafe output path: $requested"
  mkdir -p "$requested"
  BUILD_DESTINATION="$(cd "$requested" && pwd -P)"
  if [[ "$BUILD_DESTINATION" != "$ROOT_DIR/_site" ]]; then
    local tmp_root system_tmp
    tmp_root="$(cd /tmp && pwd -P)"
    system_tmp="$(cd "${TMPDIR:-/tmp}" && pwd -P)"
    case "$BUILD_DESTINATION/" in
      "$ROOT_DIR"/.build/*/) ;;
      "$ROOT_DIR"/*) fail "Use _site or a dedicated directory below .build/" ;;
      "$tmp_root"/*/|"$system_tmp"/*/) ;;
      *) [[ "$CLEAN_DESTINATION" == 0 ]] || fail "Use a dedicated temporary output directory" ;;
    esac
    [[ "$BUILD_DESTINATION" != / && "$ROOT_DIR/" != "$BUILD_DESTINATION/"* ]] ||
      fail "Refusing to build into a parent of this project"
    if [[ ! -f "$BUILD_DESTINATION/.dogrush-build" && -n "$(ls -A "$BUILD_DESTINATION")" ]]; then
      fail "Use a new or empty directory for a custom build: $BUILD_DESTINATION"
    fi
  fi

  if [[ "$CLEAN_DESTINATION" == 1 ]]; then
    echo "Cleaning destination: $BUILD_DESTINATION"
    find "$BUILD_DESTINATION" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
  fi
}

build_site() {
  BUILD_TMPDIR="$(mktemp -d "${TMPDIR:-/tmp}/dogrush-build.XXXXXXXX")"
  local build_config="$BUILD_TMPDIR/config.yml"
  {
    printf "url: '%s'\n" "$SITE_URL"
    printf "baseurl: '%s'\n" "$BASEURL"
  } > "$build_config"

  build_args=(build --destination "$BUILD_DESTINATION" --config "_config.yml,$build_config")

  if [[ -n "$EXTRA_JEKYLL_ARGS" ]]; then
    # shellcheck disable=SC2206
    extra_args=( $EXTRA_JEKYLL_ARGS )
    for arg in "${extra_args[@]}"; do
      case "$arg" in
        -d*|--destination*) fail "Set BUILD_DESTINATION for the build output" ;;
      esac
    done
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

  for required in index.html 404.html feed.xml sitemap.xml robots.txt assets/css/main.css assets/js/main.min.js \
    {research,project,publications,code,teaching,news}/index.html; do
    [[ -s "$BUILD_DESTINATION/$required" ]] || fail "Missing required output: $required"
  done

  unexpected=(
    .build
    _pages/papers.json
    papers.json
    assets/js/_main.js
    assets/js/plugins
    CHECK.md
    CONTRIBUTING.md
    Dockerfile
    docker-compose.yaml
    CODEX.md
    AGENTS.md
    CLAUDE.md
    README.md
    Gemfile
    Gemfile.lock
    package.json
    package-lock.json
    node_modules
    vendor
    local
    scripts
    build.sh
    preview.sh
    setup.sh
  )

  for path in "${unexpected[@]}"; do
    [[ ! -e "$BUILD_DESTINATION/$path" ]] || fail "Unexpected maintenance file in build output: $path"
  done

  if find "$BUILD_DESTINATION" \( -name 'cv.json' -o -name '*json_cv*' \) | grep . >/dev/null; then
    fail "Unexpected CV artifact found in build output."
  fi

  bundle exec ruby scripts/check_site.rb "$BUILD_DESTINATION" "$SITE_URL" "$BASEURL"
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
[[ -r scripts/env.sh && -f Gemfile.lock ]] || fail "Missing scripts/env.sh or Gemfile.lock. Check the source checkout."
source scripts/env.sh || fail "Could not load the Ruby environment."
bundle check >/dev/null || fail "Missing Jekyll dependencies. Run ./setup.sh first."
prepare_destination
build_site
if [[ "$BUILD_DESTINATION" != "$ROOT_DIR/_site" ]]; then
  touch "$BUILD_DESTINATION/.dogrush-build"
fi
check_output

echo "Build complete: $BUILD_DESTINATION"
