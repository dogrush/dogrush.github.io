# AGENTS.md

Jekyll-based academic personal website (fork of Academic Pages / Minimal Mistakes). Serves as a static portfolio site — no server-side logic, no DB, no CI, no tests.

## Quick Agent Guide

- **Run locally:** `bundle install` then `bundle exec jekyll serve -l -H localhost` (dev server at http://localhost:4000).
- **Restart required:** Changes to `_config.yml` require restarting the server; Markdown and layout edits reload automatically.
- **Docker:** Use `chmod -R 777 . && docker compose up` for containerized dev when needed.
- **Assets:** `npm run uglify` or `npm run build:js` after editing `assets/js/_main.js`.
- **Don't edit generated site:** Never modify files under `_site/` — edit source under the project root (`_pages/`, `_posts/`, `_talks/`, `_teaching/`, etc.).

## Where to look (important files)

- **Site config:** `_config.yml` — site settings and collections.
- **Navigation:** `_data/navigation.yml` — header menu structure.
- **CV data:** `_data/cv.json` (generated). Source: `_pages/cv.md` and `scripts/update_cv_json.sh` / `scripts/cv_markdown_to_json.py`.
- **Collections/content:** `_posts/`, `_publications/`, `_talks/`, `_teaching/`, `_portfolio/`, `_pages/`.
- **Layouts & includes:** `_layouts/` and `_includes/` — templates used by pages.
- **Styles:** `_sass/_custom.scss` overrides theme defaults; change `site_theme` in `_config.yml` to swap themes.
- **Assets & images:** `assets/` and `images/`.

## Architecture notes

- **Collections:** `teaching` is defined (directory `_teaching/`); other content types use `_pages/` with frontmatter-driven layouts.
- **CV generation:** Run `scripts/update_cv_json.sh` to regenerate `_data/cv.json` after editing `_pages/cv.md`.
- **Talk map:** `talkmap.py` geolocates `_talks/*.md` (requires `geopy`, `getorg`).

## Useful commands

```bash
# first-time setup
bundle install

# run local server
bundle exec jekyll serve -l -H localhost

# docker-based dev
chmod -R 777 . && docker compose up

# regenerate CV JSON
./scripts/update_cv_json.sh

# rebuild/minify JS (if edited)
npm run build:js
```

## Project quirks / gotchas

- MathJax: use `$$...$$` or `\\[...\\]` — single `$...$` does not work.
- The `Gemfile` includes `github-pages` pinning; prefer using that for local previews consistent with GitHub Pages.
- No automated tests or linters are configured; manual checks are expected.

## Links & references

- Project README: [README.md](README.md)
- Contribution guidance: [CONTRIBUTING.md](CONTRIBUTING.md)
- Claude-specific notes: [CLAUDE.md](CLAUDE.md)

---
This file is intended to give quick, actionable instructions to AI coding agents and contributors. For more context, inspect the files linked above.
