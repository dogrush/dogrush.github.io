# Jianlei Yang Homepage

This repository contains the static personal academic website for **Jianlei Yang** at Beihang University.

The site is built with Jekyll and the Academic Pages / Minimal Mistakes theme structure. The repository contains the theme templates directly, rather than depending on a vendored gem theme.

## Technology Stack

- **Static site generator:** Jekyll
- **Theme/system:** Academic Pages, forked from Minimal Mistakes
- **Configuration format:** YAML in `_config.yml`
- **Content format:** Markdown and HTML with YAML front matter
- **Styling:** SCSS under `_sass/`, compiled through `assets/css/main.scss`
- **Templates:** Liquid layouts and includes under `_layouts/` and `_includes/`
- **Static assets:** Images, fonts, CSS, and JavaScript under `images/` and `assets/`
- **Generated output:** `_site/`

There is no frontend framework, backend service, database, CI workflow, or application server in this repository. The output is a static site generated into `_site/`.

## Repository Structure

```text
.
|-- _config.yml              # Site, author, plugin, collection, Sass, and output settings
|-- _data/                   # Navigation, UI text, and page data
|   |-- navigation.yml       # Header navigation menu
|   |-- ui-text.yml          # Theme UI strings
|   |-- experience.yml       # Homepage work/education entries
|   |-- research.yml         # Research overview cards
|   |-- projects.yml         # Project cards
|   `-- code_projects.yml    # Code page cards
|-- _pages/                  # Main site pages
|   |-- about.md             # Homepage and /about redirects
|   |-- research.md          # Research overview
|   |-- publications.md      # Rendered publications list
|   |-- papers.json          # Publication source data
|   |-- project.md           # Project overview
|   |-- code.md              # Code and open-source projects
|   |-- news.md              # Archived news
|   `-- teaching.html        # Teaching index
|-- _teaching/               # Teaching collection entries
|-- _layouts/                # Layout templates
|-- _includes/               # Reusable Liquid partials
|-- _sass/                   # Theme and custom SCSS
|-- assets/                  # CSS entrypoint, JavaScript, fonts, and icon fonts
|-- images/                  # Profile photo, favicons, research images, project icons
|-- scripts/                 # Publications generation helpers
|-- _site/                   # Generated output; do not edit by hand
|-- Gemfile                  # Ruby dependencies, including github-pages
|-- package.json             # JS minification helper scripts
|-- docker-compose.yaml      # Optional containerized Jekyll preview
|-- preview.sh               # Managed local Jekyll preview helper
|-- build.sh                 # Production build and validation helper
|-- README.md                # User-facing project guide
`-- CHECK.md                 # Current health-check report
```

## Important Project Files

- `_config.yml`
  - Defines site metadata, `url`, `baseurl`, author sidebar content, plugins, include/exclude rules, Sass options, collections, and defaults.
- `_data/navigation.yml`
  - Defines the top navigation items: About, Research, Publications, Projects, Code, Teaching, and News.
- `_pages/about.md`
  - Homepage content at `/`, with redirects from `/about/` and `/about.html`.
- `_pages/publications.md`
  - Public-facing publication list generated from `_pages/papers.json`.
- `_pages/papers.json`
  - Structured publication source data used by `scripts/generate_publications_md.py`.
- `_data/experience.yml`, `_data/research.yml`, `_data/projects.yml`, `_data/code_projects.yml`
  - Structured content used by the homepage, Research, Projects, and Code pages.
- `_includes/experience-table.html`, `_includes/research-direction.html`, `_includes/project-card.html`
  - Shared presentation components for page content cards and the experience table.
- `_teaching/`
  - Teaching collection entries rendered under `/teaching/<path>/`.
- `_sass/_custom.scss`
  - Main site-specific style overrides.
- `assets/js/_main.js`
  - Source JavaScript for the bundled/minified `assets/js/main.min.js`.
- `images/profile.jpg`
  - Author avatar used by the sidebar through `_config.yml`.
- `preview.sh`
  - Starts, stops, and monitors a background `bundle exec jekyll serve` process.
- `build.sh`
  - Runs production builds with explicit URL/baseurl/destination settings and post-build checks.

## Prerequisites

Install:

1. **Ruby**
   - Required by Jekyll and Bundler.
2. **Bundler**
   - Used to install and run the Ruby gems in `Gemfile`.
3. **Node.js and npm**
   - Only required when editing `assets/js/_main.js` and rebuilding `assets/js/main.min.js`.

Recommended setup:

```bash
bundle install
npm install
```

The `Gemfile` includes `github-pages`, so local builds should stay close to GitHub Pages behavior. It also includes `webrick`, which is needed by newer Ruby versions when running Jekyll locally.

## Local Development

Start the development server:

```bash
bundle exec jekyll serve -l -H localhost
```

Then open:

```text
http://localhost:4000/
```

The helper script manages a background server and log file:

```bash
./preview.sh start
./preview.sh status
./preview.sh logs
./preview.sh stop
```

Optional environment variables:

```bash
HOST=localhost PORT=4001 LIVE_RELOAD=0 ./preview.sh start
```

Changes to Markdown, layouts, includes, styles, and most assets are regenerated automatically while serving. Changes to `_config.yml` require restarting Jekyll.

## Production Build

Build the static site into `_site/` with production checks:

```bash
./build.sh
```

Important settings:

- `SITE_URL`, default `https://dogrush.github.io`
- `BASEURL`, default empty
- `BUILD_DESTINATION`, default `_site`
- `CLEAN_DESTINATION`, default `1`
- `STRICT`, default `1`
- `JEKYLL_ENV`, default `production`
- `EXTRA_JEKYLL_ARGS`, default empty

