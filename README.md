# Jianlei Yang's Homepage

[北京航空航天大学杨建磊教授的学术主页](https://dogrush.github.io/)使用 Jekyll 构建，展示研究方向、学术论文、在研项目、开源软件、课程和近期动态。

## 本地预览

使用 Ruby 3.3.x 和 Bundler，具体版本见 [.ruby-version](.ruby-version) 和 [Gemfile.lock](Gemfile.lock)。首次在仓库根目录运行以下命令。之后只需启动预览，Ruby 依赖变更时再执行 `./setup.sh`。

```bash
./setup.sh
./preview.sh start
```

打开 [本地首页](http://localhost:4000/)。修改页面、数据或样式后，Jekyll 会自动重建。修改 [_config.yml](_config.yml) 后运行 `./preview.sh restart`。

- 通过 `./preview.sh status` 查看状态，`./preview.sh logs` 查看日志，`./preview.sh stop` 停止预览。
- 也可使用 `docker compose up --build` 启动[容器预览](docker-compose.yaml)，默认同样占用 4000 端口。
- `local/preview/` 和 `_site/` 分别存放预览和生产构建结果。请直接编辑下表中的源文件。

## 内容维护

| 页面 | 编辑位置 | 维护要点 |
| --- | --- | --- |
| About | [首页](_pages/about.md) · [履历](_data/experience.yml) | 简介写在首页，`selected_papers` 按展示顺序列出代表作 ID |
| Research | [研究方向](_data/research.yml) | 首页的研究方向列表也从这里读取 |
| Publications | [论文数据](_pages/papers.json) | 修改后按下节说明重新生成论文页和引用索引 |
| Projects | [项目](_data/projects.yml) | `area` 对应研究方向的 `id`，`papers` 填论文 ID，`software` 填软件名称 |
| Code | [开源软件](_data/code_projects.yml) | 用 `paper` 关联论文和代码仓库，独立项目填写 `title` 和 `repository` |
| Teaching | [课程记录](_teaching/) | 按 `weight` 升序排列。`venue`、`type`、`location` 分别填写学院、课程层次和授课时段 |
| News | [新闻](_data/news.yml) | 首页显示最新 5 条，新闻页和 [RSS](feed.xml) 显示全部 |

在 [_config.yml](_config.yml) 的 `author` 下修改个人信息和学术主页地址。[profiles.yml](_data/profiles.yml) 定义侧栏链接的名称、图标和顺序，[navigation.yml](_data/navigation.yml) 定义顶部菜单。

研究方向和项目的 SVG 示意图存放在 [images/topics/](images/topics/)。更换插图时同步检查 `image`、`alt` 和 `caption`。修改标题时保留原有 `id`，以免跨页链接失效。

## 更新论文和新闻

在 [papers.json](_pages/papers.json) 中维护论文记录。

- 每条记录填写 `作者`、`论文题目`、`年度`，以及 `会议全称` 或 `期刊全称`。`年度` 使用四位数字字符串，如 `"2026"`。
- `会议简称` 或 `期刊简称` 用于生成论文标题前的标签。
- 其他页面引用的论文需要唯一的 `id`。暂缺 `论文链接` 时，首页和新闻默认链接到本站的论文条目。

论文按年份倒序排列，同年依次列出录用待出版的会议论文、已发表的会议论文和期刊论文。会议论文正式出版后，将原记录从 `会议录用记录` 移入 `会议论文`，保留 `id` 并补全出版信息。

修改论文数据后，用 Python 3 重新生成论文页和引用索引。

```bash
python3 scripts/generate_publications_md.py
```

将源数据和生成的 [publications.md](_pages/publications.md)、[paper_links.json](_data/paper_links.json) 一并提交。下次运行脚本会覆盖对生成文件的手动修改。

录用消息在 [news.yml](_data/news.yml) 中引用论文 ID，会议或期刊名称及年份会自动填入。

```yaml
- date: "2025-03"
  paper: Finesse
```

日期用引号包裹，支持 `YYYY-MM` 和 `YYYY-MM-DD`。录用消息可用 `url` 指向公告。其他新闻用 `text` 填写，末尾省略句号。

## 样式和脚本

[样式入口](assets/css/main.scss) 加载主题和[自定义样式](_sass/_custom.scss)。新增图标时核对 [Font Awesome](_sass/include/_icons.scss) 或 [Academicons](assets/css/academicons.css) 中的图标规则。

首次打包时，使用 [Node.js 24](.nvmrc) 和 npm 运行 `./setup.sh --js` 安装依赖。修改[导航脚本](assets/js/plugins/navigation.js)或[主脚本](assets/js/_main.js)后，重新打包并将 `assets/js/main.min.js` 与源文件一起提交。

```bash
source scripts/env.sh
npm run build:js
node --check assets/js/main.min.js
```

## 提交前检查

```bash
./build.sh
BASEURL=/faculty BUILD_DESTINATION=.build/faculty ./build.sh
```

第一条命令构建主站，第二条验证子路径部署。[构建检查](scripts/check_site.rb) 覆盖站内链接、锚点、图片、字体、图标、论文分类和新闻同步。对于站内未引用的图片和字体，构建会给出提示。外部链接需单独核实。

[GitHub Actions](.github/workflows/build.yml) 在向 `master` 推送或更新拉取请求时核对生成文件并验证两种部署路径。发布方式由仓库的 GitHub Pages 设置决定。

模板源自 Academic Pages 和 Minimal Mistakes，沿用 [MIT 许可](LICENSE)。感谢原模板贡献者 Michael Rose 和 Robert Zupko。
