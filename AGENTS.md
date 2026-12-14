# AGENTS.md

Jianlei Yang’s academic homepage is a static Jekyll site. The templates are adapted from Academic Pages and Minimal Mistakes.

## Local workflow

Run commands from the repository root. Use Ruby 3.3.x with Bundler. The exact Ruby version is in `.ruby-version`.

```bash
./setup.sh
./preview.sh start
./build.sh
```

- The preview serves <http://localhost:4000/> from `local/preview/`. Use `./preview.sh status`, `./preview.sh logs` and `./preview.sh stop` to manage it. Run `./preview.sh restart` after changing `_config.yml`.
- `./build.sh` builds and checks the production site in `_site/`. Edit the sources and leave both output directories to Jekyll.
- For a container preview, use `docker compose up --build` with port 4000 available.

## Where to edit

- `_config.yml` contains site and author settings. `_data/navigation.yml` defines the header menu. `_data/profiles.yml` maps author links to sidebar labels and icons and supplies the homepage’s structured data.
- `_pages/` contains the main pages. Edit structured entries in `_data/` and course records in `_teaching/`.
- Edit `_pages/papers.json` and run `python3 scripts/generate_publications_md.py` to regenerate `_pages/publications.md` and `_data/paper_links.json`. Review all three files together.
- News on the homepage, archive and RSS feed comes from `_data/news.yml`. Software entries live in `_data/code_projects.yml`.
- Edit Liquid templates in `_layouts/` and `_includes/`. Site-specific styles live in `_sass/_custom.scss`. The Sass entry point is `assets/css/main.scss`.
- Research and Projects share `_includes/research-topic.html` and SVG diagrams in `images/topics/`.

## JavaScript

For JavaScript work use the Node.js version in `.nvmrc`. Install dependencies with `./setup.sh --js`. After editing `assets/js/_main.js` or `assets/js/plugins/navigation.js`, rebuild the tracked bundle.

```bash
source scripts/env.sh
npm run build:js
node --check assets/js/main.min.js
```

Keep `Gemfile.lock` and `package-lock.json` with their dependency changes. The checks in [build.yml](.github/workflows/build.yml) cover generated publications, the JavaScript bundle and production builds at the root and under `/faculty`. Check visual changes in a browser on phones, tablets and desktops in both light and dark modes.

See [README.md](README.md) for environment setup and [CODEX.md](CODEX.md) for content sources and verification details.
