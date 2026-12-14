#!/usr/bin/env python3
"""Generate the public bibliography from the site's structured records."""
import json
import re
from html import escape
from pathlib import Path
from urllib.parse import unquote, urlsplit

PAGES = Path(__file__).resolve().parents[1] / "_pages"
SECTIONS = {
    "会议录用记录": "Accepted Conference Papers",
    "会议论文": "Conference Papers",
    "期刊论文": "Journal Papers",
}
NOTE_STYLES = {
    "Best Paper Award": "award",
    "Best Student Paper Award": "award",
    "Best Paper Award Nomination": "nomination",
    "Invited Paper": "invited",
}


def citation(item, conference, accepted):
    authors = item["作者"].replace("Jianlei Yang", "**Jianlei Yang**").replace("杨建磊", "**杨建磊**")
    title = item["论文题目"]
    if item.get("论文链接"):
        title = f'[{title}]({item["论文链接"]})'
        if item.get("id"):
            title += f'{{: #paper-{item["id"]}}}'
    elif item.get("id"):
        # Papers without public URLs still need a stable destination for news and selected works.
        title = f'<span class="paper-title" id="paper-{item["id"]}">{escape(title)}</span>'

    kind, source = ("Conference", "会议") if conference else ("Journal", "期刊")
    venue = item[source + "全称"]
    abbr = (item.get(source + "简称") or "").strip()
    label = f'<span class="paper-type paper-type--{kind.lower()}">'
    if abbr:
        label += f'<abbr class="paper-abbr" title="{escape(venue)}">{escape(abbr)}</abbr> '
    label += f'<span>{kind}</span></span>'
    status = item.get("出版状态")
    if accepted:
        label += ' <span class="paper-status paper-status--accepted">Accepted</span>'
    elif status == "Early Access":
        label += ' <span class="paper-status paper-status--early">Early Access</span>'
        status = None
    note = item.get("备注")
    if note in NOTE_STYLES:
        label += f' <span class="tag tag--{NOTE_STYLES[note]}">{note}</span>'

    parts = [f"*{venue}*", item.get("分册"), status, item.get("卷期号")]
    if item.get("文章号"):
        parts.append(f'Article {item["文章号"]}')
    pages = item.get("页码")
    if not pages and item.get("页数"):
        pages = f'{item["页数"]} pages'
    parts.extend([pages, item["年度"]])
    reference = ", ".join(part for part in parts if part)
    if note and note not in NOTE_STYLES:
        reference += f' (**{note}**)'
    # Some camera-ready papers list a DOI before its resolver is live.
    if item.get("DOI") and not item.get("论文链接", "").endswith(item["DOI"]):
        reference += f'. <span class="paper-doi">DOI {item["DOI"]}</span>'
    links = "".join(
        f" · [{label}]({item[key]})"
        for key, label in (("arXiv", "arXiv"), ("代码链接", "Code"))
        if item.get(key)
    )
    return (
        f'{label} {title} '
        f'<span class="paper-authors">{authors}</span> '
        f'<span class="paper-reference">{reference}{links or "."}</span>'
    )


