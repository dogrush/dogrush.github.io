---
permalink: /code/
title: "Software & Code"
author_profile: true
---

We have open-sourced several research projects. Below are some of our key repositories.

{% for item in site.data.code_projects %}
  {% include project-card.html image=item.image title=item.title description=item.description links=item.links %}
{% endfor %}
