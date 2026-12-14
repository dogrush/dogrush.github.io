# Maintaining Jianlei Yang’s homepage

[AGENTS.md](AGENTS.md) covers the common development commands. [README.md](README.md) includes installation and Docker instructions. The site uses Jekyll with local Liquid templates, Markdown, YAML data and Sass.

## Page sources

| Page | Source and rendering |
| --- | --- |
| About `/` | `_pages/about.md` sets `selected_papers` and includes `_includes/experience-list.html` with entries from `_data/experience.yml`. Both `/about/` and `/about.html` redirect here. |
| Research `/research/` | `_pages/research.md` reads `_data/research.yml` and selects related projects by area. |
| Publications `/publications/` | `scripts/generate_publications_md.py` renders `_pages/papers.json` into `_pages/publications.md` and `_data/paper_links.json`. |
| Projects `/project/` | `_pages/project.md` builds the index and project sections from `_data/projects.yml`. |
| Code `/code/` | `_pages/code.md` passes `_data/code_projects.yml` entries to `_includes/project-card.html`. |
| Teaching `/teaching/` | `_pages/teaching.html` sorts `_teaching/` records by `weight`. The list and `_layouts/course.html` use `_includes/course-tags.html` for school and level labels. Course detail URLs are excluded from the sitemap. |
| News `/news/` | `_data/news.yml` supplies the archive, the five most recent items on the homepage and `feed.xml`. Use quoted ISO dates with month or day precision. |

Navigation order comes from `_data/navigation.yml`. The page or collection entry controls its URL. The author sidebar reads `author` in `_config.yml` through `_includes/author-profile.html`. The keys in `_data/profiles.yml` select the same profile URLs for the sidebar and the homepage’s JSON-LD.

## Publications

Edit the JSON records and run the generator from the repository root.

```bash
python3 scripts/generate_publications_md.py
git diff -- _pages/papers.json _pages/publications.md _data/paper_links.json
```

Years run from newest to oldest. Each year lists accepted conference papers first, followed by published conference papers and journal articles. The published count excludes accepted papers. Once proceedings details are confirmed, move the record from `会议录用记录` to `会议论文`, update the citation and retain its ID and links.

The homepage, project, news and code templates look up papers by `id` in the generated index. A standalone software entry uses `title` and `repository` in place of a `paper` ID. Its optional `example` is a path or fragment appended to the repository URL.

## Research and Projects

- Each project's `area` matches a research `id`. Project IDs form the links from Research and the anchors on Projects. Keep them stable when revising titles.
- Both pages use `_includes/research-topic.html`. Each data entry supplies `image`, `caption` and `alt`. The image link opens the standalone diagram.
- The diagrams in `images/topics/` use a `0 0 336 208` viewBox and light and dark palettes. Check the page thumbnail and the full diagram. Use `relative_url` for site paths in Liquid.

## Templates and styles

The default page layout is `_layouts/single.html`. Teaching uses `_layouts/archive.html` for its index. Both use `_layouts/default.html`, which loads the head, navigation and scripts.

`assets/css/main.scss` imports a pair of theme files from `_sass/theme/` and loads `_sass/_custom.scss` last. The available `site_theme` pairs are `default` and `air`. Light and dark modes are selected by `_includes/head.html`. Jekyll compiles the stylesheet into the output directory.

The icon selectors in `_sass/include/_icons.scss` and `assets/css/academicons.css` cover the icons used in the templates. When introducing another icon, check its glyph in both color schemes.

`_includes/scripts.html` loads MathJax or Mermaid only when the page front matter sets `mathjax: true` or `mermaid: true`, respectively. Use `$$...$$` for display math and check the rendered page.

## Build and preview checks

- `./setup.sh` installs gems under `vendor/bundle/`. For direct Ruby or npm commands, `source scripts/env.sh` in Bash or Zsh selects the local tools when needed.
- `./preview.sh` manages one server using `.jekyll.pid` and `.jekyll.log`. To change the port or disable LiveReload, start it with `PORT=4001 LIVE_RELOAD=0 ./preview.sh start`. Most source changes trigger a rebuild.
- `./build.sh` defaults to `https://dogrush.github.io`, an empty `BASEURL` and production mode. It cleans its destination by default. Use a dedicated output directory. Run `./build.sh --help` for overrides.
- For unexpected files in the output, inspect `exclude` in `_config.yml` and the checks in `build.sh`. For navigation changes, check keyboard access, narrow screens and links to section anchors.
- `scripts/check_site.rb` checks local URLs and anchors, icon styles, data references, publication grouping and news counts. It also reports images and fonts without local references. The workflow in [build.yml](.github/workflows/build.yml) checks the generated files and builds at two base paths on pushes to `master` and pull requests. Publishing is separate.
