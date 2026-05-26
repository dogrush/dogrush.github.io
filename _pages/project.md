---
permalink: /project/
title: "Ongoing Projects"
author_profile: true
---

We are currently leading several research projects in the areas of intelligent computing systems and AI infrastructure.

{% for item in site.data.projects %}
  {% include project-card.html image=item.image title=item.title description=item.description %}
{% endfor %}
