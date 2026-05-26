# Jianlei Yang 个人主页代码库体检报告

审查时间：2026-05-26

## 结论概览

当前代码库是 Jekyll + Academic Pages / Minimal Mistakes 的静态个人学术主页。源码结构清晰，主页面、教学集合、作者侧栏、导航、图片资源和脚本位置都比较明确；`bundle exec jekyll build` 在本轮审查中可以成功生成 `_site/`。

本轮已按维护建议继续收敛：论文生成脚本保留 Google Scholar / DBLP 人工优化链接；About、Research、Project、Code 页面中的卡片/表格 HTML 已抽为 include + `_data/` 数据；Research/Project/Code 图片已改为根相对路径；不再使用的 CV JSON 流程已清除；本地预览脚本统一为 `preview.sh`，生产构建脚本为 `build.sh`。

## 当前技术栈

- 静态站生成器：Jekyll
- 主题系统：Academic Pages / Minimal Mistakes
- 内容：Markdown + YAML front matter，页面结构化数据位于 `_data/`
- 配置：`_config.yml`
- 导航与数据：`_data/`
- 样式：`_sass/`，入口为 `assets/css/main.scss`
- 模板：`_layouts/` 和 `_includes/`
- 构建输出：`_site/`
- 部署预期：GitHub Pages 静态站点

## 本轮已处理的问题

1. 论文生成脚本覆盖人工优化内容

   `scripts/generate_publications_md.py` 现在生成与现有页面一致的开头链接：

   ```markdown
   You can also find all my articles on my [Google Scholar](...) or [DBLP](...) profile.
   ```

   重新运行脚本后，不会再把该行降级为普通文本。

2. 页面内联 HTML

   已新增这些结构化数据文件：

   - `_data/experience.yml`
   - `_data/research.yml`
   - `_data/projects.yml`
   - `_data/code_projects.yml`

   已新增这些 include：

   - `_includes/experience-table.html`
   - `_includes/research-direction.html`
   - `_includes/project-card.html`

   `_pages/about.md`、`_pages/research.md`、`_pages/project.md`、`_pages/code.md` 现在通过数据和 include 渲染页面内容，不再直接维护成段 HTML 卡片。

3. 图片路径

   Research、Project、Code 页面数据中的图片路径已统一使用根相对路径，例如：

   ```text
   /images/research-arch.svg
   ```

   include 中通过 `relative_url` 输出，兼容当前空 `baseurl` 和未来可能的子路径部署。

4. CV 遗留流程

   已删除不再使用的 CV 生成文件：

   - `_data/cv.json`
   - `scripts/update_cv_json.sh`
   - `scripts/cv_markdown_to_json.py`
   - `_sass/layout/_json_cv.scss`

   同时已从 `assets/css/main.scss`、`_data/navigation.yml`、`README.md`、`CODEX.md`、`AGENTS.md`、`CLAUDE.md` 中移除对应引用。

5. 预览与构建脚本

   已确认原本的 `start_jekyll_serve.sh` 后续改名为本地预览脚本。当前统一使用：

   - `preview.sh`：本地后台预览
   - `build.sh`：生产构建与检查

6. 维护文件发布边界

   `_config.yml` 已排除：

   ```yaml
   - CHECK.md
   - CODEX.md
   - build.sh
   - preview.sh
   ```

   已用全新输出目录验证：

   ```bash
   bundle exec jekyll build --destination /tmp/dogrush-jekyll-check
   ```

   `/tmp/dogrush-jekyll-check` 顶层不包含 `CODEX.md`、`CHECK.md`、`build.sh` 或 `preview.sh`。

