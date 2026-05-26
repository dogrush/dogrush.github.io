#!/usr/bin/env python3
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
papers_path = ROOT / '_pages' / 'papers.json'
out_path = ROOT / '_pages' / 'publications.md'

data = json.loads(papers_path.read_text(encoding='utf-8'))

lines = []
lines.append('---')
lines.append('permalink: /publications/')
lines.append('title: "Recent Publications"')
lines.append('author_profile: true')
lines.append('---')
lines.append('')
lines.append('You can also find all my articles on my [Google Scholar](https://scholar.google.com/citations?user=HLEelmYAAAAJ) or [DBLP](https://dblp.org/pid/99/9547-1.html) profile.')
lines.append('')

def bold_jianlei(authors):
    return authors.replace('Jianlei Yang', '**Jianlei Yang**')

# Journal papers
lines.append('## Journal Papers')
lines.append('')
for i, item in enumerate(data.get('期刊论文', []), start=1):
    authors = bold_jianlei(item.get('作者',''))
    title = item.get('论文题目','').strip()
    link = item.get('论文链接','').strip()
    if link:
        title_md = f'[{title}]({link})'
    else:
        title_md = title
    journal_full = item.get('期刊全称','').strip()
    journal_abbr = item.get('期刊简称','').strip()
    vol = item.get('卷期号','').strip()
    pages = item.get('页码','').strip()
    year = item.get('年度','').strip()
    remark = item.get('备注','').strip()
    journal_part = ''
    if journal_full or journal_abbr:
        if journal_full:
            journal_part = f'*{journal_full}*'
        if journal_abbr:
            journal_part += f' (*{journal_abbr}*)'
        journal_part += ', '
    vol_part = (vol + ', ') if vol else ''
    pages_part = (pages + ', ') if pages else ''
    year_part = year
    remark_part = f' (**{remark}**)' if remark else ''
    line = f'{i}. {authors}, {title_md}, {journal_part}{vol_part}{pages_part}{year_part}{remark_part}.'
    lines.append(line)
lines.append('{: .publication-list}')
lines.append('')
# Conference papers
lines.append('## Conference Papers')
lines.append('')
for i, item in enumerate(data.get('会议论文', []), start=1):
    authors = bold_jianlei(item.get('作者',''))
    title = item.get('论文题目','').strip()
    link = item.get('论文链接','').strip()
    if link:
        title_md = f'[{title}]({link})'
    else:
        title_md = title
    conf_full = item.get('会议全称','').strip()
    conf_abbr = item.get('会议简称','').strip()
    year = item.get('年度','').strip()
    remark = item.get('备注','').strip()
    conf_part = ''
    if conf_full or conf_abbr:
        if conf_full:
            conf_part = f'*{conf_full}*'
        if conf_abbr:
            conf_part += f' (*{conf_abbr}*)'
        conf_part += ', '
    year_part = year
    remark_part = f' (**{remark}**)' if remark else ''
    line = f'{i}. {authors}, {title_md}, {conf_part}{year_part}{remark_part}.'
    lines.append(line)
lines.append('{: .publication-list}')

out_path.write_text('\n'.join(lines) + '\n', encoding='utf-8')
print(f'Wrote {out_path}')
