FROM ruby:3.3-bookworm

COPY --from=node:24-bookworm-slim /usr/local/bin/node /usr/local/bin/node

WORKDIR /usr/src/app

# Keep Linux gems and configuration outside the bind-mounted working tree.
ENV BUNDLE_APP_CONFIG=/usr/local/bundle \
    BUNDLE_PATH=/usr/local/bundle \
    BUNDLE_FROZEN=true
RUN groupadd -g 1000 vscode && useradd -m -u 1000 -g vscode vscode \
    && chown vscode:vscode /usr/src/app /usr/local/bundle

COPY --chown=vscode:vscode Gemfile Gemfile.lock ./
USER vscode
RUN gem install --no-document bundler -v "$(awk '/^BUNDLED WITH$/ {getline; print $1}' Gemfile.lock)" \
    && bundle install

CMD ["bundle", "exec", "jekyll", "serve", "-w", "--config", "_config.yml,_config_docker.yml", "--destination", "/tmp/jekyll-preview"]
