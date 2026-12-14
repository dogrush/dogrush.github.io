# Source this file from the repository root in Bash or Zsh.
# Prefer an active Ruby version manager, falling back to Homebrew on macOS.
if ! ruby -e 'exit RUBY_VERSION.start_with?("3.3.")' 2>/dev/null; then
  if command -v brew >/dev/null 2>&1 && ruby_prefix="$(brew --prefix ruby@3.3 2>/dev/null)" && [[ -x "$ruby_prefix/bin/ruby" ]]; then
    export PATH="$ruby_prefix/bin:$PATH"
  else
    echo "Ruby 3.3 is required. Install the version in .ruby-version or run 'brew install ruby@3.3' on macOS." >&2
    return 1
  fi
  unset ruby_prefix
fi

if [[ -x "$PWD/local/node/bin/node" ]]; then
  export PATH="$PWD/local/node/bin:$PATH"
fi