7. 未使用文件与前端残留

   已清除当前页面和布局不再引用的主题遗留文件：

   - `assets/css/academicons.min.css`
   - `assets/css/collapse.css`
   - `assets/js/collapse.js`
   - `assets/js/theme.js`
   - `assets/webfonts/fa-regular-400.*`
   - `assets/webfonts/fa-v4compatibility.*`
   - `_sass/vendor/font-awesome/regular.scss`
   - `_sass/vendor/font-awesome/v4-shims.scss`
   - `_includes/footer.html`
   - `_includes/group-by-array`
   - `_includes/toc`
   - `_includes/page__taxonomy.html`
   - `_includes/tag-list.html`
   - `_includes/category-list.html`
   - `talkmap.py`
   - `talkmap.ipynb`
   - `talkmap_out.ipynb`

   同时移除了 Plotly 前端链路，`MathJax` 与 `Mermaid` 改为按页面 front matter 条件加载：

   ```yaml
   mathjax: true
   mermaid: true
   ```

   已同步更新 `assets/js/_main.js` 与 `assets/js/main.min.js`，避免页面继续请求已删除的 `theme.js`。

8. 手机端显示优化

   已针对窄屏继续调整：

   - 为 masthead 恢复 greedy navigation 的菜单按钮，手机端不再强制多行铺开导航。
   - 1024px 以下压缩导航字号和间距，并将溢出的菜单项收纳到下拉菜单。
   - 480px 以下将作者区改为更紧凑的单列流动布局，避免链接列挤压。
   - 600px 以下将首页经历表卡片化，避免三列表格在手机上过窄。
   - 600px 以下正文和论文列表恢复左对齐，减少英文两端对齐在窄屏产生的大空隙。
   - Research / Project / Code 卡片在手机端降低间距、缩小图片上限，减轻卡片堆叠感。

## 当前源码结构观察

主要页面：

- `_pages/about.md`：首页，经历表来自 `_data/experience.yml`。
- `_pages/research.md`：研究方向，卡片来自 `_data/research.yml`。
- `_pages/project.md`：项目页面，卡片来自 `_data/projects.yml`。
- `_pages/code.md`：代码页面，卡片来自 `_data/code_projects.yml`。
- `_pages/publications.md`：公开论文列表，由 `_pages/papers.json` 生成。
- `_pages/news.md`：新闻归档。
- `_pages/teaching.html`：教学索引。

维护脚本：

- `scripts/generate_publications_md.py`：从 `_pages/papers.json` 生成 `_pages/publications.md`。
- `preview.sh`：本地后台预览管理脚本。
- `build.sh`：生产构建与输出检查脚本。

## 仍需注意的问题

1. 没有自动化测试或 lint

   本项目没有 CI、测试或 lint。当前验证方式是：

   ```bash
   ./build.sh
   ```

   涉及视觉或导航变更时，还需要浏览器人工检查。

2. `_site/` 可能残留历史生成文件

   Jekyll 增量式普通 build 不一定清理历史残留。若在 `_site/` 顶层看到旧维护文件，优先用全新 destination 验证真实输出，或者删除 `_site/` 后重新构建。不要手工维护 `_site/` 内容。

## 图片与资源复查

`images/` 当前资源较轻：

- `images/profile.jpg`：约 48 KB
- favicon PNG/ICO：约 4-16 KB
- 研究与项目 SVG：约 4-8 KB

当前没有发现类似 Hugo 项目中 5-16 MB 首屏大图的问题。继续维护时建议保持：

- 头像和照片优先压缩到网页展示尺寸。
- SVG 用于图标和简单插图。
- 新资源使用清晰、稳定、描述性的文件名。

## 建议优先级

高优先级：

1. 保持 `./build.sh` 作为提交前基础验证。
2. 运行 `python3 scripts/generate_publications_md.py` 后检查论文页面 diff，确认事实信息无误。
3. 提交前检查 `_site/` 顶层不包含维护文档或本地脚本。

中优先级：

1. 后续新增 Research/Project/Code 条目时优先改 `_data/*.yml`，不要在页面里重新写 HTML 卡片。
2. 如果未来内容增多，可为新闻建立更结构化的数据源或集合。

低优先级：

1. 为常见维护任务增加简单检查脚本，例如构建、查找 `_site/` 中意外脚本、检查坏的本地资源路径。

## 总体评价

当前网站适合轻量长期维护：依赖少、页面少、图片资源小、构建可通过。本轮把几个容易反复出错的维护点收敛到了数据文件、include 和单一脚本中；后续维护会更接近“改数据、跑构建、查 diff”的稳定流程。
