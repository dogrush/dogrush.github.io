# Updating Jianlei Yang’s homepage

Use [README.md](README.md) for local setup and [CODEX.md](CODEX.md) to find the source of a page.

- Edit Jekyll sources and keep generated preview and production directories out of Git.
- Check dates, names, publication status and links against the original sources. Keep existing paper and project IDs stable when updating a title.
- After editing the bibliography, run `python3 scripts/generate_publications_md.py`. Include the source JSON, generated Markdown and paper link index in the change.
- After editing the navigation plugin or main script, run `npm run build:js` and include `assets/js/main.min.js`.

Run `./build.sh` before submitting changes. For visual updates, check the affected pages at phone, tablet and desktop widths in both themes. Mention the pages and checks in the pull request.
