---
permalink: /
title: "Prof. Jianlei Yang @ Beihang University"
description: "Jianlei Yang leads the Computational Intelligence Lab at Beihang University. Explore his research, selected papers, software and teaching."
author_profile: true
selected_papers:
  - GSpad
  - EcoVLA
  - RLinf
  - CIMFlow
redirect_from:
  - /about/
  - /about.html
---

I am a Professor at Beihang University. My research focuses on intelligent computing systems, emerging computer architectures, and ML/AI infrastructure. I lead the Computational Intelligence research group (CI-Lab) in Beihang University. Our group is dedicated to advancing the frontiers of intelligent computing through innovative research and development. We explore a wide range of topics including machine learning systems, large language model (LLM) infrastructure, and systems for embodied intelligence.

## Research Interests

<ul class="research-interests">
  {% for area in site.data.research %}
    <li><a href="{{ '/research/' | relative_url }}#{{ area.id }}">{{ area.title | escape }}</a></li>
  {% endfor %}
</ul>

## Selected Publications

<ul class="selected-papers">
  {% for id in page.selected_papers %}
    {% assign paper = site.data.paper_links[id] %}
    <li>
      <span class="paper-venue">{% include venue-tag.html paper=paper %}</span>
      <div>
        <a href="{{ paper.url | relative_url | escape }}">{{ paper.title | escape }}</a>
        {% if paper.arxiv %} · <a href="{{ paper.arxiv }}" aria-label="{{ id }} on arXiv">arXiv</a>{% endif %}
        {% if paper.code %} · <a href="{{ paper.code }}" aria-label="{{ id }} source code">Code</a>{% endif %}
      </div>
    </li>
  {% endfor %}
</ul>

## Recent News

{% include news.html limit=5 %}

## Education and Work Experience

{% include experience-list.html %}
