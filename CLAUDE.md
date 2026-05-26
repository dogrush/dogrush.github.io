# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Jekyll-based academic personal website using the [Academic Pages](https://academicpages.github.io/) theme (forked from Minimal Mistakes Jekyll Theme). The site serves as a portfolio showcasing research, publications, teaching, projects, and code.

## Running Locally

### Standard Jekyll Development
```bash
# Install dependencies (run once)
bundle install

# Start local development server (serves at http://localhost:4000)
bundle exec jekyll serve -l -H localhost
# Or use the provided script:
./preview.sh start
```

Note: Changes to `_config.yml` require restarting Jekyll. Changes to markdown files are auto-reloaded.

### Docker/DevContainer
```bash
# Using Docker Compose
chmod -R 777 .
docker compose up

# Using VS Code DevContainer: F1 -> DevContainer: Reopen in Container
```

## Architecture

### Collections

The site currently uses one Jekyll collection:

- `_teaching/` - Teaching materials rendered under `/teaching/<path>/`

Main site pages live in `_pages/`.

### Configuration Files
- `_config.yml` - Main Jekyll configuration (site settings, author info, collections, plugins)
- `_data/navigation.yml` - Header navigation menu structure
- `_data/ui-text.yml` - UI text strings (supports internationalization)
- `_data/experience.yml`, `_data/research.yml`, `_data/projects.yml`, `_data/code_projects.yml` - Structured page data

### Content Generation
`scripts/generate_publications_md.py` generates `_pages/publications.md` from `_pages/papers.json`.

### Layouts and Includes
- `_layouts/` - Page templates (single and archive layouts)
- `_includes/` - Reusable components (author-profile, masthead, footer, comments, analytics)

### Assets
- `_sass/` - SCSS stylesheets
- `assets/js/` - JavaScript source and generated bundle
- `assets/css/` - Compiled CSS
- `images/` - Static images

### Key Behaviors
- Site theme can be changed via `site_theme` in `_config.yml` (options: default, dark, contrast, air, aqua, mint, neon)
- Publication categories are defined in `publication_category` section of `_config.yml`
- MathJax and Mermaid are loaded only on pages that set `mathjax: true` or `mermaid: true`.