Direct Jekyll builds are still useful for debugging:

```bash
bundle exec jekyll build
```

This was verified on 2026-05-26 and completed successfully in the current workspace. In the sandboxed environment, Bundler printed that `/home/jianlei` was not writable and used a temporary `/tmp` home; that warning did not prevent the build.

For GitHub Pages-style verification, prefer:

```bash
bundle exec jekyll build
git status
git diff
```

## Generated Output

`_site/` is generated output. Do not hand-edit files under `_site/`; edit the corresponding source in `_pages/`, `_teaching/`, `_layouts/`, `_includes/`, `_sass/`, `assets/`, or `images/`, then rebuild.

At the time of this audit, `_site/` is present in the workspace and is regenerated by `bundle exec jekyll build`.

## Recommended Local Workflow

1. Pull the latest code.
2. Install/update dependencies:

   ```bash
   bundle install
   ```

3. Start a local preview:

   ```bash
   bundle exec jekyll serve -l -H localhost
   ```

4. Edit content, templates, styles, or assets.
5. Check the browser at `http://localhost:4000/`.
6. Run a production-style build:

   ```bash
   ./build.sh
   ```

7. Inspect `git status` and `git diff`.

## Content Editing Guide

### Update Site Metadata or Sidebar

Edit `_config.yml`.

Common fields:

- `title`
- `name`
- `description`
- `url`
- `baseurl`
- `author.avatar`
- `author.name`
- `author.bio`
- `author.email`
- academic profile links such as `googlescholar`, `dblp`, `orcid`, and `researchgate`

Restart Jekyll after changing `_config.yml`.

### Update Navigation

Edit:

```text
_data/navigation.yml
```

Each item has a `title` and `url`. Removing an item from navigation does not remove the page from the generated site if the source page still exists and is included by Jekyll.

### Update About, Research, Projects, Code, or News

Edit the relevant file under `_pages/`.

Front matter controls URL and page behavior:

```yaml
---
permalink: /research/
title: "Research Overview"
author_profile: true
---
```

Most pages use the `single` layout from defaults in `_config.yml`.

### Update Publications

The structured source is:

```text
_pages/papers.json
```

Regenerate:

```bash
python3 scripts/generate_publications_md.py
```

The generated page is:

```text
_pages/publications.md
```

Review the generated diff carefully for publication facts. The generator preserves the public page's Google Scholar and DBLP introductory links.

### Update Teaching

Teaching entries live in:

```text
_teaching/
```

The collection is configured in `_config.yml`:

```yaml
collections:
  teaching:
    output: true
    permalink: /:collection/:path/
```

The teaching index is:

```text
_pages/teaching.html
```

### Update JavaScript

Edit:

```text
assets/js/_main.js
```

Then rebuild the minified bundle:

```bash
npm run build:js
```

Generated bundle:

```text
assets/js/main.min.js
```

Do not edit `assets/js/main.min.js` directly unless doing a mechanical emergency patch.

### Update Styling

Prefer site-specific changes in:

```text
_sass/_custom.scss
```

Other theme SCSS files under `_sass/` are local to this repository, but broad changes there can affect layout globally. Keep style edits focused and verify across the main pages.

### Asset Placement Rules

- Put page illustrations, profile image, favicons, and project/research SVGs in `images/`.
- Put theme JavaScript, CSS entrypoints, and fonts under `assets/`.
- Use stable lowercase descriptive filenames for new assets.
- Keep images reasonably small for GitHub Pages delivery.
- Reference root-relative assets as `/images/<name>` when possible; relative paths such as `../images/...` can be fragile if a permalink changes.

## Debugging

### Clean Build

```bash
bundle exec jekyll build
```

### Serve Without LiveReload

```bash
bundle exec jekyll serve -H localhost --no-watch
```

or:

```bash
LIVE_RELOAD=0 ./preview.sh start
```

### Common Failure: Missing Gems

Run:

```bash
bundle install
```

Then use `bundle exec` so the versions from `Gemfile.lock` are used.

### Common Failure: Config Changes Not Showing

Restart the Jekyll server. `_config.yml` is not reloaded automatically by `jekyll serve`.

### Common Failure: Generated Files Appearing in `_site/`

Check `_config.yml` `exclude:` first. The current config excludes `CHECK.md`, `CODEX.md`, `build.sh`, and `preview.sh`. If those files still appear under an existing `_site/`, they are likely stale output from an earlier build. Verify with a fresh destination:

```bash
bundle exec jekyll build --destination /tmp/dogrush-jekyll-check
```

## Current Maintenance Notes

- The site uses `url: "https://dogrush.github.io"` and an empty `baseurl`, appropriate for a user GitHub Pages site.
- `future: true` is enabled, so future-dated content may appear in local and production builds.
- `_pages/publications.md` currently reports 34 journal papers and 50 conference papers.
- `_pages/papers.json` is excluded from generated output by `_config.yml`, but still serves as publication source data.
- `AGENTS.md`, `CLAUDE.md`, `Gemfile`, `Gemfile.lock`, `scripts/`, and other maintenance files are excluded from generated output.
- `_site/` should remain treated as generated output.
- There are no automated tests or linters configured; manual build and browser checks are the validation path.

## Quick Command Reference

```bash
# Install Ruby dependencies
bundle install

# Local preview
bundle exec jekyll serve -l -H localhost

# Managed local preview
./preview.sh start
./preview.sh logs
./preview.sh stop

# Production build
./build.sh

# Regenerate publications page from JSON
python3 scripts/generate_publications_md.py

# Rebuild minified JavaScript after editing assets/js/_main.js
npm run build:js
```
