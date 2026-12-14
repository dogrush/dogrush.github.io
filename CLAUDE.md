# CLAUDE.md

Read [AGENTS.md](AGENTS.md) for the shared setup, preview, build and JavaScript commands. [CODEX.md](CODEX.md) maps the pages to their data and templates.

## Editing this homepage

- Work on the Jekyll sources. The production and preview outputs are `_site/` and `local/preview/`.
- The optional [Dev Container](.devcontainer/devcontainer.json) uses the `jekyll-site` service from [docker-compose.yaml](docker-compose.yaml).
- For publication edits, update `_pages/papers.json` and regenerate `_pages/publications.md` and `_data/paper_links.json` with `python3 scripts/generate_publications_md.py`.
- For Research or Projects, check both pages when changing a topic ID, the shared template or the diagram layout.
- After changing `_config.yml`, run `./preview.sh restart` if the preview is running. Use `./build.sh` to verify the result.