def paper_links(data):
    """Validate the bibliography and index papers referenced by other pages."""
    titles, dois, links = set(), set(), {}
    if set(data) - SECTIONS.keys():
        raise ValueError("Unknown publication section")
    for key in SECTIONS:
        for item in data.get(key, []):
            venue = "期刊" if key == "期刊论文" else "会议"
            for field in ("作者", "论文题目", "年度", venue + "全称"):
                if not isinstance(item.get(field), str) or not item[field].strip():
                    raise ValueError(f"{key} missing {field}: {item}")
            if not re.fullmatch(r"[0-9]{4}", item["年度"]):
                raise ValueError(f"Invalid year: {item['年度']}")

            title = item["论文题目"]
            normalized = re.sub(r"[\W_]+", "", title.casefold())
            if normalized in titles:
                raise ValueError(f"Duplicate publication: {title}")
            titles.add(normalized)
            identifiers = set()
            if item.get("DOI"):
                if not re.fullmatch(r"10\.\d{4,9}/\S+", item["DOI"]):
                    raise ValueError(f"Invalid DOI for {title}")
                identifiers.add(item["DOI"].casefold())
            for field in ("论文链接", "arXiv", "代码链接"):
                if item.get(field):
                    url = urlsplit(item[field])
                    if url.scheme not in ("https", "http") or not url.hostname:
                        raise ValueError(f"Invalid {field} for {title}")
                    if url.hostname in ("doi.org", "dx.doi.org"):
                        identifiers.add(unquote(url.path).strip("/").casefold())
            if identifiers & dois:
                raise ValueError(f"Duplicate DOI for {title}")
            dois.update(identifiers)

            name = item.get("id")
            if not name:
                continue
            if not re.fullmatch(r"[a-zA-Z0-9-]+", name) or name in links:
                raise ValueError(f"Invalid or duplicate publication id: {name}")
            links[name] = {
                "title": title,
                "type": "journal" if key == "期刊论文" else "conference",
                "venue": item.get(venue + "简称") or item[venue + "全称"],
                "year": item["年度"],
                "url": item.get("论文链接") or f"/publications/#paper-{name}",
            }
            for field, label in (("arXiv", "arxiv"), ("代码链接", "code")):
                if item.get(field):
                    links[name][label] = item[field]
    return links


def render(data):
    journals = len(data["期刊论文"])
    conferences = len(data["会议论文"])
    accepted = len(data.get("会议录用记录", []))
    lines = [
        "---",
        "permalink: /publications/",
        'title: "Publications"',
        'description: "Jianlei Yang’s conference and journal papers on computer architecture, machine learning systems and embodied AI, with links to papers and code."',
        "author_profile: true",
        "---",
        "",
        "[Google Scholar]({{ site.author.googlescholar }}) · "
        "[DBLP]({{ site.author.dblp }}) · [ORCID]({{ site.author.orcid }})",
        "",
        '<div class="publication-summary">',
        f'  <strong>{journals + conferences} published papers</strong>',
        f'  <span>{conferences} conference · {journals} journal</span>',
    ]
    if accepted:
        noun = "paper" if accepted == 1 else "papers"
        lines.append(f'  <a href="#accepted-conference-papers">{accepted} accepted conference {noun}</a>')
    lines.extend(["</div>", "", '<nav class="year-index" id="publication-index" aria-label="Publication years">'])

    # Within a year the order is accepted conferences, published conferences, journals.
    by_year = {}
    for section in SECTIONS:
        for item in data.get(section, []):
            by_year.setdefault(item["年度"], []).append((section, item))

    years = sorted(by_year, reverse=True)
    for year in years:
        lines.append(f'  <a href="#year-{year}">{year}</a>')
    lines.append("</nav>")

    seen = set()
    for year in years:
        lines.extend([
            "",
            '<div class="publication-year">',
            f'  <h2 id="year-{year}">{year}</h2>',
            '  <a href="#publication-index">Years ↑</a>',
            "</div>",
            "",
        ])
        for i, (section, item) in enumerate(by_year[year], start=1):
            # Keep existing bookmarks to the three former section headings usable.
            anchor = ""
            if section not in seen:
                slug = SECTIONS[section].lower().replace(" ", "-")
                anchor = f'<span id="{slug}"></span>'
                seen.add(section)
            text = citation(item, section != "期刊论文", section == "会议录用记录")
            lines.append(f"{i}. {anchor}{text}")
        lines.append("{: .publication-list}")
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    data = json.loads((PAGES / "papers.json").read_text(encoding="utf-8"))
    links = paper_links(data)
    output = PAGES / "publications.md"
    index = PAGES.parent / "_data" / "paper_links.json"
    output.write_text(render(data), encoding="utf-8")
    index.write_text(json.dumps(links, ensure_ascii=False, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"Wrote {output} and {index}")
