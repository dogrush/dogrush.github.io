This repository uses an `AGENTS.md` file at the repository root for agent guidance.

Quick pointers for Copilot-style agents:

- Read [AGENTS.md](../AGENTS.md) first for repo-specific conventions and commands.
- Setup: run `bundle install` then `bundle exec jekyll serve -l -H localhost` to preview changes.
- When modifying content, edit source files (`_pages/`, `_talks/`, `_teaching/`, `_posts/`) not `_site/`.
- For content generation tasks, inspect `scripts/` (notably `update_cv_json.sh` and `cv_markdown_to_json.py`).

If you need more context, consult `README.md`, `CONTRIBUTING.md`, or `CLAUDE.md`.
